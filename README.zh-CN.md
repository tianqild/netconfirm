<p align="center"><img src="docs/icon.png" width="128" alt="NetConfirm 图标"></p>

<h1 align="center">NetConfirm</h1>

<p align="center"><b>macOS 菜单栏出口 IP 监控工具。</b><br>IP 变了、VPN 断了、代理掉了，图标立刻变红：出口 IP 符合预期显示 🟢，否则显示 🔴。</p>

<p align="center"><a href="https://netconfirm.app/">官网</a> · <a href="https://netconfirm.app/download/NetConfirm.dmg">下载</a> · <a href="README.md">English</a></p>

---

不想每天手动打开 [ip.sb](https://ip.sb) 确认网络、VPN 或代理是否正确？NetConfirm 在后台替你定时检查，结果直接显示为菜单栏上的彩色圆点。

## 适合这些场景

- **确认 VPN 有没有开**：一眼看出流量是走 VPN 还是本地宽带，VPN 断开时马上提醒。
- **确认静态 IP 没有变**：住宅静态 IP、机房 IP、公司 IP 白名单是否还对得上。
- **公网 IP 变化提醒**：IP 一变就通知你；用团队版还能推送到企业微信、飞书、钉钉、Slack、邮件等。
- **跨境电商多店铺防关联**：确认每个店铺的电脑始终用自己的出口 IP，在平台判定关联之前发现“多个店铺用了同一个 IP”。
- **代理分流（规则模式）**：检查某个网站实际看到的出口 IP，因为不同网站可能走不同线路。

## 功能

- **一眼看状态**：🟢 全部符合预期 · 🔴 IP 不符合预期 · 灰色表示访问不到检测站点（网络不通），期间按设置的间隔自动重试（默认 1 分钟），网络恢复或开盖亮屏时立即重测。
- **IPv4 / IPv6 / 两者都测**，各自设置预期 IP，支持单个 IP 和网段（如 `203.0.113.0/24`、`2001:db8::/32`）。
- **检测间隔可设**（默认 10 分钟），另外在网络切换、睡眠唤醒后和手动 ⌘R 时立即检测。
- **可选查询站点**：ip.sb（默认）、ipify、icanhazip、Cloudflare、ipinfo、ident.me、DNSPod（国内），IPv4 / IPv6 可分别选择；设置里可一键“测试全部站点”，查看每个站点看到的 IP。失败间隔 5 秒重试共 3 次，仍失败才变灰；也可开启“失败时自动改用其他站点”。
- **适配代理分流**：规则模式下不同站点可能走不同线路、看到不同 IP，所以默认只用你选的站点，不会因自动换站误报。
- **走系统代理设置**，与浏览器访问 ip.sb 看到的结果一致。
- **通知不打扰**：只在变红、以及从红恢复为绿时通知。
- 最近 20 条记录、点击复制 IP、开机自启。
- **支持 9 种界面语言**：简体中文、繁體中文、English、日本語、한국어、Français、Deutsch、Português、Español，默认跟随系统，可在“设置 → 其他 → 语言”里切换。
- 原生 Swift/AppKit，无第三方依赖，约 1 MB。
- **可选的团队版**：把多台 Mac 绑定到同一个团队，在网页看板集中查看；IP 不对、多台设备共用 IP、设备离线时推送到企业微信、飞书、钉钉、Slack、Discord、Telegram、邮件等。见[团队版](#团队版)。

## 安装

### 直接下载

[下载最新版 DMG](https://netconfirm.app/download/NetConfirm.dmg)（也可以在 [Releases](../../releases) 选择版本），打开后把 `NetConfirm` 拖到 `Applications`（应用程序）。应用已签名并通过苹果公证，可以直接打开。需要 macOS 13 或更高版本，支持 Apple 芯片和 Intel。

### 从源码构建

需要 macOS 13+ 和 Xcode（或命令行工具）。

```bash
git clone https://github.com/tianqild/netconfirm.git
cd netconfirm
./build.sh install
```

自己编译的 App 使用本机签名，只在你自己的电脑上运行没有问题。

## 使用

首次启动会打开设置窗口：填写预期 IP（每行一个），或点击 **添加为预期** 直接使用刚检测到的 IP，几秒后图标变绿。

| 菜单项 | 作用 |
|---|---|
| IPv4 / IPv6 行 | 当前 IP 与状态，点击复制 |
| 立即检测（⌘R） | 马上检测一次 |
| 最近检测记录 | 最近 20 次结果 |
| 设置…（⌘,） | 检测协议、间隔、查询站点、预期 IP、通知、开机自启 |

## 团队版

客户端本身可以完全独立使用。团队版是可选的云端服务（[app.netconfirm.app](https://app.netconfirm.app/)，公测期间免费），提供多设备看板、离线检测和告警推送。

1. 用邮箱在 app.netconfirm.app 注册，点“添加设备”获取配对码。
2. 在客户端打开 **设置 → 团队版**，输入配对码绑定。一个配对码 30 分钟内可以绑定多台 Mac。

用脚本批量绑定：

```bash
/Applications/NetConfirm.app/Contents/MacOS/NetConfirm --pair ABCD-EF23 --name "美国站 · 店铺 A"
/Applications/NetConfirm.app/Contents/MacOS/NetConfirm --cloud-status
```

绑定后，客户端会上报每次检测（出口 IP、查询站点、结果、时间），每 5 分钟发一次心跳，并在合盖休眠或退出 App 时告知云端，这些情况不会被当作离线。设备令牌保存在钥匙串里。相关代码在 `Sources/NetConfirm/Core/CloudSync.swift`；云端服务本身不在这个仓库里。

## 开发

```bash
swift build
.build/debug/NetConfirm --self-test     # 规则匹配自检
.build/debug/NetConfirm --check-once    # 命令行跑一次检测
.build/debug/NetConfirm --test-sites    # 测试所有查询站点
swift scripts/make-icon.swift . && iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns   # 重新生成图标
```

开发时让团队同步连接本地服务器：`defaults write io.github.tianqild.netconfirm cloudBaseURL http://127.0.0.1:8787`（删除这个键即恢复）。

### 发布新版本

修改 `VERSION`，然后在本机打包。脚本会用钥匙串里的 Developer ID 证书签名、提交苹果公证并装订票据，生成 `build/NetConfirm-x.y.z.dmg` 和 `.zip`：

```bash
./build.sh release
git tag v1.3.0 && git push origin v1.3.0
gh release create v1.3.0 build/NetConfirm-1.3.0.dmg build/NetConfirm-1.3.0.zip --title "NetConfirm v1.3.0" --notes-file .github/release-notes.md
```

签名需要 Developer ID Application 证书，公证需要 `xcrun notarytool store-credentials` 保存的凭据（默认名 `netconfirm-notary`）。没有证书时脚本会退回本机签名，这样打出的包在别的 Mac 上会被拦截。GitHub Actions 只负责在每次推送时编译和自检，不发布安装包。

## 隐私

不使用团队版时，NetConfirm 只会向你选择的 IP 查询站点发送普通 HTTPS 请求（开启自动改用其他站点、或点击测试全部站点时，才会访问其他站点）。设置和检测记录保存在本机 `~/Library/Preferences/io.github.tianqild.netconfirm.plist`，没有任何统计上报。

绑定团队版后，客户端还会把[团队版](#团队版)一节所述的数据发送到 app.netconfirm.app，详见[隐私说明](https://netconfirm.app/privacy)。

## 参与贡献

欢迎提 Issue 和 Pull Request。提交修改前请先运行 `swift build && .build/debug/NetConfirm --self-test`。发现安全问题请看 [SECURITY.md](SECURITY.md)。

也欢迎改进翻译：所有界面文案都在 [`Sources/NetConfirm/App/Strings.swift`](Sources/NetConfirm/App/Strings.swift)，每条一行，包含 9 种语言。

## 许可证

[MIT](LICENSE)
