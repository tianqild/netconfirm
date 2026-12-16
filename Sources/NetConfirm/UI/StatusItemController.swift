import AppKit

@MainActor
final class StatusItemController: NSObject, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let model: AppModel
    private let openSettings: () -> Void

    // 每次按当前界面语言创建，切换语言后立即生效
    private static var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.locale = L10n.locale
        f.dateFormat = "HH:mm:ss"
        return f
    }

    private static var historyFormatter: DateFormatter {
        let f = DateFormatter()
        f.locale = L10n.locale
        f.dateFormat = "MM-dd HH:mm"
        return f
    }

    private static var relativeFormatter: RelativeDateTimeFormatter {
        let f = RelativeDateTimeFormatter()
        f.locale = L10n.locale
        f.unitsStyle = .short
        return f
    }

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
        if status == .unreachable { tip += "\n" + L("tip.unreachable") }
        if let l = model.latest {
            tip += "\n" + l.results.map { "\($0.family.label)：\($0.ip ?? "—") \($0.statusText)" }.joined(separator: "\n")
        }
        if model.isChecking { tip += "\n" + L("menu.checking") }
        button.toolTip = tip
    }

    // MARK: - 菜单

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        if let rec = model.latest {
            if rec.status == .unreachable {
                let r = model.settings.retrySeconds
                menu.addItem(info(L("menu.unreachable", durationText(seconds: r))))
            }
            for r in rec.results {
                let color = Self.color(for: r.status)
                let title = "\(r.family.label)   \(r.ip ?? "—")   \(r.statusText)"
                let mi = NSMenuItem(title: title, action: r.ip == nil ? nil : #selector(copyIP(_:)), keyEquivalent: "")
                mi.target = self
                mi.representedObject = r.ip
                mi.image = Self.dot(color, diameter: 8, canvas: 12)
                mi.isEnabled = r.ip != nil
                mi.toolTip = r.ip == nil ? nil : L("menu.clickToCopy")
                menu.addItem(mi)
                if let err = r.error {
                    menu.addItem(info("      " + L("menu.reason", truncate(err, 70))))
                }
            }
            let ago = Self.relativeFormatter.localizedString(for: rec.date, relativeTo: Date())
            let src = rec.results.compactMap(\.source).joined(separator: ", ")
            var line = L("menu.lastCheck", Self.timeFormatter.string(from: rec.date), ago)
            if !src.isEmpty { line += " · \(src)" }
            menu.addItem(info(line))
        } else {
            menu.addItem(info(L("menu.notChecked")))
        }

        if model.isChecking {
            menu.addItem(info(L("menu.checking")))
        } else if let next = model.nextCheck {
            menu.addItem(info(L("menu.nextCheck", Self.timeFormatter.string(from: next), durationText(seconds: model.settings.intervalMinutes * 60))))
        }

        menu.addItem(.separator())

        let check = NSMenuItem(title: L("menu.checkNow"), action: #selector(checkNow), keyEquivalent: "r")
        check.target = self
        check.isEnabled = !model.isChecking
        menu.addItem(check)

        // 首次使用：一键把当前 IP 设为预期
        for r in model.latest?.results ?? [] where r.notConfigured {
            guard let ip = r.ip else { continue }
            let mi = NSMenuItem(title: L("menu.useAsExpected", ip, r.family.label), action: #selector(useAsExpected(_:)), keyEquivalent: "")
            mi.target = self
            mi.representedObject = [r.family.rawValue, ip]
            menu.addItem(mi)
        }

        let historyItem = NSMenuItem(title: L("menu.history"), action: nil, keyEquivalent: "")
        historyItem.submenu = buildHistoryMenu()
        menu.addItem(historyItem)

        menu.addItem(.separator())

        // 团队版入口：已绑定时打开看板，未绑定时打开设置里的团队版介绍
        let cloud = CloudSync.shared
        if let team = cloud.teamName {
            let mi = NSMenuItem(title: L("menu.openDashboard", team), action: #selector(openDashboard), keyEquivalent: "")
            mi.target = self
            menu.addItem(mi)
            if let err = cloud.lastError {
                menu.addItem(info("      " + L("menu.syncFailed", truncate(err, 60))))
            }
        } else {
            let mi = NSMenuItem(title: L("menu.teamPlan"), action: #selector(showSettings), keyEquivalent: "")
            mi.target = self
            menu.addItem(mi)
        }

        let settingsItem = NSMenuItem(title: L("menu.settings"), action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        let quit = NSMenuItem(title: L("mainmenu.quit"), action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
    }

    private func buildHistoryMenu() -> NSMenu {
        let sub = NSMenu()
        sub.autoenablesItems = false
        let records = model.history.prefix(20)
        if records.isEmpty {
            sub.addItem(info(L("menu.noHistory")))
            return sub
        }
        for rec in records {
            let parts = rec.results.map { r -> String in
                switch r.status {
                case .unreachable: return L("menu.historyUnreachable", r.family.label)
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
