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

    @Published var expectedV4: String {
        didSet { d.set(expectedV4, forKey: "expectedV4") }
    }

    @Published var expectedV6: String {
        didSet { d.set(expectedV6, forKey: "expectedV6") }
    }

    @Published var notifyOnChange: Bool {
        didSet { d.set(notifyOnChange, forKey: "notifyOnChange") }
    }

    private init() {
        mode = CheckMode(rawValue: d.string(forKey: "mode") ?? "") ?? .v4Only
        let iv = d.integer(forKey: "intervalMinutes")
        intervalMinutes = iv > 0 ? iv : 10
        expectedV4 = d.string(forKey: "expectedV4") ?? ""
        expectedV6 = d.string(forKey: "expectedV6") ?? ""
        notifyOnChange = d.object(forKey: "notifyOnChange") as? Bool ?? true
    }

    func expected(for family: IPFamily) -> String {
        family == .v4 ? expectedV4 : expectedV6
    }

    func setExpected(_ text: String, for family: IPFamily) {
        if family == .v4 { expectedV4 = text } else { expectedV6 = text }
    }

    /// 启用的协议里是否还有没设置预期 IP 的
    var needsSetup: Bool {
        mode.families.contains { RuleMatcher.parse(expected(for: $0), family: $0).rules.isEmpty }
    }
}
