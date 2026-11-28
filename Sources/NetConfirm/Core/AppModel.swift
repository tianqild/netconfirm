import AppKit
import Combine
import Network

/// 负责调度检测、保存结果和历史记录
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var history: [CheckRecord] = []
    @Published private(set) var isChecking = false
    @Published private(set) var nextCheck: Date?

    /// 状态变化时回调（刷新菜单栏图标）
    var onUpdate: (() -> Void)?

    let settings = Settings.shared
    private var timer: Timer?
    private var soonTask: Task<Void, Never>?
    private var pendingRecheck = false
    private let pathMonitor = NWPathMonitor()
    private var lastPathSignature: String?
    private var lastPathCheck = Date.distantPast
    private var bag = Set<AnyCancellable>()
    private static let historyKey = "history"
    private static let historyLimit = 50

    var latest: CheckRecord? { history.first }

    var status: OverallStatus {
        latest?.status ?? .unknown
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.historyKey),
           let h = try? JSONDecoder().decode([CheckRecord].self, from: data) {
            history = h
        }
    }

    func start() {
        // 1. 网络变化（切换 Wi-Fi、插拔网线、VPN 连接/断开）
        pathMonitor.pathUpdateHandler = { [weak self] path in
            let sig = AppModel.signature(of: path)
            Task { @MainActor in self?.pathChanged(sig) }
        }
        pathMonitor.start(queue: DispatchQueue(label: "netconfirm.path"))

        // 2. 睡眠唤醒
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.checkSoon(after: 5) }
        }

        // 3. 设置变化
        settings.$intervalMinutes
            .dropFirst()
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.scheduleTimer() }
            .store(in: &bag)

        Publishers.MergeMany(
            settings.$mode.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            settings.$expectedV4.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            settings.$expectedV6.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            settings.$providerV4.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            settings.$providerV6.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            settings.$useFallback.dropFirst().map { _ in () }.eraseToAnyPublisher()
        )
        .debounce(for: .seconds(1.2), scheduler: DispatchQueue.main)
        .sink { [weak self] in self?.checkNow() }
        .store(in: &bag)

        checkNow()
    }

    /// 系统在网络没有实际变化时也会频繁回调（Wi-Fi 例行刷新等，实测十几秒一次），
    /// 只有这些关键属性变了才算“网络变化”：连通状态、网卡列表（含 VPN 的虚拟网卡）、网关、协议支持
    nonisolated static func signature(of p: NWPath) -> String {
        let ifs = p.availableInterfaces.map { "\($0.name):\($0.type)" }.sorted().joined(separator: ",")
        let gws = p.gateways.map { "\($0)" }.sorted().joined(separator: ",")
        return "\(p.status)|\(ifs)|\(gws)|\(p.supportsIPv4)|\(p.supportsIPv6)|\(p.isExpensive)|\(p.isConstrained)"
    }

    private func pathChanged(_ signature: String) {
        defer { lastPathSignature = signature }
        // 启动时的首次回调只记录，不重复检测；网络没有实际变化的回调直接忽略
        guard let last = lastPathSignature, last != signature else { return }
        // 网络抖动时（如 VPN 反复重连）最多 30 秒补测一次
        guard Date().timeIntervalSince(lastPathCheck) > 30 else { return }
        lastPathCheck = Date()
        checkSoon(after: 3)
    }

    /// 延迟检测，短时间内多次触发会合并为一次
    func checkSoon(after seconds: Double) {
        soonTask?.cancel()
        soonTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.checkNow()
        }
    }

    func checkNow() {
        Task { await runCheck() }
    }

    private func runCheck() async {
        if isChecking { pendingRecheck = true; return }
        isChecking = true
        timer?.invalidate()
        nextCheck = nil
        onUpdate?()

        let jobs = settings.mode.families.map { f in
            (f, RuleMatcher.parse(settings.expected(for: f), family: f).rules, settings.providerChain(for: f))
        }
        var results: [FamilyResult] = []
        await withTaskGroup(of: FamilyResult.self) { group in
            for (f, rules, providers) in jobs {
                group.addTask { await AppModel.checkFamily(f, rules: rules, providers: providers) }
            }
            for await r in group { results.append(r) }
        }
        results.sort { $0.family.rawValue < $1.family.rawValue }

        let previous = status
        let record = CheckRecord(date: Date(), results: results)
        history.insert(record, at: 0)
        if history.count > Self.historyLimit { history.removeLast(history.count - Self.historyLimit) }
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: Self.historyKey)
        }
        isChecking = false

        let current = status
        // 只在“变红”和“从红恢复为绿”时通知；网络不通（灰）常见于睡眠唤醒、切换网络，不打扰
        let becameBad = current == .bad && previous != .bad
        let recovered = current == .ok && previous == .bad
        if settings.notifyOnChange, becameBad || recovered {
            Notifier.post(record: record)
        }
        // 团队版：同步到云端（未绑定时什么都不做）
        CloudSync.shared.record(record)
        // 刚发现 IP 不符时 60 秒后复查一次：排除瞬时抖动，也让云端能在 1 分钟内确认并告警
        if becameBad { checkSoon(after: 60) }

        scheduleTimer()
        onUpdate?()

        if pendingRecheck {
            pendingRecheck = false
            checkSoon(after: 1)
        }
    }

    /// 单个协议检测：取 IP 失败时间隔 5 秒重试，共 3 次
    nonisolated static func checkFamily(_ f: IPFamily, rules: [IPRule], providers: [IPProvider]) async -> FamilyResult {
        var lastError = ""
        for attempt in 0..<3 {
            if attempt > 0 { try? await Task.sleep(nanoseconds: 5_000_000_000) }
            do {
                let r = try await IPChecker.fetch(f, providers: providers)
                if rules.isEmpty {
                    return FamilyResult(family: f, ip: r.ip, source: r.source, error: nil,
                                        matched: false, notConfigured: true)
                }
                return FamilyResult(family: f, ip: r.ip, source: r.source, error: nil,
                                    matched: RuleMatcher.matches(ip: r.ip, rules: rules))
            } catch {
                lastError = error.localizedDescription
            }
        }
        return FamilyResult(family: f, ip: nil, source: nil, error: lastError, matched: false)
    }

    private func scheduleTimer() {
        guard !isChecking else { return }
        timer?.invalidate()
        var interval = TimeInterval(settings.intervalMinutes * 60)
        // 网络不通时最多 1 分钟后再试，恢复后尽快变回绿/红
        if status == .unreachable { interval = min(interval, 60) }
        nextCheck = Date().addingTimeInterval(interval)
        let t = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.checkNow() }
        }
        t.tolerance = min(30, interval * 0.1)
        RunLoop.main.add(t, forMode: .common) // 菜单展开时也照常触发
        timer = t
        onUpdate?()
    }
}
