#!/bin/bash
set -euo pipefail
umask 022
mkdir -p "${1:-build}"
out=$(cd "${1:-build}" && pwd)
cd "$(dirname "$0")"
app="$out/Azur Promilia JP.app"
if [[ -e "$app" || -L "$app" ]]; then
  echo "Use a fresh output directory." >&2
  exit 1
fi
stage=$(mktemp -d "$out/.build.XXXXXX")
trap 'rm -rf "$stage"' EXIT
bundle="$stage/Azur Promilia JP.app"
contents="$bundle/Contents"
res="$contents/Resources"
mkdir -p "$res" "$contents/MacOS" "$stage/AppIcon.iconset"
plutil -lint Info.plist
/usr/bin/perl -c mac-deploy.command
install -m 644 Info.plist "$contents/"
install -m 644 mac-deploy.command dxmt_cache.py README.en.md README.ja.md README.zh-TW.md "$res/"
install -m 644 使用说明.md "$res/README.zh-CN.md"
export SWIFT_MODULE_CACHE_PATH="${SWIFT_MODULE_CACHE_PATH:-$stage/modules}"
xcrun swift -module-cache-path "$SWIFT_MODULE_CACHE_PATH" Icon.swift "$stage/AppIcon.iconset"
iconutil -c icns "$stage/AppIcon.iconset" -o "$res/AppIcon.icns"
xcrun swiftc -parse-as-library -swift-version 5 -target arm64-apple-macosx13.0 -module-cache-path "$SWIFT_MODULE_CACHE_PATH" Localization.swift Deploy.swift JPLaunch.swift JPProfile.swift ExternalFX.swift -o "$contents/MacOS/JPDeployment"
codesign --force --sign - --timestamp=none "$bundle"
codesign --verify --strict --deep "$bundle"
mv "$bundle" "$app"
ditto -c -k --keepParent --norsrc --noextattr "$app" "$out/Azur-Promilia-JP-v1.1.0-mac-arm64.zip"
shasum -a 256 "$out/Azur-Promilia-JP-v1.1.0-mac-arm64.zip"
