import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()
    private var statusController: StatusItemController?
    private let settingsWindow = SettingsWindowController()
    /// 菜单栏 App 没有窗口时会被系统“打盹”（App Nap），定时器可能被推迟好几分钟；
    /// 声明正在进行用户关心的后台工作，但不阻止 Mac 正常睡眠
    private var activity: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        installMainMenu()
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .suddenTerminationDisabled],
            reason: "定时检测出口 IP")
        Notifier.setup()
        statusController = StatusItemController(model: model) { [weak self] in self?.showSettings() }
        model.start()
        CloudSync.shared.start()
        // 首次使用：还没设置预期 IP 时直接打开设置
        if Settings.shared.needsSetup { showSettings() }
    }

    func applicationWillTerminate(_ notification: Notification) {
        // 告诉云端这是主动退出，不按“设备离线”告警
        CloudSync.sendQuitBlocking()
    }

    func showSettings() {
        settingsWindow.show(model: model)
    }

    /// 菜单栏应用默认没有主菜单，设置窗口里的 ⌘C/⌘V/⌘A 需要 Edit 菜单才能工作
    private func installMainMenu() {
        let main = NSMenu()

        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: "退出 NetConfirm", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        main.addItem(appItem)

        let editItem = NSMenuItem()
        let edit = NSMenu(title: "编辑")
        edit.addItem(withTitle: "撤销", action: Selector(("undo:")), keyEquivalent: "z")
        let redo = edit.addItem(withTitle: "重做", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        edit.addItem(.separator())
        edit.addItem(withTitle: "剪切", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "复制", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "粘贴", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "全选", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = edit
        main.addItem(editItem)

        NSApp.mainMenu = main
    }
}

@main
enum NetConfirmMain {
    @MainActor
    static func main() {
        let args = CommandLine.arguments

        if args.contains("--self-test") {
            let ok = RuleMatcher.selfTest() && CheckRecord.selfTest() && IPProvider.selfTest()
            print(ok ? "自检通过" : "自检失败")
            exit(ok ? 0 : 1)
        }

        // 命令行单次检测，便于调试：NetConfirm --check-once
        if args.contains("--check-once") {
            Task { @MainActor in
                for f in IPFamily.allCases {
                    let rules = RuleMatcher.parse(Settings.shared.expected(for: f), family: f).rules
                    let r = await AppModel.checkFamily(f, rules: rules, providers: Settings.shared.providerChain(for: f))
                    print("\(f.label): ip=\(r.ip ?? "-") source=\(r.source ?? "-") status=\(r.statusText)\(r.error.map { " error=\($0)" } ?? "")")
                }
                exit(0)
            }
            RunLoop.main.run()
        }

        // 命令行绑定团队（便于批量部署）：NetConfirm --pair ABCD-EF23 [--name "美国站 · 店铺 A"]
        if let i = args.firstIndex(of: "--pair"), i + 1 < args.count {
            let code = args[i + 1]
            let name = args.firstIndex(of: "--name").flatMap { $0 + 1 < args.count ? args[$0 + 1] : nil }
                ?? Host.current().localizedName ?? "Mac"
            Task { @MainActor in
                await CloudSync.shared.pair(code: code, deviceName: name)
                if let team = CloudSync.shared.teamName {
                    print("已绑定到团队：\(team)。下次启动 NetConfirm 后开始上报。")
                    exit(0)
                }
                print("绑定失败：\(CloudSync.shared.lastError ?? "未知错误")")
                exit(1)
            }
            RunLoop.main.run()
        }

        // 查看云端绑定状态：NetConfirm --cloud-status
        if args.contains("--cloud-status") {
            let c = CloudSync.shared
            print(c.teamName.map { "已绑定：\($0)（\(c.baseURL.absoluteString)）" } ?? "未绑定团队")
            exit(0)
        }

        // 逐个测试所有查询站点：NetConfirm --test-sites
        if args.contains("--test-sites") {
            Task { @MainActor in
                for f in IPFamily.allCases {
                    for line in await SiteTester.run(families: [f]) { print(line.description) }
                }
                exit(0)
            }
            RunLoop.main.run()
        }

        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
