# Azur Promilia PC Optimizer

> **Windows may still report an untrusted publisher by default.** This is a trust limitation of self-signed certificates. The tool does not change Windows certificate trust settings.
>
> To trust the signature for your Windows user account, verify the certificate’s SHA-256 hash before importing it manually. [Verify and trust the self-signed certificate](docs/SIGNING.en.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

A Windows PC toolkit for shader cache cleanup, cache relocation, and performance tuning on the **JP, KR, and TW** servers.

The JP launcher stays open during startup and standalone optimization. Closing it caused the game to exit during testing.

## What's new

- **Start-Optimized.bat** opens the tools menu. Choose **1** to open the mode menu.
- When an interactive cleanup or optimization finishes, the mode menu opens again. Enter **0** to leave the current menu.
- **Restore-Performance.bat** can restore the saved power plan, reset game process priority, and restore the cache location.

## Quick start

Extract the entire ZIP and double-click **Start-Optimized.bat**. In the mode menu, choose **1** for cache cleanup or **2** to clean, optimize, and launch. After playing, double-click **Restore-Performance.bat** to restore the performance settings.

## Server support

- **JP (Yostar)** — previously tested on a live installation.
- **TW (JIMI)** — supports both cache paths reported by the community.
- **KR (Nexon)** — supports automatic cache detection. A live installation has yet to be tested.

## Notes

- Requires Windows 10 or 11 and Windows PowerShell 5.1.
- Scheduled tasks, cache junctions, and Defender exclusions are managed separately. See the [English README](README.md), [日本語](README.ja.md), [繁體中文](README.zh-TW.md), or [简体中文](README.zh-CN.md).
- [Code: PolyForm Noncommercial 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md) · [Docs: CC BY-SA 4.0](LICENSE)

The v1.0.1 release has separate English, Japanese, and Traditional Chinese packages. Each language is available as ZIP or 7z. [v1.0.1 Release](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1)
