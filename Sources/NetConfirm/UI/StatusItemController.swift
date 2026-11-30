import AppKit

@MainActor
final class StatusItemController: NSObject, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let model: AppModel
    private let openSettings: () -> Void

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    private static let historyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return f
    }()

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f
    }()

    init(model: AppModel, openSettings: @escaping () -> Void) {
        self.model = model
        self.openSettings = openSettings
        super.init()
        menu.delegate = self
        menu.autoenablesItems = false
        item.menu = menu
        model.onUpdate = { [weak self] in self?.refreshIcon() }
        refreshIcon()
    }

    // MARK: - 图标

    static func color(for status: OverallStatus) -> NSColor {
        switch status {
        case .ok: return .systemGreen
        case .bad: return .systemRed
        case .unreachable, .unknown: return .systemGray
        }
    }

    /// 状态圆点（非模板图，否则系统会强制渲染成单色）。hollow 为空心圆环，表示尚未检测
    static func dot(_ color: NSColor, diameter: CGFloat = 11, canvas: CGFloat = 18,
                    dimmed: Bool = false, hollow: Bool = false) -> NSImage {
        let img = NSImage(size: NSSize(width: canvas, height: canvas), flipped: false) { rect in
            let r = NSRect(x: (rect.width - diameter) / 2, y: (rect.height - diameter) / 2,
                           width: diameter, height: diameter)
            let alpha: CGFloat = dimmed ? 0.4 : 1
            if hollow {
                color.withAlphaComponent(alpha).setStroke()
                let ring = NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1))
                ring.lineWidth = 2
                ring.stroke()
                return true
            }
            color.withAlphaComponent(alpha).setFill()
            NSBezierPath(ovalIn: r).fill()
            NSColor.black.withAlphaComponent(0.18).setStroke()
            let border = NSBezierPath(ovalIn: r.insetBy(dx: 0.5, dy: 0.5))
            border.lineWidth = 1
            border.stroke()
            return true
        }
        img.isTemplate = false
        return img
    }

    func refreshIcon() {
        guard let button = item.button else { return }
        let status = model.status
        button.image = Self.dot(Self.color(for: status), dimmed: model.isChecking, hollow: status == .unknown)
        var tip = "NetConfirm"
        if status == .unreachable { tip += "\n网络不通：无法访问 IP 检测站点" }
        if let l = model.latest {
            tip += "\n" + l.results.map { "\($0.family.label)：\($0.ip ?? "—") \($0.statusText)" }.joined(separator: "\n")
        }
        if model.isChecking { tip += "\n正在检测…" }
        button.toolTip = tip
    }

    // MARK: - 菜单

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        if let rec = model.latest {
            if rec.status == .unreachable {
                let r = model.settings.retrySeconds
                menu.addItem(info("⚠︎ 网络不通，\(r < 60 ? "\(r) 秒" : "\(r / 60) 分钟")内自动重试；网络恢复时会立即重测"))
            }
            for r in rec.results {
                let color = Self.color(for: r.status)
                let title = "\(r.family.label)   \(r.ip ?? "—")   \(r.statusText)"
                let mi = NSMenuItem(title: title, action: r.ip == nil ? nil : #selector(copyIP(_:)), keyEquivalent: "")
                mi.target = self
                mi.representedObject = r.ip
                mi.image = Self.dot(color, diameter: 8, canvas: 12)
                mi.isEnabled = r.ip != nil
                mi.toolTip = r.ip == nil ? nil : "点击复制 IP"
                menu.addItem(mi)
                if let err = r.error {
                    menu.addItem(info("      原因：" + truncate(err, 70)))
                }
            }
            let ago = Self.relativeFormatter.localizedString(for: rec.date, relativeTo: Date())
            let src = rec.results.compactMap(\.source).joined(separator: ", ")
            var line = "上次检测：\(Self.timeFormatter.string(from: rec.date))（\(ago)）"
            if !src.isEmpty { line += " · \(src)" }
            menu.addItem(info(line))
        } else {
            menu.addItem(info("尚未检测"))
        }

        if model.isChecking {
            menu.addItem(info("正在检测…"))
        } else if let next = model.nextCheck {
            menu.addItem(info("下次检测：\(Self.timeFormatter.string(from: next))（每 \(model.settings.intervalMinutes) 分钟）"))
        }

        menu.addItem(.separator())

        let check = NSMenuItem(title: "立即检测", action: #selector(checkNow), keyEquivalent: "r")
        check.target = self
        check.isEnabled = !model.isChecking
        menu.addItem(check)

        // 首次使用：一键把当前 IP 设为预期
        for r in model.latest?.results ?? [] where r.notConfigured {
            guard let ip = r.ip else { continue }
            let mi = NSMenuItem(title: "将 \(ip) 设为预期 \(r.family.label)", action: #selector(useAsExpected(_:)), keyEquivalent: "")
            mi.target = self
            mi.representedObject = [r.family.rawValue, ip]
            menu.addItem(mi)
        }

        let historyItem = NSMenuItem(title: "最近检测记录", action: nil, keyEquivalent: "")
        historyItem.submenu = buildHistoryMenu()
        menu.addItem(historyItem)

        menu.addItem(.separator())

        // 团队版入口：已绑定时打开看板，未绑定时打开设置里的团队版介绍
        let cloud = CloudSync.shared
        if let team = cloud.teamName {
            let mi = NSMenuItem(title: "打开团队看板（\(team)）", action: #selector(openDashboard), keyEquivalent: "")
            mi.target = self
            menu.addItem(mi)
            if let err = cloud.lastError {
                menu.addItem(info("      云端同步失败：" + truncate(err, 60)))
            }
        } else {
            let mi = NSMenuItem(title: "团队版：多台设备看板与告警…", action: #selector(showSettings), keyEquivalent: "")
            mi.target = self
            menu.addItem(mi)
        }

        let settingsItem = NSMenuItem(title: "设置…", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        let quit = NSMenuItem(title: "退出 NetConfirm", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
    }

    private func buildHistoryMenu() -> NSMenu {
        let sub = NSMenu()
        sub.autoenablesItems = false
        let records = model.history.prefix(20)
        if records.isEmpty {
            sub.addItem(info("暂无记录"))
            return sub
        }
        for rec in records {
            let parts = rec.results.map { r -> String in
                switch r.status {
                case .unreachable: return "\(r.family.label) 网络不通"
                default: return "\(r.family.label) \(r.ip ?? "—") \(r.matched ? "✓" : "✗")"
                }
            }
            let mi = NSMenuItem(title: "\(Self.historyFormatter.string(from: rec.date))   " + parts.joined(separator: "   "),
                                action: nil, keyEquivalent: "")
            mi.image = Self.dot(Self.color(for: rec.status), diameter: 8, canvas: 12)
            mi.isEnabled = true
            mi.toolTip = rec.results.compactMap(\.error).joined(separator: "\n").nilIfEmpty
            sub.addItem(mi)
        }
        return sub
    }

    private func info(_ title: String) -> NSMenuItem {
        let mi = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        mi.isEnabled = false
        return mi
    }

    private func truncate(_ s: String, _ n: Int) -> String {
        s.count > n ? String(s.prefix(n)) + "…" : s
    }

    // MARK: - Actions

    @objc private func copyIP(_ sender: NSMenuItem) {
        guard let ip = sender.representedObject as? String else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(ip, forType: .string)
    }

    @objc private func useAsExpected(_ sender: NSMenuItem) {
        guard let pair = sender.representedObject as? [String], pair.count == 2,
              let f = IPFamily(rawValue: pair[0]) else { return }
        model.settings.setExpected(pair[1], for: f)
    }

    @objc private func checkNow() { model.checkNow() }
    @objc private func openDashboard() { NSWorkspace.shared.open(CloudSync.shared.dashboardURL) }
    @objc private func showSettings() { openSettings() }
    @objc private func quit() { NSApp.terminate(nil) }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
