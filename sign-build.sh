#!/bin/bash
# Do not silently switch the identity that macOS associates with Luma.
set -euo pipefail
if [[ $# != 0 ]]; then echo "Usage: ./sign-build.sh (signs dist/Luma.app)" >&2; exit 2; fi
cd "$(dirname "$0")"
app=dist/Luma.app
id=cn.misayaklay.Luma
config="$HOME/Library/Application Support/Luma/Signing/identity"
[[ $(/usr/bin/plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist") == "$id" ]]
if [[ ! -s "$config" ]]; then
    echo "未找到 Luma 的固定签名配置。请核对钥匙串。仅首次配置时使用 ./setup-local-signing.sh。" >&2
    exit 1
fi
fingerprint=$(cat "$config")
[[ "$fingerprint" =~ ^[A-Fa-f0-9]{40}$ ]] || { echo "签名指纹无效，已停止。" >&2; exit 1; }
check="identifier \"$id\" and certificate leaf = H\"$fingerprint\""
/usr/bin/codesign --force --timestamp=none --sign "$fingerprint" "$app"
/usr/bin/codesign --verify --deep --strict --all-architectures -R="$check" "$app"
installed=/Applications/Luma.app
if [[ -e "$installed" ]]; then
    prior=$(/usr/bin/codesign -d -r- "$installed" 2>&1 | sed -n 's/^designated => //p')
    if [[ -n "$prior" ]]; then
        /usr/bin/codesign --verify --strict --all-architectures -R="$prior" "$app" || {
            echo "更新包与已安装版的签名身份不一致，停止打包。" >&2
            exit 1
        }
    fi
fi
