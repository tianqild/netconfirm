import AppKit
import Foundation
import Security

/// 团队版：把检测结果同步到 NetConfirm 云端，由云端判断离线、发告警、展示看板。
/// 未绑定团队时什么都不做，App 行为与免费版完全一致。
@MainActor
final class CloudSync: ObservableObject {
    static let shared = CloudSync()

    enum State: Equatable {
        case unpaired
        case paired(team: String)
    }

    @Published private(set) var state: State = .unpaired
    @Published private(set) var lastSync: Date?
    @Published private(set) var lastError: String?
    @Published private(set) var isBusy = false

    private let d = UserDefaults.standard
    private var heartbeat: Timer?
    private var queue: [ReportCheck] = []
    private static let queueKey = "cloudQueue"
    private static let queueLimit = 50

    /// 云端地址；开发时可用 `defaults write io.github.tianqild.netconfirm cloudBaseURL http://127.0.0.1:8787` 指向本地
    var baseURL: URL {
        URL(string: d.string(forKey: "cloudBaseURL") ?? "") ?? URL(string: "https://api.netconfirm.app")!
    }
    var dashboardURL: URL {
        URL(string: d.string(forKey: "cloudDashboard") ?? "") ?? URL(string: "https://app.netconfirm.app/")!
    }
    var teamName: String? { if case .paired(let t) = state { return t } else { return nil } }

    private init() {
        if Keychain.read() != nil, let team = d.string(forKey: "cloudTeam") {
            state = .paired(team: team)
        }
        if let data = d.data(forKey: Self.queueKey), let q = try? JSONDecoder().decode([ReportCheck].self, from: data) {
            queue = q
        }
    }

    func start() {
        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in await CloudSync.shared.sendSleep(reason: "sleep") }
        }
        ws.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in await CloudSync.shared.sendHeartbeat() }
        }
        scheduleHeartbeat()
    }

    // MARK: - 绑定

    func pair(code: String, deviceName: String) async {
        isBusy = true
        lastError = nil
        defer { isBusy = false }
        struct Body: Encodable { let code: String; let name: String; let platform: String; let app_version: String }
        struct Resp: Decodable { let token: String; let team: Team }
        struct Team: Decodable { let name: String; let dashboard: String? }
        do {
            let r: Resp = try await call("POST", "/v1/devices/pair", body: Body(
                code: code, name: deviceName, platform: Self.platform, app_version: Self.appVersion), auth: false)
            Keychain.save(r.token)
            d.set(r.team.name, forKey: "cloudTeam")
            if let dash = r.team.dashboard { d.set(dash, forKey: "cloudDashboard") }
            queue.removeAll()
            saveQueue()
            state = .paired(team: r.team.name)
            scheduleHeartbeat()
        } catch {
            lastError = describe(error)
        }
    }

    func unpair() async {
        isBusy = true
        defer { isBusy = false }
        struct Empty: Encodable {}
        _ = try? await call("DELETE", "/v1/device", body: Empty()) as OK
        forgetPairing(message: nil)
    }

    private func forgetPairing(message: String?) {
        Keychain.delete()
        d.removeObject(forKey: "cloudTeam")
        queue.removeAll()
        saveQueue()
        state = .unpaired
        lastError = message
        heartbeat?.invalidate()
        heartbeat = nil
    }

    // MARK: - 上报

    /// 每次检测完成后调用：先放进队列，再尽量发送（断网时留在队列里，恢复后补传）
    func record(_ record: CheckRecord) {
        guard case .paired = state else { return }
        queue.append(ReportCheck(record))
        if queue.count > Self.queueLimit { queue.removeFirst(queue.count - Self.queueLimit) }
        saveQueue()
        Task { await flush() }
    }

    func flush() async {
        guard case .paired = state, !queue.isEmpty else { return }
        struct Body: Encodable { let checks: [ReportCheck]; let app_version: String }
        let batch = queue
        do {
            let _: OK = try await call("POST", "/v1/report", body: Body(checks: batch, app_version: Self.appVersion))
            queue.removeFirst(min(batch.count, queue.count))
            saveQueue()
            markSynced()
        } catch {
            handle(error)
        }
    }

    func sendHeartbeat() async {
        guard case .paired = state else { return }
        if !queue.isEmpty { await flush(); return }
        struct Empty: Encodable {}
        do {
            let _: OK = try await call("POST", "/v1/heartbeat", body: Empty())
            markSynced()
        } catch {
            handle(error)
        }
    }

    func sendSleep(reason: String) async {
        guard case .paired = state else { return }
        struct Body: Encodable { let reason: String }
        _ = try? await call("POST", "/v1/sleep", body: Body(reason: reason), timeout: 3) as OK
    }

    /// 退出 App 时调用：同步等最多 2 秒，让云端知道这是主动退出，不按离线告警
    nonisolated static func sendQuitBlocking() {
        guard let token = Keychain.read() else { return }
        let base = URL(string: UserDefaults.standard.string(forKey: "cloudBaseURL") ?? "") ?? URL(string: "https://api.netconfirm.app")!
        var req = URLRequest(url: base.appendingPathComponent("v1/sleep"), timeoutInterval: 2)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.setValue("Bearer \(token)", forHTTPHeaderField: "authorization")
        req.httpBody = Data(#"{"reason":"quit"}"#.utf8)
        let done = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: req) { _, _, _ in done.signal() }.resume()
        _ = done.wait(timeout: .now() + 2)
    }

    private func scheduleHeartbeat() {
        heartbeat?.invalidate()
        guard case .paired = state else { return }
        let t = Timer(timeInterval: 300, repeats: true) { _ in
            Task { @MainActor in await CloudSync.shared.sendHeartbeat() }
        }
        t.tolerance = 20
        RunLoop.main.add(t, forMode: .common)
        heartbeat = t
    }

    private func markSynced() {
        lastSync = Date()
        lastError = nil
    }

    private func handle(_ error: Error) {
        if case CloudError.http(401, _) = error {
            forgetPairing(message: L("cloud.removed"))
            return
        }
        lastError = describe(error)
    }

    private func saveQueue() {
        d.set(try? JSONEncoder().encode(queue), forKey: Self.queueKey)
    }

    // MARK: - 网络

    enum CloudError: LocalizedError {
        case http(Int, String)
        var errorDescription: String? {
            switch self {
            case .http(_, let code):
                switch code {
                case "invalid_code": return L("cloud.invalidCode")
                case "device_limit": return L("cloud.deviceLimit")
                default: return L("cloud.serverError", code)
                }
            }
        }
    }
    private struct OK: Decodable {}

    private func describe(_ error: Error) -> String {
        if let e = error as? CloudError { return e.localizedDescription }
        return L("cloud.cannotConnect", error.localizedDescription)
    }

    private func call<B: Encodable, R: Decodable>(_ method: String, _ path: String, body: B, auth: Bool = true, timeout: TimeInterval = 15) async throws -> R {
        var req = URLRequest(url: baseURL.appendingPathComponent(String(path.dropFirst())), timeoutInterval: timeout)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.setValue("NetConfirm/\(Self.appVersion) (macOS)", forHTTPHeaderField: "user-agent")
        if auth {
            guard let token = Keychain.read() else { throw CloudError.http(401, "no_token") }
            req.setValue("Bearer \(token)", forHTTPHeaderField: "authorization")
        }
        req.httpBody = try JSONEncoder().encode(body)
        let (data, resp) = try await URLSession.shared.data(for: req)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let code = (try? JSONDecoder().decode([String: String?].self, from: data))?["error"] ?? nil
            throw CloudError.http(status, code ?? "HTTP \(status)")
        }
        return try JSONDecoder().decode(R.self, from: data)
    }

    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }
    static var platform: String {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return "macOS \(v.majorVersion).\(v.minorVersion)"
    }
}

/// 上报给云端的一次检测
struct ReportCheck: Codable {
    struct Result: Codable { let family: String; let ip: String?; let source: String?; let status: String; let error: String? }
    let at: Int
    let results: [Result]

    init(_ r: CheckRecord) {
        at = Int(r.date.timeIntervalSince1970)
        results = r.results.map { f in
            let status: String
            if f.error != nil { status = "unreachable" }
            else if f.notConfigured { status = "unset" }
            else { status = f.matched ? "ok" : "bad" }
            return Result(family: f.family.rawValue, ip: f.ip, source: f.source, status: status, error: f.error.map { String($0.prefix(200)) })
        }
    }
}

/// 设备令牌存在钥匙串里，不放在偏好设置文件中
enum Keychain {
    #if DEBUG
    // 调试构建用单独的条目，不读正式版的配对凭据（也不会触发钥匙串授权弹窗）
    private static let service = "io.github.tianqild.netconfirm.cloud.debug"
    #else
    private static let service = "io.github.tianqild.netconfirm.cloud"
    #endif
    private static let account = "device-token"

    private static var base: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
    }

    static func save(_ token: String) {
        delete()
        var q = base
        q[kSecValueData as String] = Data(token.utf8)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(q as CFDictionary, nil)
    }

    static func read() -> String? {
        var q = base
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete() {
        SecItemDelete(base as CFDictionary)
    }
}
