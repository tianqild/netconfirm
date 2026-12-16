# Changelog

## 1.4.0

- Interface in 9 languages: English, Simplified Chinese, Traditional Chinese, Japanese, Korean, French, German, Portuguese (Brazil) and Spanish. Follows the system language by default; change it in Settings → Other → Language, effective immediately
- `--self-test` also checks that every interface string exists in all languages

## 1.3.0

- Optional team plan: pair a Mac with a team at app.netconfirm.app (Settings → Team, or `--pair` on the command line) to get a shared dashboard, offline detection and alerts in Slack, Microsoft Teams, Discord, Telegram, PagerDuty, WeCom, Feishu, DingTalk, email and more
- Recovers from gray faster: configurable retry interval while unreachable, an immediate check when the network comes back or the screen wakes, and no App Nap delays
- Fewer spurious checks: network-change checks only run when the network really changes
- Rechecks 60 seconds after the IP first turns wrong

## 1.2.0

- Choose the IP lookup site separately for IPv4 and IPv6 (ip.sb, ipify, icanhazip, Cloudflare, ipinfo, ident.me, DNSPod), and test all sites from Settings
- Fallback to other sites is optional and off by default, to avoid false reds with split-tunnel proxies
- Signed with Developer ID and notarized by Apple

## 1.1.0

- Gray icon when the lookup sites can't be reached, with automatic retries

## 1.0.0

- First release: menu bar status light for the expected public IP, IPv4/IPv6, CIDR ranges, configurable interval, notifications, launch at login
