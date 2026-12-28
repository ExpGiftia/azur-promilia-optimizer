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
install -m 644 mac-deploy.command dxmt_cache.py jp_session.py jp_wine.py jp_metrics.py README.en.md README.ja.md README.zh-TW.md "$res/"
install -m 644 使用说明.md "$res/README.zh-CN.md"
if [[ -n "${JP_WINE_PAYLOAD:-}" ]]; then
    mkdir "$res/WineFix"
    for f in LICENSE COPYING.LIB AUTHORS build-cx.sh wine-icon.patch wine-nop.patch wine-11-source.tar.gz wine ntdll.so i386.drv x86_64.drv; do
        install -m644 "$JP_WINE_PAYLOAD/$f" "$res/WineFix/$f"
    done
    install -m644 WINE-NOTICE.md "$res/WineFix/"
    tar -tzf "$res/WineFix/wine-11-source.tar.gz" >/dev/null
fi
export SWIFT_MODULE_CACHE_PATH="${SWIFT_MODULE_CACHE_PATH:-$stage/modules}"
xcrun swift -module-cache-path "$SWIFT_MODULE_CACHE_PATH" Icon.swift "$stage/AppIcon.iconset"
iconutil -c icns "$stage/AppIcon.iconset" -o "$res/AppIcon.icns"
release=(-D AP_DEVELOPMENT_BUILD)
archive=Azur-Promilia-JP-v2.3.2-development-mac-arm64.zip
if [[ -n "${JP_RELEASE_INPUT:-}" ]]; then
    test -n "${JP_WINE_PAYLOAD:-}"
    install -m644 "$JP_RELEASE_INPUT/Release.manifest" "$JP_RELEASE_INPUT/Release.manifest.sig" "$res/"
    awk 'BEGIN {print "enum ReleasePaths { static let files = ["}
         !/^[a-zA-Z0-9_.\/-]+$/ || /\.\./ || /^\// || seen[$0]++ {exit 1}
         { print "\"" $0 "\"," }
         END {print "] }"}' ReleaseFiles.txt > "$stage/ReleasePaths.swift"
    release=(-D AP_SIGNED_RELEASE "$stage/ReleasePaths.swift")
    archive=Azur-Promilia-JP-v2.3.2-mac-arm64.zip
fi
xcrun swiftc -parse-as-library -swift-version 5 -target arm64-apple-macosx13.0 -module-cache-path "$SWIFT_MODULE_CACHE_PATH" Localization.swift Deploy.swift JPLaunch.swift JPProfile.swift ExternalFX.swift ReleaseCheck.swift "${release[@]}" -o "$contents/MacOS/JPDeployment"
codesign --force --sign - --timestamp=none "$bundle"
codesign --verify --strict --deep "$bundle"
if [[ -n "${JP_RELEASE_INPUT:-}" ]]; then
    "$contents/MacOS/JPDeployment" --self-check
fi
mv "$bundle" "$app"
zip="$out/$archive"
test ! -e "$zip"
ditto -c -k --keepParent --norsrc --noextattr "$app" "$zip"
shasum -a 256 "$zip"
