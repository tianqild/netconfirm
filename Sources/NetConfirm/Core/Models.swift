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
        case .v4Only: return "仅 IPv4"
        case .v6Only: return "仅 IPv6"
        case .both: return "IPv4 + IPv6"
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
        if error != nil { return "检测失败" }
        if notConfigured { return "未设置预期 IP" }
        return matched ? "符合预期" : "不符合预期"
    }
}

/// 一次完整检测（可能包含 IPv4 和 IPv6 两项）
struct CheckRecord: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var results: [FamilyResult]

    /// 所有启用的协议都符合预期才算通过；检测失败也视为不通过（红色）
    var ok: Bool { !results.isEmpty && results.allSatisfy(\.matched) }
}

enum OverallStatus: Equatable {
    case unknown, ok, bad
}
