import Foundation

/// 通过公网站点查询本机出口 IP。默认走系统代理设置，与浏览器访问 ip.sb 看到的结果一致。
enum IPChecker {
    struct Endpoint {
        let name: String
        let url: URL
    }

    struct CheckError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    /// 按顺序尝试，前一个失败才用下一个
    static func endpoints(for family: IPFamily) -> [Endpoint] {
        let list: [String]
        switch family {
        case .v4:
            list = ["https://api-ipv4.ip.sb/ip", "https://api.ipify.org", "https://ipv4.icanhazip.com"]
        case .v6:
            list = ["https://api-ipv6.ip.sb/ip", "https://api6.ipify.org", "https://ipv6.icanhazip.com"]
        }
        return list.compactMap { s in
            URL(string: s).map { Endpoint(name: $0.host ?? s, url: $0) }
        }
    }

    static func fetch(_ family: IPFamily) async throws -> (ip: String, source: String) {
        // 每次新建 ephemeral session：不复用旧连接、不走缓存，确保网络/代理切换后拿到真实出口
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 10
        config.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        config.urlCache = nil
        config.waitsForConnectivity = false
        // ip.sb 在 Cloudflare 后面，空 UA 可能被拦
        config.httpAdditionalHeaders = [
            "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) NetConfirm/1.0",
            "Accept": "text/plain, */*",
        ]
        let session = URLSession(configuration: config)
        defer { session.invalidateAndCancel() }

        var lastError = "未知错误"
        for ep in endpoints(for: family) {
            do {
                let (data, resp) = try await session.data(from: ep.url)
                let code = (resp as? HTTPURLResponse)?.statusCode ?? -1
                guard code == 200 else {
                    lastError = "\(ep.name) 返回 HTTP \(code)"
                    continue
                }
                let text = String(decoding: data, as: UTF8.self)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                guard let parsed = IPUtil.parse(text), parsed.family == family else {
                    lastError = "\(ep.name) 返回内容不是 \(family.label) 地址"
                    continue
                }
                return (text, ep.name)
            } catch {
                lastError = "\(ep.name)：\(error.localizedDescription)"
            }
        }
        throw CheckError(message: lastError)
    }
}
