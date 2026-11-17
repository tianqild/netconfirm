import AppKit
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: Settings
    @ObservedObject var model: AppModel
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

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
        .frame(width: 500, height: 560)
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
