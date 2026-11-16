#!/bin/bash
# 构建 NetConfirm.app
#   ./build.sh           构建到 build/NetConfirm.app
#   ./build.sh install   构建并安装到 /Applications 后启动
#   ./build.sh release   构建并打包 build/NetConfirm-<版本>.zip（用于 GitHub Releases）
#
# 可选环境变量：
#   VERSION="1.2.0"            覆盖 VERSION 文件里的版本号
#   ARCHS="arm64 x86_64"       指定架构（默认当前机器架构）
set -euo pipefail
cd "$(dirname "$0")"

APP="build/NetConfirm.app"
BUNDLE_ID="io.github.tianqild.netconfirm"
VERSION="${VERSION:-$(tr -d '[:space:]' < VERSION)}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"

ARCH_FLAGS=()
for a in ${ARCHS:-}; do ARCH_FLAGS+=(--arch "$a"); done
swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"}
BIN="$(swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --show-bin-path)/NetConfirm"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/NetConfirm"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"   # 由 scripts/make-icon.swift 生成

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>${BUNDLE_ID}</string>
    <key>CFBundleName</key><string>NetConfirm</string>
    <key>CFBundleDisplayName</key><string>NetConfirm</string>
    <key>CFBundleExecutable</key><string>NetConfirm</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleShortVersionString</key><string>${VERSION}</string>
    <key>CFBundleVersion</key><string>${BUILD_NUMBER}</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSHumanReadableCopyright</key><string>MIT License</string>
</dict>
</plist>
PLIST

# 未加入 Apple Developer Program：使用 ad-hoc 签名
xattr -cr "$APP"   # 去掉扩展属性，否则 codesign 会报 "detritus not allowed"
codesign --force --deep --sign - "$APP"
echo "✅ 已生成 $APP（版本 $VERSION）"

case "${1:-}" in
install)
    pkill -x NetConfirm 2>/dev/null || true
    # 等旧进程完全退出，否则 open 可能报 -600
    for _ in {1..20}; do pgrep -x NetConfirm >/dev/null || break; sleep 0.25; done
    sleep 0.5
    rm -rf /Applications/NetConfirm.app
    cp -R "$APP" /Applications/
    open /Applications/NetConfirm.app
    echo "✅ 已安装到 /Applications 并启动"
    ;;
release)
    ZIP="build/NetConfirm-${VERSION}.zip"
    rm -f "$ZIP"
    ditto -c -k --keepParent "$APP" "$ZIP"
    echo "✅ 已打包 $ZIP"
    ;;
esac
