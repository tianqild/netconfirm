NetConfirm 安装说明 / Installation
==================================

1. 把 NetConfirm 拖到右边的 Applications（应用程序）文件夹。
   Drag NetConfirm onto the Applications folder.

2. 首次打开会提示“无法验证开发者”（本应用未经苹果公证）。任选其一：
   On first launch macOS says it can't verify the developer
   (the app isn't notarized). Either:

   a) 打开 系统设置 → 隐私与安全性，在下方点“仍要打开”。
      Open System Settings → Privacy & Security and click "Open Anyway".

   b) 在“终端”里执行 / Run in Terminal:
      xattr -dr com.apple.quarantine /Applications/NetConfirm.app

3. 打开后在设置里填写预期 IP，菜单栏圆点变绿即正常。
   Enter your expected IP in Settings; the menu bar dot turns green.

需要 macOS 13 或更高版本，支持 Apple 芯片和 Intel。
Requires macOS 13 or later. Apple silicon and Intel.
