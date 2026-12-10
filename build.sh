#!/bin/zsh
# Собирает Bolt.app в папке проекта
set -e
cd "$(dirname "$0")"

APP=Bolt.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"

swiftc -O Sources/*.swift -o "$APP/Contents/MacOS/Bolt"
cp Info.plist "$APP/Contents/Info.plist"
mkdir -p "$APP/Contents/Resources"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp -R Resources/ru.lproj "$APP/Contents/Resources/"
codesign --force --sign - "$APP"

echo "Готово: $(pwd)/$APP"
