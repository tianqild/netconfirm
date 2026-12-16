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
            Section(L("settings.checking")) {
                Picker(L("settings.protocol"), selection: $settings.mode) {
                    ForEach(CheckMode.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)

                HStack {
                    Text(L("settings.interval"))
                    Spacer()
                    TextField("", value: $settings.intervalMinutes, format: .number)
                        .frame(width: 56)
                        .multilineTextAlignment(.trailing)
                    Stepper("", value: $settings.intervalMinutes, in: 1...1440)
                        .labelsHidden()
                    Text(L("settings.minutes"))
                }

                Picker(L("settings.retry"), selection: $settings.retrySeconds) {
                    ForEach(Settings.retryOptions, id: \.self) { sec in
                        Text(durationText(seconds: sec)).tag(sec)
                    }
                }
            }

            Section {
                ForEach(settings.mode.families, id: \.self) { f in
                    Picker(L("settings.site", f.label), selection: Binding(
                        get: { settings.providerID(for: f) },
                        set: { settings.setProviderID($0, for: f) }
                    )) {
                        ForEach(IPProvider.all.filter { $0.supports(f) }) { Text($0.label).tag($0.id) }
                    }
                }
                Toggle(L("settings.fallback"), isOn: $settings.useFallback)
                siteTestView
            } header: {
                Text(L("settings.sites"))
            } footer: {
                Text(L("settings.sitesFooter"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                expectedEditor(.v4)
                expectedEditor(.v6)
            } header: {
                Text(L("settings.expected"))
            } footer: {
                Text(L("settings.expectedFooter"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                teamSection
            } header: {
                Text(L("settings.team"))
            } footer: {
                Text(L("settings.teamFooter"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section(L("settings.other")) {
                Picker(L("settings.language"), selection: $settings.language) {
                    Text(L("settings.languageSystem")).tag("system")
                    ForEach(AppLanguage.allCases) { Text($0.nativeName).tag($0.rawValue) }
                }
                Toggle(L("settings.notify"), isOn: $settings.notifyOnChange)
                    .onChange(of: settings.notifyOnChange) { on in
                        if on { Notifier.requestAuthorization() }
                    }
                Toggle(L("settings.launchAtLogin"), isOn: Binding(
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
            Button(testingSites ? L("settings.testing") : L("settings.testAll")) {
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
                            Text(L("settings.testFailed")).foregroundStyle(.secondary)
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
                Text(L("settings.expectedFamily", f.label))
                if !enabled {
                    Text(L("settings.notEnabled")).foregroundStyle(.secondary)
                }
            }
            TextField(f == .v4 ? L("settings.exampleV4") : L("settings.exampleV6"), text: text, axis: .vertical)
                .lineLimit(2...5)
                .font(.system(.body, design: .monospaced))
                .textFieldStyle(.roundedBorder)
            if !parsed.invalid.isEmpty {
                Text(L("settings.invalid", f.label, parsed.invalid.joined(separator: ", ")))
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            if let current {
                HStack(spacing: 6) {
                    Text(L("settings.current", current))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                    if !RuleMatcher.matches(ip: current, rules: parsed.rules) {
                        Button(L("settings.addAsExpected")) {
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
            LabeledContent(L("settings.joinedTeam"), value: team)
            if let last = cloud.lastSync {
                LabeledContent(L("settings.lastSync"), value: last.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(L10n.locale)))
            }
            if let err = cloud.lastError {
                Text(err).font(.caption).foregroundStyle(.red)
            }
            HStack {
                Button(L("settings.openDashboard")) { NSWorkspace.shared.open(cloud.dashboardURL) }
                Spacer()
                Button(L("settings.unpair"), role: .destructive) { Task { await cloud.unpair() } }
                    .disabled(cloud.isBusy)
            }
        } else {
            TextField(L("settings.pairCode"), text: $pairCode, prompt: Text(L("settings.pairCodePrompt")))
                .font(.system(.body, design: .monospaced))
            TextField(L("settings.deviceName"), text: $deviceName, prompt: Text(L("settings.deviceNamePrompt")))
            if let err = cloud.lastError {
                Text(err).font(.caption).foregroundStyle(.red)
            }
            HStack {
                Button(cloud.isBusy ? L("settings.pairing") : L("settings.pair")) {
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
                Button(L("settings.signUp")) { NSWorkspace.shared.open(cloud.dashboardURL) }
            }
        }
    }

    private func setLaunchAtLogin(_ on: Bool) {
        loginError = nil
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            loginError = L("settings.loginItemError", error.localizedDescription)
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
            w.title = L("settings.title")
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        window?.title = L("settings.title")
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
