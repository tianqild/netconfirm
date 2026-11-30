<p align="center"><img src="docs/icon.png" width="128" alt="NetConfirm icon"></p>

<h1 align="center">NetConfirm</h1>

<p align="center">A tiny macOS menu bar app that checks your public IP and turns 🟢 when it's what you expect, 🔴 when it isn't.</p>

<p align="center"><a href="README.zh-CN.md">中文说明</a></p>

---

Tired of opening [ip.sb](https://ip.sb) every day to confirm you're on the right network, VPN, or proxy? NetConfirm does it for you in the background and shows the result as a colored dot in the menu bar.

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

> The UI is currently in Chinese.

## Install

### Download

Grab `NetConfirm-x.y.z.dmg` from [Releases](../../releases), open it, and drag `NetConfirm` onto `Applications`. The app is signed with Developer ID and notarized by Apple, so it opens normally.

### Build from source

Requires macOS 13+ and Xcode (or the Command Line Tools).

```bash
git clone https://github.com/tianqild/netconfirm.git
cd netconfirm
./build.sh install
```

Apps you build yourself are signed locally and run fine on your own Mac.

## Usage

On first launch the settings window opens. Enter your expected IP (one per line), or click **添加为预期** ("add as expected") to use the address that was just detected. The dot turns green within a couple of seconds.

| Menu item | What it does |
|---|---|
| IPv4 / IPv6 line | Current IP and status; click to copy |
| 立即检测 (⌘R) | Check now |
| 最近检测记录 | Last 20 checks |
| 设置… (⌘,) | Settings: protocol, interval, lookup site, expected IPs, notifications, launch at login |

## Development

```bash
swift build
.build/debug/NetConfirm --self-test     # rule-matching tests
.build/debug/NetConfirm --check-once    # run one check in the terminal
.build/debug/NetConfirm --test-sites    # probe every lookup site
swift scripts/make-icon.swift . && iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns   # regenerate icon
```

```
Sources/NetConfirm/
├── App/   App.swift (entry, main menu) · Notifier.swift
├── Core/  AppModel (scheduling, history) · IPProvider (lookup sites) · IPChecker (fetch IP) · RuleMatcher (IP/CIDR) · Settings · Models
└── UI/    StatusItemController (menu bar) · SettingsView (SwiftUI)
```

### Releasing

Bump `VERSION`, then build on a Mac that has the Developer ID certificate. The script signs the app, submits it for notarization, staples the ticket, and writes `build/NetConfirm-x.y.z.dmg` and `.zip`:

```bash
./build.sh release
git tag v1.2.0 && git push origin v1.2.0
gh release create v1.2.0 build/NetConfirm-1.2.0.dmg build/NetConfirm-1.2.0.zip --title "NetConfirm v1.2.0" --notes-file .github/release-notes.md
```

Signing needs a Developer ID Application certificate; notarization needs credentials saved with `xcrun notarytool store-credentials` (default name `netconfirm-notary`). Without a certificate the script falls back to ad-hoc signing, and the build will be blocked on other Macs. GitHub Actions only builds and self-tests on every push; it doesn't publish releases.

## Privacy

NetConfirm only sends a plain HTTPS request to the lookup site you chose (other sites are contacted only if you enable fallback or click "Test all sites"). Settings and history are stored locally in `~/Library/Preferences/io.github.tianqild.netconfirm.plist`. There are no analytics.

## License

[MIT](LICENSE)
