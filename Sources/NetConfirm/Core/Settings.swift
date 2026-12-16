import Foundation

@MainActor
final class Settings: ObservableObject {
    static let shared = Settings()
    private let d = UserDefaults.standard

    @Published var mode: CheckMode {
        didSet { d.set(mode.rawValue, forKey: "mode") }
    }

    @Published var intervalMinutes: Int {
        didSet {
            let clamped = min(max(intervalMinutes, 1), 1440)
            if clamped != intervalMinutes { intervalMinutes = clamped; return }
            d.set(intervalMinutes, forKey: "intervalMinutes")
        }
    }

    /// 网络不通（灰色）时多久重试一次
    static let retryOptions = [15, 30, 60, 120, 300]
    @Published var retrySeconds: Int {
        didSet { d.set(retrySeconds, forKey: "retrySeconds") }
    }

    @Published var expectedV4: String {
        didSet { d.set(expectedV4, forKey: "expectedV4") }
    }

    @Published var expectedV6: String {
        didSet { d.set(expectedV6, forKey: "expectedV6") }
    }

    /// IPv4 / IPv6 各自使用的查询站点（IPProvider.id）
    @Published var providerV4: String {
        didSet { d.set(providerV4, forKey: "providerV4") }
    }

    @Published var providerV6: String {
        didSet { d.set(providerV6, forKey: "providerV6") }
    }

    /// 所选站点访问失败时依次尝试其他站点。默认关闭：使用代理分流时，不同站点可能走不同线路、
    /// 看到不同的出口 IP，自动换站可能误报“不符合预期”
    @Published var useFallback: Bool {
        didSet { d.set(useFallback, forKey: "useFallback") }
    }

    /// 界面语言："system" 跟随系统，或 AppLanguage 的 rawValue
    @Published var language: String {
        didSet { d.set(language, forKey: "language") }
    }

    @Published var notifyOnChange: Bool {
        didSet { d.set(notifyOnChange, forKey: "notifyOnChange") }
    }

    private init() {
        mode = CheckMode(rawValue: d.string(forKey: "mode") ?? "") ?? .v4Only
        let iv = d.integer(forKey: "intervalMinutes")
        intervalMinutes = iv > 0 ? iv : 10
        let rs = d.integer(forKey: "retrySeconds")
        retrySeconds = Settings.retryOptions.contains(rs) ? rs : 60
        expectedV4 = d.string(forKey: "expectedV4") ?? ""
        expectedV6 = d.string(forKey: "expectedV6") ?? ""
        providerV4 = IPProvider.find(d.string(forKey: "providerV4") ?? "")?.id ?? IPProvider.defaultID
        providerV6 = IPProvider.find(d.string(forKey: "providerV6") ?? "")?.id ?? IPProvider.defaultID
        useFallback = d.object(forKey: "useFallback") as? Bool ?? false
        language = d.string(forKey: "language") ?? "system"
        notifyOnChange = d.object(forKey: "notifyOnChange") as? Bool ?? true
    }

    func expected(for family: IPFamily) -> String {
        family == .v4 ? expectedV4 : expectedV6
    }

    func setExpected(_ text: String, for family: IPFamily) {
        if family == .v4 { expectedV4 = text } else { expectedV6 = text }
    }

    func providerID(for family: IPFamily) -> String {
        family == .v4 ? providerV4 : providerV6
    }

    func setProviderID(_ id: String, for family: IPFamily) {
        if family == .v4 { providerV4 = id } else { providerV6 = id }
    }

    /// 本次检测要依次尝试的站点：所选站点在前，开启备用时再接上其余站点
    func providerChain(for family: IPFamily) -> [IPProvider] {
        let primary = IPProvider.find(providerID(for: family)) ?? IPProvider.find(IPProvider.defaultID)!
        var chain = [primary]
        if useFallback {
            chain += IPProvider.all.filter { $0.id != primary.id && $0.supports(family) }
        }
        return chain
    }

    /// 启用的协议里是否还有没设置预期 IP 的
    var needsSetup: Bool {
        mode.families.contains { RuleMatcher.parse(expected(for: $0), family: $0).rules.isEmpty }
    }
}
