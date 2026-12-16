import Foundation

/// IP 查询站点。入选标准：HTTPS、免注册、无需 API Key、IPv4/IPv6 各有独立地址（保证只走指定协议），
/// 返回纯文本 IP 或可稳定解析的格式，响应快、对每几分钟一次的查询无频率限制。
struct IPProvider: Identifiable, Hashable {
    enum Format: Hashable {
        /// 响应正文就是 IP
        case plain
        /// Cloudflare /cdn-cgi/trace：多行 key=value，取 ip= 那一行
        case trace
    }

    let id: String
    let name: String
    let note: String
    let v4: URL?
    let v6: URL?
    var format: Format = .plain

    func url(for family: IPFamily) -> URL? { family == .v4 ? v4 : v6 }
    func supports(_ family: IPFamily) -> Bool { url(for: family) != nil }

    /// 从响应正文中取出 IP 字符串（是否为合法地址由调用方校验）
    func extractIP(from body: String) -> String {
        switch format {
        case .plain:
            return body.trimmingCharacters(in: .whitespacesAndNewlines)
        case .trace:
            for line in body.split(whereSeparator: \.isNewline) where line.hasPrefix("ip=") {
                return String(line.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            }
            return ""
        }
    }

    static let defaultID = "ipsb"

    static let all: [IPProvider] = [
        IPProvider(id: "ipsb", name: "ip.sb", note: "provider.default",
                   v4: URL(string: "https://api-ipv4.ip.sb/ip"),
                   v6: URL(string: "https://api-ipv6.ip.sb/ip")),
        IPProvider(id: "ipify", name: "ipify.org", note: "provider.ipify",
                   v4: URL(string: "https://api.ipify.org"),
                   v6: URL(string: "https://api6.ipify.org")),
        IPProvider(id: "icanhazip", name: "icanhazip.com", note: "provider.icanhazip",
                   v4: URL(string: "https://ipv4.icanhazip.com"),
                   v6: URL(string: "https://ipv6.icanhazip.com")),
        IPProvider(id: "cloudflare", name: "Cloudflare", note: "1.1.1.1 trace",
                   v4: URL(string: "https://1.1.1.1/cdn-cgi/trace"),
                   v6: URL(string: "https://[2606:4700:4700::1111]/cdn-cgi/trace"),
                   format: .trace),
        IPProvider(id: "ipinfo", name: "ipinfo.io", note: "",
                   v4: URL(string: "https://ipinfo.io/ip"),
                   v6: URL(string: "https://v6.ipinfo.io/ip")),
        IPProvider(id: "identme", name: "ident.me", note: "",
                   v4: URL(string: "https://v4.ident.me"),
                   v6: URL(string: "https://v6.ident.me")),
        IPProvider(id: "dnspod", name: "DNSPod", note: "provider.dnspod",
                   v4: URL(string: "https://ipv4.ddnspod.com"),
                   v6: URL(string: "https://ipv6.ddnspod.com")),
    ]

    static func find(_ id: String) -> IPProvider? { all.first { $0.id == id } }

    /// note 是文案表的 key；不在表里的（如 "1.1.1.1 trace"）原样显示
    var label: String { note.isEmpty ? name : "\(name) (\(L(note)))" }
}

extension IPProvider {
    /// 站点表与响应解析自检
    static func selfTest() -> Bool {
        var ok = Set(all.map(\.id)).count == all.count && find(defaultID) != nil
        let cf = find("cloudflare")!
        ok = ok && cf.extractIP(from: "fl=1\nh=1.1.1.1\nip=203.0.113.9\nts=1\n") == "203.0.113.9"
        ok = ok && find("ipsb")!.extractIP(from: " 2001:db8::1\n") == "2001:db8::1"
        if !ok { print("provider self-test failed") }
        return ok
    }
}
