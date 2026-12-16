import Foundation
import Network

enum IPUtil {
    /// 解析 IP 字符串，返回协议族和网络字节序的原始字节
    static func parse(_ s: String) -> (family: IPFamily, bytes: [UInt8])? {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return nil }
        if !t.contains(":"), let a = IPv4Address(t) { return (.v4, Array(a.rawValue)) }
        if t.contains(":"), let a = IPv6Address(t) { return (.v6, Array(a.rawValue)) }
        return nil
    }
}

/// 一条预期规则：单个 IP 或 CIDR 网段
struct IPRule: Equatable {
    let family: IPFamily
    let network: [UInt8]
    let prefix: Int
    let text: String

    init?(_ raw: String) {
        let parts = raw.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        guard let parsed = IPUtil.parse(parts[0]) else { return nil }
        let maxBits = parsed.bytes.count * 8
        var p = maxBits
        if parts.count == 2 {
            guard let v = Int(parts[1]), (0...maxBits).contains(v) else { return nil }
            p = v
        }
        family = parsed.family
        network = parsed.bytes
        prefix = p
        text = raw
    }

    func contains(_ bytes: [UInt8]) -> Bool {
        guard bytes.count == network.count else { return false }
        var remaining = prefix
        for i in 0..<bytes.count where remaining > 0 {
            let take = min(8, remaining)
            let mask = UInt8(truncatingIfNeeded: 0xFF << (8 - take))
            if bytes[i] & mask != network[i] & mask { return false }
            remaining -= take
        }
        return true
    }
}

enum RuleMatcher {
    /// 支持换行 / 逗号 / 空格 / 分号分隔，# 之后为注释
    static func tokens(_ text: String) -> [String] {
        text.components(separatedBy: .newlines)
            .map { line in String(line.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first ?? "") }
            .flatMap { $0.components(separatedBy: CharacterSet(charactersIn: ", \t;")) }
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    static func parse(_ text: String, family: IPFamily) -> (rules: [IPRule], invalid: [String]) {
        var rules: [IPRule] = []
        var invalid: [String] = []
        for t in tokens(text) {
            if let r = IPRule(t), r.family == family {
                rules.append(r)
            } else {
                invalid.append(t)
            }
        }
        return (rules, invalid)
    }

    static func matches(ip: String, rules: [IPRule]) -> Bool {
        guard let parsed = IPUtil.parse(ip) else { return false }
        return rules.contains { $0.family == parsed.family && $0.contains(parsed.bytes) }
    }

    /// 简单自检，用 `NetConfirm --self-test` 运行
    static func selfTest() -> Bool {
        func rules(_ s: String, _ f: IPFamily) -> [IPRule] { parse(s, family: f).rules }
        let cases: [(Bool, Bool)] = [
            (matches(ip: "203.0.113.25", rules: rules("203.0.113.25", .v4)), true),
            (matches(ip: "203.0.113.26", rules: rules("203.0.113.25", .v4)), false),
            (matches(ip: "203.0.113.99", rules: rules("203.0.113.0/24", .v4)), true),
            (matches(ip: "203.0.114.1", rules: rules("203.0.113.0/24", .v4)), false),
            (matches(ip: "10.1.2.3", rules: rules("1.1.1.1, 10.0.0.0/8 # office", .v4)), true),
            (matches(ip: "2001:db8::1", rules: rules("2001:0db8:0:0::1", .v6)), true),
            (matches(ip: "2001:db8:abcd::5", rules: rules("2001:db8::/32", .v6)), true),
            (matches(ip: "2001:db9::5", rules: rules("2001:db8::/32", .v6)), false),
            (matches(ip: "203.0.113.25", rules: rules("2001:db8::1", .v6)), false),
            (parse("1.2.3.4\nfoo\n2001:db8::1", family: .v4).invalid == ["foo", "2001:db8::1"], true),
            (parse("1.2.3.4/33", family: .v4).invalid == ["1.2.3.4/33"], true),
        ]
        var ok = true
        for (i, c) in cases.enumerated() where c.0 != c.1 {
            print("rule self-test failed: case \(i)")
            ok = false
        }
        return ok
    }
}
