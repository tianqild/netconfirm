import AppKit
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: Settings
    @ObservedObject var model: AppModel
    @ObservedObject var cloud = CloudSync.shared
    @State private var pairCode = ""
    @State private var deviceName = Host.current().localizedName ?? "Mac"
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @State private var siteTest: [SiteTester.Line] = []
    @State private var testingSites = false

    var body: some View {
        Form {
            Section("检测") {
                Picker("检测协议", selection: $settings.mode) {
                    ForEach(CheckMode.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)

                HStack {
                    Text("检测间隔")
                    Spacer()
                    TextField("", value: $settings.intervalMinutes, format: .number)
                        .frame(width: 56)
                        .multilineTextAlignment(.trailing)
                    Stepper("", value: $settings.intervalMinutes, in: 1...1440)
                        .labelsHidden()
                    Text("分钟")
                }

                Picker("网络不通时重试间隔", selection: $settings.retrySeconds) {
                    ForEach(Settings.retryOptions, id: \.self) { sec in
                        Text(sec < 60 ? "\(sec) 秒" : "\(sec / 60) 分钟").tag(sec)
                    }
                }
            }

            Section {
                ForEach(settings.mode.families, id: \.self) { f in
                    Picker("\(f.label) 查询站点", selection: Binding(
                        get: { settings.providerID(for: f) },
                        set: { settings.setProviderID($0, for: f) }
                    )) {
                        ForEach(IPProvider.all.filter { $0.supports(f) }) { Text($0.label).tag($0.id) }
                    }
                }
                Toggle("所选站点访问失败时，自动改用其他站点", isOn: $settings.useFallback)
                siteTestView
            } header: {
                Text("查询站点")
            } footer: {
                Text("使用代理分流（规则模式）时，不同站点可能走不同线路、看到不同的出口 IP。请选择和你平时确认用的网站一致的站点；也因此“自动改用其他站点”默认关闭，避免换站后误报。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                expectedEditor(.v4)
                expectedEditor(.v6)
            } header: {
                Text("预期 IP")
            } footer: {
                Text("每行一个，支持单个 IP 或网段（如 203.0.113.0/24），任意一条匹配即算符合；# 之后为注释。图标：🟢 全部符合预期；🔴 IP 不符合预期；⚪️ 灰色为网络不通（访问不到检测站点），恢复后自动重新检测。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                teamSection
            } header: {
                Text("团队版（云端）")
            } footer: {
                Text("把多台 Mac 加入同一个团队：在网页看板集中查看状态，IP 不对、IP 冲突或设备离线时推送到企业微信、飞书、钉钉、Slack、邮件等。公测期间免费。只上传出口 IP 和检测状态。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("其他") {
                Toggle("状态变化时发送通知", isOn: $settings.notifyOnChange)
                    .onChange(of: settings.notifyOnChange) { on in
                        if on { Notifier.requestAuthorization() }
                    }
                Toggle("登录时自动启动", isOn: Binding(
                    get: { launchAtLogin },
                    set: { setLaunchAtLogin($0) }
                ))
                if let loginError {
                    Text(loginError).font(.caption).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 540, height: 720)
    }

    @ViewBuilder
    private var siteTestView: some View {
        HStack {
            Button(testingSites ? "测试中…" : "测试全部站点") {
                testingSites = true
                Task {
                    siteTest = await SiteTester.run(families: settings.mode.families)
                    testingSites = false
                }
            }
            .disabled(testingSites)
            if testingSites { ProgressView().controlSize(.small) }
            Spacer()
        }
        if !siteTest.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                ForEach(siteTest) { line in
                    HStack(spacing: 6) {
                        Text("\(line.family.label) · \(line.provider.name)")
                            .frame(width: 170, alignment: .leading)
                        if let ip = line.ip {
                            let rules = RuleMatcher.parse(settings.expected(for: line.family), family: line.family).rules
                            Text(ip)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(rules.isEmpty ? Color.primary
                                                 : RuleMatcher.matches(ip: ip, rules: rules) ? .green : .red)
                                .textSelection(.enabled)
                        } else {
                            Text("访问失败").foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(String(format: "%.1fs", line.seconds)).foregroundStyle(.secondary)
                    }
                    .font(.caption)
                    .help(line.error ?? "")
                }
            }
        }
    }

    @ViewBuilder
    private func expectedEditor(_ f: IPFamily) -> some View {
        let enabled = settings.mode.families.contains(f)
        let text = Binding(get: { settings.expected(for: f) }, set: { settings.setExpected($0, for: f) })
        let parsed = RuleMatcher.parse(text.wrappedValue, family: f)
        let current = model.latest?.results.first { $0.family == f }?.ip

        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("预期 \(f.label)")
                if !enabled {
                    Text("（未启用检测）").foregroundStyle(.secondary)
                }
            }
            TextField(f == .v4 ? "例如 203.0.113.25" : "例如 2001:db8::1", text: text, axis: .vertical)
                .lineLimit(2...5)
                .font(.system(.body, design: .monospaced))
                .textFieldStyle(.roundedBorder)
            if !parsed.invalid.isEmpty {
                Text("无法识别为 \(f.label)：" + parsed.invalid.joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            if let current {
                HStack(spacing: 6) {
                    Text("当前检测到：\(current)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                    if !RuleMatcher.matches(ip: current, rules: parsed.rules) {
                        Button("添加为预期") {
                            let t = text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)
                            text.wrappedValue = t.isEmpty ? current : t + "\n" + current
                        }
                        .controlSize(.small)
                    }
                }
            }
        }
        .opacity(enabled ? 1 : 0.55)
    }

    @ViewBuilder
    private var teamSection: some View {
        if let team = cloud.teamName {
            LabeledContent("已加入团队", value: team)
            if let last = cloud.lastSync {
                LabeledContent("最近同步", value: last.formatted(date: .omitted, time: .shortened))
            }
            if let err = cloud.lastError {
                Text(err).font(.caption).foregroundStyle(.red)
            }
            HStack {
                Button("打开团队看板") { NSWorkspace.shared.open(cloud.dashboardURL) }
                Spacer()
                Button("解除绑定", role: .destructive) { Task { await cloud.unpair() } }
                    .disabled(cloud.isBusy)
            }
        } else {
            TextField("配对码", text: $pairCode, prompt: Text("在看板里点“添加设备”获取，如 ABCD-EF23"))
                .font(.system(.body, design: .monospaced))
            TextField("设备名称", text: $deviceName, prompt: Text("看板和告警里显示的名字，如“美国站 · 店铺 A”"))
            if let err = cloud.lastError {
                Text(err).font(.caption).foregroundStyle(.red)
            }
            HStack {
                Button(cloud.isBusy ? "绑定中…" : "绑定到团队") {
                    Task {
                        await cloud.pair(code: pairCode, deviceName: deviceName)
                        if cloud.teamName != nil {
                            pairCode = ""
                            model.checkNow() // 绑定后立即上报一次
                        }
                    }
                }
                .disabled(cloud.isBusy || pairCode.trimmingCharacters(in: .whitespaces).count < 8)
                Spacer()
                Button("注册团队版 / 获取配对码") { NSWorkspace.shared.open(cloud.dashboardURL) }
            }
        }
    }

    private func setLaunchAtLogin(_ on: Bool) {
        loginError = nil
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            loginError = "设置失败：\(error.localizedDescription)（请把 NetConfirm.app 放到“应用程序”文件夹后再试）"
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}

@MainActor
final class SettingsWindowController {
    private var window: NSWindow?

    func show(model: AppModel) {
        if window == nil {
            let host = NSHostingController(rootView: SettingsView(settings: .shared, model: model))
            let w = NSWindow(contentViewController: host)
            w.title = "NetConfirm 设置"
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
