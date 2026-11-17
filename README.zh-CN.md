<p align="center"><img src="docs/icon.png" width="128" alt="NetConfirm 图标"></p>

<h1 align="center">NetConfirm</h1>

<p align="center">macOS 菜单栏小工具：自动检测本机出口 IP，符合预期显示 🟢，否则显示 🔴。</p>

<p align="center"><a href="README.md">English</a></p>

---

不想每天手动打开 [ip.sb](https://ip.sb) 确认网络、VPN 或代理是否正确？NetConfirm 在后台替你定时检查，结果直接显示为菜单栏上的彩色圆点。

## 功能

- **一眼看状态**：🟢 全部符合预期 · 🔴 IP 不符合预期 · 灰色表示访问不到检测站点（网络不通），期间每分钟自动重试。
- **IPv4 / IPv6 / 两者都测**，各自设置预期 IP，支持单个 IP 和网段（如 `203.0.113.0/24`、`2001:db8::/32`）。
- **检测间隔可设**（默认 10 分钟），另外在网络切换、睡眠唤醒后和手动 ⌘R 时立即检测。
- **可选查询站点**：ip.sb（默认）、ipify、icanhazip、Cloudflare、ipinfo、ident.me、DNSPod（国内），IPv4 / IPv6 可分别选择；设置里可一键“测试全部站点”，查看每个站点看到的 IP。失败间隔 5 秒重试共 3 次，仍失败才变灰；也可开启“失败时自动改用其他站点”。
- **适配代理分流**：规则模式下不同站点可能走不同线路、看到不同 IP，所以默认只用你选的站点，不会因自动换站误报。
- **走系统代理设置**，与浏览器访问 ip.sb 看到的结果一致。
- **通知不打扰**：只在变红、以及从红恢复为绿时通知。
- 最近 20 条记录、点击复制 IP、开机自启。
- 原生 Swift/AppKit，无第三方依赖，约 1 MB。

## 安装

### 直接下载

1. 在 [Releases](../../releases) 下载 `NetConfirm-x.y.z.dmg`，打开后把 `NetConfirm` 拖到 `Applications`（应用程序）。

   也可以自己打包安装文件：`./build.sh release`，生成 `build/NetConfirm-x.y.z.dmg`。
2. 本应用未经苹果公证，首次打开会被拦截。打开 **系统设置 → 隐私与安全性** 点击 **仍要打开**，或在终端执行：

   ```bash
   xattr -dr com.apple.quarantine /Applications/NetConfirm.app
   ```

### 从源码构建

需要 macOS 13+ 和 Xcode（或命令行工具）。

```bash
git clone https://github.com/tianqild/netconfirm.git
cd netconfirm
./build.sh install
```

自己编译的 App 不带隔离标记，打开时不会被拦截。

## 使用

首次启动会打开设置窗口：填写预期 IP（每行一个），或点击 **添加为预期** 直接使用刚检测到的 IP，几秒后图标变绿。

| 菜单项 | 作用 |
|---|---|
| IPv4 / IPv6 行 | 当前 IP 与状态，点击复制 |
| 立即检测（⌘R） | 马上检测一次 |
| 最近检测记录 | 最近 20 次结果 |
| 设置…（⌘,） | 检测协议、间隔、查询站点、预期 IP、通知、开机自启 |

## 开发

```bash
swift build
.build/debug/NetConfirm --self-test     # 规则匹配自检
.build/debug/NetConfirm --check-once    # 命令行跑一次检测
.build/debug/NetConfirm --test-sites    # 测试所有查询站点
swift scripts/make-icon.swift . && iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns   # 重新生成图标
```

### 发布新版本

修改 `VERSION`，然后推送标签。GitHub Actions 会构建通用版（Apple 芯片 + Intel）并把 zip 发布到 Releases：

```bash
git tag v1.0.0 && git push origin v1.0.0
```

## 隐私

NetConfirm 只会向你选择的 IP 查询站点发送普通 HTTPS 请求（开启自动改用其他站点、或点击测试全部站点时，才会访问其他站点）。设置和检测记录保存在本机 `~/Library/Preferences/io.github.tianqild.netconfirm.plist`，没有任何统计上报。

## 许可证

[MIT](LICENSE)
