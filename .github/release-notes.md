## Install / 安装

1. Download `NetConfirm-*.zip`, unzip, and move `NetConfirm.app` to `/Applications`.
2. The app is not notarized by Apple, so macOS blocks the first launch. Either:
   - open **System Settings → Privacy & Security** and click **Open Anyway**, or
   - run `xattr -dr com.apple.quarantine /Applications/NetConfirm.app` in Terminal.

---

1. 下载 `NetConfirm-*.zip`，解压后把 `NetConfirm.app` 拖到“应用程序”。
2. 本应用未经苹果公证，首次打开会被拦截。任选其一：
   - 打开 **系统设置 → 隐私与安全性**，点击 **仍要打开**；
   - 或在终端执行 `xattr -dr com.apple.quarantine /Applications/NetConfirm.app`。

Requires macOS 13 or later. Universal binary (Apple silicon + Intel).
