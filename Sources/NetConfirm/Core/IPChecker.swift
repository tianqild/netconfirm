import Foundation

/// 通过公网站点查询本机出口 IP。默认走系统代理设置，与浏览器访问 ip.sb 看到的结果一致。
enum IPChecker {
    struct CheckError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    /// 按 providers 顺序查询，前一个失败才用下一个
    static func fetch(_ family: IPFamily, providers: [IPProvider]) async throws -> (ip: String, source: String) {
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

        var lastError = L("check.unknownError")
        for ep in providers {
            guard let url = ep.url(for: family) else {
                lastError = L("check.unsupported", ep.name, family.label)
                continue
            }
            do {
                let (data, resp) = try await session.data(from: url)
                let code = (resp as? HTTPURLResponse)?.statusCode ?? -1
                guard code == 200 else {
                    lastError = L("check.http", ep.name, String(code))
                    continue
                }
                let text = ep.extractIP(from: String(decoding: data, as: UTF8.self))
                guard let parsed = IPUtil.parse(text), parsed.family == family else {
                    lastError = L("check.notAddress", ep.name, family.label)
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

/// 并发测试各查询站点，用于设置页“测试全部站点”和 --test-sites
enum SiteTester {
    struct Line: Identifiable, CustomStringConvertible {
        let provider: IPProvider
        let family: IPFamily
        let ip: String?
        let error: String?
        let seconds: Double
        var id: String { provider.id + family.rawValue }
        var description: String {
            "\(family.label) \(provider.name): " + (ip ?? "failed \(error ?? "")") + String(format: " (%.1fs)", seconds)
        }
    }

    static func run(families: [IPFamily]) async -> [Line] {
        await withTaskGroup(of: Line.self) { group in
            for f in families {
                for p in IPProvider.all where p.supports(f) {
                    group.addTask {
                        let start = Date()
                        do {
                            let r = try await IPChecker.fetch(f, providers: [p])
                            return Line(provider: p, family: f, ip: r.ip, error: nil, seconds: Date().timeIntervalSince(start))
                        } catch {
                            return Line(provider: p, family: f, ip: nil, error: error.localizedDescription,
                                        seconds: Date().timeIntervalSince(start))
                        }
                    }
                }
            }
            var lines: [Line] = []
            for await l in group { lines.append(l) }
            let order = IPProvider.all.map(\.id)
            return lines.sorted {
                ($0.family.rawValue, order.firstIndex(of: $0.provider.id) ?? 0)
                    < ($1.family.rawValue, order.firstIndex(of: $1.provider.id) ?? 0)
            }
        }
    }
}
