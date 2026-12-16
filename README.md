<p align="center"><img src="docs/icon.png" width="128" alt="NetConfirm icon"></p>

<h1 align="center">NetConfirm</h1>

<p align="center"><b>Public IP monitor for the macOS menu bar.</b><br>Know the moment your VPN, proxy or static IP changes: 🟢 when your exit IP is what you expect, 🔴 when it isn't.</p>

<p align="center"><a href="https://netconfirm.app/en/">Website</a> · <a href="https://netconfirm.app/download/NetConfirm.dmg">Download</a> · <a href="README.zh-CN.md">中文说明</a></p>

---

Tired of opening [ip.sb](https://ip.sb) every day to confirm you're on the right network, VPN, or proxy? NetConfirm does it for you in the background and shows the result as a colored dot in the menu bar.

## Use cases

- **Is my VPN on?** See at a glance whether traffic leaves through the VPN or your home connection, and get notified if the VPN drops.
- **Has my static IP changed?** Make sure a residential or datacenter static IP, or a company IP allowlist, still matches.
- **Get notified when your public IP changes**, on your Mac or (with the team plan) in Slack, Teams, Discord, Telegram, PagerDuty or email.
- **Multi-store e-commerce**: check that each store's computer keeps its own exit IP, and catch two stores ending up on the same IP before a marketplace links the accounts.
- **Split-tunnel proxies**: check the exit IP that a specific site sees, since rule-based proxies can route different sites differently.

## Features

- **Status at a glance**: 🟢 every enabled check matches · 🔴 the IP doesn't match · gray when the lookup sites can't be reached (network down). While gray it retries on a configurable interval (default 1 minute), and checks right away when the network comes back or the screen wakes.
- **IPv4, IPv6, or both**, each with its own list of expected addresses. Single IPs and CIDR ranges (`203.0.113.0/24`, `2001:db8::/32`) are supported.
- **Configurable interval** (default 10 minutes), plus immediate checks when the network changes, after waking from sleep, or on demand (⌘R).
- **Choose your lookup site**: ip.sb (default), ipify, icanhazip, Cloudflare, ipinfo, ident.me, or DNSPod (mainland China), picked separately for IPv4 and IPv6. "Test all sites" in Settings shows the IP each site sees. 3 attempts 5 seconds apart before showing gray; optional fallback to other sites.
- **Split-tunnel friendly**: with rule-based proxies, different sites can see different exit IPs, so by default only your chosen site is used and fallback is off to avoid false reds.
- **Quiet notifications**: only when the status turns red, or recovers from red to green.
- **Follows system proxy settings**, so you see the same IP a browser would.
- Last-20 check history, click to copy IP, launch at login.
- Native Swift/AppKit, no dependencies, ~1 MB.
- **Optional team plan**: pair several Macs with a team to see them on one dashboard and get alerts (wrong IP, two devices sharing an IP, device offline) in Slack, Microsoft Teams, Discord, Telegram, PagerDuty, WeCom, Feishu, DingTalk, email and more. See [Team plan](#team-plan).

- **Available in 9 languages**: English, 简体中文, 繁體中文, 日本語, 한국어, Français, Deutsch, Português and Español. It follows your system language; change it in Settings → Other → Language.

## Install

### Download

[Download the latest DMG](https://netconfirm.app/download/NetConfirm.dmg) (or pick a version from [Releases](../../releases)), open it, and drag `NetConfirm` onto `Applications`. The app is signed with Developer ID and notarized by Apple, so it opens normally. Requires macOS 13 or later; universal binary for Apple silicon and Intel.

### Build from source

Requires macOS 13+ and Xcode (or the Command Line Tools).

```bash
git clone https://github.com/tianqild/netconfirm.git
cd netconfirm
./build.sh install
```

Apps you build yourself are signed locally and run fine on your own Mac.

## Usage

On first launch the settings window opens. Enter your expected IP (one per line), or click **Add as Expected** to use the address that was just detected. The dot turns green within a couple of seconds.

| Menu item | What it does |
|---|---|
| IPv4 / IPv6 line | Current IP and status; click to copy |
| Set … as Expected | Shown before you've set an expected IP; uses the current IP |
| Check Now (⌘R) | Check right away |
| Recent Checks | Last 20 checks |
| Settings… (⌘,) | Settings: protocol, interval, lookup site, expected IPs, notifications, launch at login |

## Team plan

The app works fully on its own. The team plan is an optional hosted service at [app.netconfirm.app](https://app.netconfirm.app/) (free during the beta) that adds a shared dashboard, offline detection and alert channels.

1. Sign up with your email at app.netconfirm.app and click **Add device** to get a pairing code.
2. In the app, open **Settings → Team Plan (Cloud)**, enter the code and pair. One code pairs several Macs for 30 minutes.

To pair many Macs from a script:

```bash
/Applications/NetConfirm.app/Contents/MacOS/NetConfirm --pair ABCD-EF23 --name "US · Store A"
/Applications/NetConfirm.app/Contents/MacOS/NetConfirm --cloud-status
```

When paired, the app reports each check (exit IP, lookup site, result, time), sends a heartbeat every 5 minutes, and says when the Mac goes to sleep or the app quits, so those aren't reported as offline. The device token is kept in the Keychain. The client code for this is in `Sources/NetConfirm/Core/CloudSync.swift`; the hosted service itself is not part of this repository.

## Development

```bash
swift build
.build/debug/NetConfirm --self-test     # rule-matching tests
.build/debug/NetConfirm --check-once    # run one check in the terminal
.build/debug/NetConfirm --test-sites    # probe every lookup site
swift scripts/make-icon.swift . && iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns   # regenerate icon
```

To point the team sync at a local server while developing: `defaults write io.github.tianqild.netconfirm cloudBaseURL http://127.0.0.1:8787` (delete the key to go back).

```
Sources/NetConfirm/
├── App/   App.swift (entry, main menu) · Notifier.swift
├── Core/  AppModel (scheduling, history) · IPProvider (lookup sites) · IPChecker (fetch IP) · RuleMatcher (IP/CIDR) · Settings · Models · CloudSync (optional team sync)
└── UI/    StatusItemController (menu bar) · SettingsView (SwiftUI)
```

### Releasing

Bump `VERSION`, then build on a Mac that has the Developer ID certificate. The script signs the app, submits it for notarization, staples the ticket, and writes `build/NetConfirm-x.y.z.dmg` and `.zip`:

```bash
./build.sh release
git tag v1.3.0 && git push origin v1.3.0
gh release create v1.3.0 build/NetConfirm-1.3.0.dmg build/NetConfirm-1.3.0.zip --title "NetConfirm v1.3.0" --notes-file .github/release-notes.md
```

Signing needs a Developer ID Application certificate; notarization needs credentials saved with `xcrun notarytool store-credentials` (default name `netconfirm-notary`). Without a certificate the script falls back to ad-hoc signing, and the build will be blocked on other Macs. GitHub Actions only builds and self-tests on every push; it doesn't publish releases.

## Privacy

Without the team plan, NetConfirm only sends a plain HTTPS request to the lookup site you chose (other sites are contacted only if you enable fallback or click "Test all sites"). Settings and history are stored locally in `~/Library/Preferences/io.github.tianqild.netconfirm.plist`. There are no analytics.

With the team plan, the app also sends the data described in [Team plan](#team-plan) to app.netconfirm.app. See the [privacy notice](https://netconfirm.app/en/privacy).

## Contributing

Issues and pull requests are welcome. Please run `swift build && .build/debug/NetConfirm --self-test` before sending a change. To report a security problem, see [SECURITY.md](SECURITY.md).

Translation fixes are welcome too: all interface text is in [`Sources/NetConfirm/App/Strings.swift`](Sources/NetConfirm/App/Strings.swift), one line per string with all 9 languages.

## License

[MIT](LICENSE)
