import Foundation

enum IPFamily: String, Codable, CaseIterable {
    case v4, v6
    var label: String { self == .v4 ? "IPv4" : "IPv6" }
}

enum CheckMode: String, Codable, CaseIterable, Identifiable {
    case v4Only, v6Only, both

    var id: String { rawValue }

    var label: String {
        switch self {
        case .v4Only: return L("mode.v4Only")
        case .v6Only: return L("mode.v6Only")
        case .both: return L("mode.both")
        }
    }

    var families: [IPFamily] {
        switch self {
        case .v4Only: return [.v4]
        case .v6Only: return [.v6]
        case .both: return [.v4, .v6]
        }
    }
}

/// 单个协议（IPv4 / IPv6）的一次检测结果
struct FamilyResult: Codable, Equatable {
    var family: IPFamily
    var ip: String?
    var source: String?
    var error: String?
    var matched: Bool
    var notConfigured: Bool = false

    var statusText: String {
        if error != nil { return L("status.unreachable") }
        if notConfigured { return L("status.notConfigured") }
        return matched ? L("status.ok") : L("status.bad")
    }
}

/// 一次完整检测（可能包含 IPv4 和 IPv6 两项）
struct CheckRecord: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var results: [FamilyResult]

    /// 优先级：拿到 IP 但不符合（红）> 网络不通（灰）> 全部符合（绿）
    var status: OverallStatus {
        if results.isEmpty { return .unknown }
        if results.contains(where: { $0.error == nil && !$0.matched }) { return .bad }
        if results.contains(where: { $0.error != nil }) { return .unreachable }
        return .ok
    }
}

enum OverallStatus: Equatable {
    /// 尚未检测
    case unknown
    /// 全部符合预期（绿）
    case ok
    /// 拿到了 IP 但不符合预期 / 未设置预期（红）
    case bad
    /// 访问不到 IP 检测站点，网络不通（灰）
    case unreachable
}

extension CheckRecord {
    /// 状态优先级自检，用 `NetConfirm --self-test` 运行
    static func selfTest() -> Bool {
        func r(_ f: IPFamily, _ kind: String) -> FamilyResult {
            switch kind {
            case "ok": return FamilyResult(family: f, ip: "1.2.3.4", source: "t", error: nil, matched: true)
            case "bad": return FamilyResult(family: f, ip: "1.2.3.4", source: "t", error: nil, matched: false)
            default: return FamilyResult(family: f, ip: nil, source: nil, error: "timeout", matched: false)
            }
        }
        let cases: [([FamilyResult], OverallStatus)] = [
            ([], .unknown),
            ([r(.v4, "ok")], .ok),
            ([r(.v4, "bad")], .bad),
            ([r(.v4, "down")], .unreachable),
            ([r(.v4, "ok"), r(.v6, "ok")], .ok),
            ([r(.v4, "ok"), r(.v6, "down")], .unreachable),
            ([r(.v4, "bad"), r(.v6, "down")], .bad),
            ([r(.v4, "down"), r(.v6, "down")], .unreachable),
        ]
        var ok = true
        for (i, c) in cases.enumerated() where CheckRecord(date: Date(), results: c.0).status != c.1 {
            print("status self-test failed: case \(i)")
            ok = false
        }
        return ok
    }
}

extension FamilyResult {
    var status: OverallStatus {
        if error != nil { return .unreachable }
        return matched ? .ok : .bad
    }
}
