<p align="center"><img src="docs/icon.png" width="128" alt="Bolt icon"></p>

<h1 align="center">Bolt</h1>

<p align="center">A macOS menu bar app that keeps your Mac awake and can hold the battery at 80%.<br>
<a href="README.ru.md">Русский</a></p>

<p align="center"><a href="https://github.com/igorkuznecov/boltbar/raw/main/Bolt.zip"><img src="docs/download-en.svg" width="236" height="48" alt="Download Bolt for macOS"></a></p>

<p align="center">
  <img src="docs/menu-on-en.png" width="286" alt="Menu with Bolt on">
  <img src="docs/menu-off-en.png" width="286" alt="Menu with Bolt off">
</p>

## What it does

- **Enabled** keeps the Mac awake: display, idle and system sleep (`caffeinate -dimsu`). Bolt reopens in the state it was in when it quit.
- **Limit Charge to 80%** sets the system Charge Limit (System Settings → Battery) to 80% while Bolt is enabled and removes it when Bolt is off. The checkmark stays; the item is gray while the limit is not in effect.
- **Open at Login** starts Bolt when you log in.

## Install

Unzip `Bolt.zip` and move `Bolt.app` to `/Applications`. Bolt is not notarized, so macOS blocks the first launch: open System Settings → Privacy & Security and click **Open Anyway**.

## Requirements

- macOS 13 or later, Apple silicon or Intel.
- The charge limit needs a Mac whose Battery settings offer Charge Limit (tested on macOS 27, Apple silicon). Otherwise the item is hidden.

## Build

```sh
cd "Source Code"
./build.sh
```

Needs the Xcode Command Line Tools. The script builds a universal, ad-hoc signed `Bolt.app` and packs it into `Bolt.zip` in the repository root.

## Note

macOS has no public API for the charge limit. Bolt uses `PowerUISmartChargeClient` from the private PowerUI framework, the same client System Settings uses, so a macOS update may break it.

## License

[MIT](LICENSE)
