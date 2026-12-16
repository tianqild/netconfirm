#!/bin/bash
# 构建 NetConfirm.app
#   ./build.sh           构建到 build/NetConfirm.app
#   ./build.sh install   构建并安装到 /Applications 后启动
#   ./build.sh release   构建通用版并打包 build/NetConfirm-<版本>.dmg 和 .zip（用于分发）
#
# 签名与公证（可选）：
#   钥匙串里有 "Developer ID Application" 证书时自动使用，否则退回 ad-hoc 签名。
#   release 时若存在 notarytool 凭据（默认名 netconfirm-notary），会自动提交苹果公证并装订票据。
#   创建凭据：xcrun notarytool store-credentials netconfirm-notary --apple-id <Apple ID> --team-id <Team ID>
#
# 可选环境变量：
#   VERSION="1.2.0"                覆盖 VERSION 文件里的版本号
#   ARCHS="arm64 x86_64"           指定架构（默认当前机器架构；release 默认通用版）
#   SIGN_IDENTITY="Developer ID Application: …"   指定签名证书；设为 "-" 强制 ad-hoc
#   NOTARY_PROFILE="netconfirm-notary"            notarytool 凭据名
set -euo pipefail
cd "$(dirname "$0")"

# 在不受 iCloud 同步影响的临时目录里组装和签名：项目若位于 iCloud 同步的“文稿”中，
# 同步服务会给文件加扩展属性，导致签名校验失败（"detritus not allowed"）
WORK="$(mktemp -d -t netconfirm)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/NetConfirm.app"
mkdir -p build
BUNDLE_ID="io.github.tianqild.netconfirm"
VERSION="${VERSION:-$(tr -d '[:space:]' < VERSION)}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
NOTARY_PROFILE="${NOTARY_PROFILE:-netconfirm-notary}"
SIGN_IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning 2>/dev/null \
    | awk -F'"' '/Developer ID Application/ {print $2; exit}')}"
SIGN_IDENTITY="${SIGN_IDENTITY:--}"

# 发布包默认同时支持 Apple 芯片和 Intel
if [[ "${1:-}" == "release" ]]; then ARCHS="${ARCHS:-arm64 x86_64}"; fi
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
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>CFBundleAllowMixedLocalizations</key><true/>
    <key>CFBundleLocalizations</key>
    <array><string>en</string><string>zh-Hans</string><string>zh-Hant</string><string>ja</string><string>ko</string><string>fr</string><string>de</string><string>pt-BR</string><string>es</string></array>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSHumanReadableCopyright</key><string>MIT License</string>
    <!-- 允许连接本机开发服务器（http://127.0.0.1），只影响本地地址 -->
    <key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>
</dict>
</plist>
PLIST

xattr -cr "$APP"
if [[ "$SIGN_IDENTITY" == "-" ]]; then
    codesign --force --sign - "$APP"
    echo "⚠️  未找到 Developer ID Application 证书，使用 ad-hoc 签名（其他 Mac 打开会被拦截）"
else
    # 公证要求：Hardened Runtime + 安全时间戳
    codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
    echo "🔏 已签名：$SIGN_IDENTITY"
fi
codesign --verify --strict "$APP"

# 复制一份到 build/ 方便查看（不带扩展属性）
copy_app() { rm -rf "$2"; ditto --noextattr --norsrc "$1" "$2"; }
copy_app "$APP" build/NetConfirm.app
echo "✅ 已生成 build/NetConfirm.app（版本 ${VERSION}）"

can_notarize() {
    [[ "$SIGN_IDENTITY" != "-" ]] &&
        xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1
}

# 提交公证并等待结果；失败时打印日志
notarize() {
    local file="$1" out id
    echo "⏳ 提交苹果公证：${file}（通常 1–5 分钟）"
    out="$(xcrun notarytool submit "$file" --keychain-profile "$NOTARY_PROFILE" --wait 2>&1)" || true
    echo "$out" | grep -E "id:|status:" | tail -2
    if ! echo "$out" | grep -q "status: Accepted"; then
        id="$(echo "$out" | awk '/ id: / {print $2; exit}')"
        echo "❌ 公证未通过"
        [[ -n "$id" ]] && xcrun notarytool log "$id" --keychain-profile "$NOTARY_PROFILE"
        exit 1
    fi
}

case "${1:-}" in
install)
    pkill -x NetConfirm 2>/dev/null || true
    # 等旧进程完全退出，否则 open 可能报 -600
    for _ in {1..20}; do pgrep -x NetConfirm >/dev/null || break; sleep 0.25; done
    sleep 0.5
    copy_app "$APP" /Applications/NetConfirm.app
    open /Applications/NetConfirm.app
    echo "✅ 已安装到 /Applications 并启动"
    ;;
release)
    NOTARIZE=false
    if can_notarize; then
        NOTARIZE=true
    elif [[ "$SIGN_IDENTITY" != "-" ]]; then
        echo "⚠️  未找到公证凭据 ${NOTARY_PROFILE}，跳过公证（其他 Mac 打开仍会被拦截）"
    fi

    ZIP="$WORK/NetConfirm-${VERSION}.zip"
    if $NOTARIZE; then
        # 先公证 App 本体并装订票据，这样 zip 和 dmg 里的 App 离线也能通过检查
        ditto -c -k --keepParent "$APP" "$ZIP"
        notarize "$ZIP"
        xcrun stapler staple -q "$APP"
        rm -f "$ZIP"
        copy_app "$APP" build/NetConfirm.app
    fi
    ditto -c -k --keepParent --noextattr "$APP" "$ZIP"

    # DMG 安装包：App + 指向“应用程序”的快捷方式 + 安装说明，打开后拖进去即可
    DMG="$WORK/NetConfirm-${VERSION}.dmg"
    STAGE="$WORK/dmg"
    rm -rf "$STAGE" "$DMG"
    mkdir -p "$STAGE"
    ditto --noextattr --norsrc "$APP" "$STAGE/NetConfirm.app"
    ln -s /Applications "$STAGE/Applications"
    cp "Resources/dmg/README.txt" "$STAGE/安装说明 README.txt"
    hdiutil create -volname "NetConfirm ${VERSION}" -srcfolder "$STAGE" \
        -fs HFS+ -format UDZO -imagekey zlib-level=9 -ov "$DMG" >/dev/null
    rm -rf "$STAGE"
    if [[ "$SIGN_IDENTITY" != "-" ]]; then
        codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"
    fi
    if $NOTARIZE; then
        notarize "$DMG"
        xcrun stapler staple -q "$DMG"
        spctl -a -t open --context context:primary-signature "$DMG" && echo "🛡️  Gatekeeper 检查通过"
    fi
    cp "$ZIP" "$DMG" build/
    echo "✅ 已打包 build/$(basename "$ZIP")"
    echo "✅ 已打包 build/$(basename "$DMG")"
    ;;
esac
