#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
mkdir -p .tmp
export TMPDIR="$PWD/.tmp/" CLANG_MODULE_CACHE_PATH="$PWD/.tmp/clang" SWIFTPM_MODULECACHE_OVERRIDE="$PWD/.tmp/modules"
swift build --cache-path "$PWD/.tmp/cache" -c release --product CodexAccountSwitcher -Xswiftc -file-prefix-map -Xswiftc "$PWD=."
cat Sources/CodexAccountSwitcher/DoubleRing.swift scripts/vista-icon.swift > .tmp/render-icon.swift
swift .tmp/render-icon.swift
app="$PWD/dist/Codex Vista.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp .build/release/CodexAccountSwitcher "$app/Contents/MacOS/CodexVista"
cp .tmp/AppIcon.icns LICENSE ACKNOWLEDGEMENTS.md "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Codex Vista</string>
<key>CFBundleDisplayName</key><string>Codex Vista</string>
<key>CFBundleIdentifier</key><string>io.github.xl-s224.codex-vista</string>
<key>CFBundleVersion</key><string>3</string>
<key>CFBundleShortVersionString</key><string>1.1.1</string>
<key>CFBundleIconFile</key><string>AppIcon.icns</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleExecutable</key><string>CodexVista</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
<key>CFBundleDevelopmentRegion</key><string>zh-Hans</string>
<key>CFBundleLocalizations</key><array><string>zh-Hans</string><string>en</string><string>it</string></array>
<key>NSHumanReadableCopyright</key><string>Based on Codex Account Switcher v0.2.7 · MIT · Zhao Liu</string>
</dict></plist>
PLIST
plutil -lint "$app/Contents/Info.plist"
strip -S "$app/Contents/MacOS/CodexVista"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
