#!/bin/zsh
# Собирает универсальный Bolt.app (Apple silicon и Intel, macOS 13+) и кладёт его в ../Bolt.zip
set -e
cd "$(dirname "$0")"

APP=Bolt.app
TMP=$(mktemp -d)
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

for arch in arm64 x86_64; do
    swiftc -O -target $arch-apple-macos13 Sources/*.swift -o "$TMP/Bolt-$arch"
done
lipo -create "$TMP/Bolt-arm64" "$TMP/Bolt-x86_64" -output "$APP/Contents/MacOS/Bolt"
rm -rf "$TMP"

cp Info.plist "$APP/Contents/Info.plist"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp -R Resources/ru.lproj "$APP/Contents/Resources/"
codesign --force --sign - "$APP"

# Готовое приложение для скачивания из корня репозитория
rm -f ../Bolt.zip
ditto -c -k --norsrc --noextattr --noacl --keepParent "$APP" ../Bolt.zip
echo "Готово: $(pwd)/$APP и $(cd .. && pwd)/Bolt.zip"
