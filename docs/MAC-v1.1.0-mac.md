# Azur Promilia JP · Mac v1.1.0

[日本語](MAC-v1.1.0-mac.ja.md) · [简体中文](MAC-v1.1.0-mac.zh-CN.md) · [繁體中文](MAC-v1.1.0-mac.zh-TW.md) · [English](MAC-v1.1.0-mac.md)

**Mac · Build 12 · Japanese client only**

This tool supports Apple M-series Macs (ARM64). We recommend M4 or newer. Standalone tests used an M4. Gameplay remains unverified.

## Changes

- Use the Language menu at the top right to choose English, Japanese, Simplified Chinese or Traditional Chinese. The User guide in that menu follows your selection.
- The opening guide walks through in-game DLSS super resolution on DXMT. Choose DXMT and In-game DLSS SR, launch through Yostar and enable DLSS in Graphics if offered. DXMT forwards supported requests to MetalFX. For the DLSS 5 tutorial, select XXMI in the Windows optimizer toolbar.
- DXMT is the initial D3D11 choice for a new profile. Existing preferences are retained. Choose D3DMetal when the app needs D3D12. Select the super resolution route separately.
- The app prepares an isolated APFS copy with MSync and 192 DPI on by default. It reuses the copy for the four graphics choices. Changing MSync or DPI creates a different profile. Launching the managed copy supplies the chosen graphics settings to CrossOver.
- Select **Open JP and XXMI** to open Yostar and the portable XXMI manager separately. XXMI has its own bottle and a font initialization workaround. Select Start in Yostar yourself.
- The optional 1.5× window preview has separate capture, processing and presentation counts. It requires macOS 15.2 or later. The preview includes UI and adds GPU work.

## Install

Verify the SHA-256 of `Azur-Promilia-JP-v1.1.0-mac-arm64.zip` before extracting it. The app was built with Apple Swift 6.4.2, signed ad hoc and checked after extraction. It has no Developer ID signature or Apple notarization. It contains no client, CrossOver, XXMI, NGX runtime, mods or account data.

Use macOS 13 or later on Apple silicon with Rosetta and CrossOver 26.3. Supply an existing JP bottle with the official launcher and game. Put a trusted [XXMI 2.5.0 portable package](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) outside the game bottle and select Resources/Bin/XXMI Launcher.exe. Close the game and launcher normally before first deployment or switching graphics. Keep a backup and sufficient space for independent updates. Removing the app leaves the bottles intact. Use Show copy to identify the managed folder and secure your account before removing it. See the [English guide](../tools/mac-test-kit/README.en.md).

## Test record

The target was an Apple M4 Mac16,10 running macOS 27.2.1 (26B131) and CrossOver 26.3. All four independent D3D11 tests verified 192 DPI, WINEMSYNC=1, route flags and the expected RGBA pixel. The two in-game API tests used synthetic NGX requests. The external tests ran the MetalFX spatial self-test outside the game.

| Backend | Route | Independent result |
| --- | --- | --- |
| DXMT | In-game DLSS SR API | 1280 × 720 to 1920 × 1080, red and green readback passed |
| DXMT | External MetalFX | NGX bridge off, synthetic spatial pass |
| D3DMetal | In-game DLSS SR API | 1280 × 720 to 1920 × 1080, red and green readback passed |
| D3DMetal | External MetalFX | NGX bridge off, synthetic spatial pass |

The [DXMT source](https://github.com/3Shain/dxmt/blob/f9bff574266e135291e00099de2268738b1f72ce/src/nvngx/nvngx.cpp#L312-L327) and [CrossOver documentation](https://support.codeweavers.com/advanced-settings-in-crossover-mac-26?kb_language=en_US) describe the ordinary super resolution route. A game must expose and enable it. Technical probe details remain in PROBES.md.

Tested DXMT x64 nvngx.dll SHA-256 · `706d046c71bfac7e400f95be3fd1742203f28031108e9567a3ed5f1f19837f05`. See [reproduction instructions](../tools/mac-test-kit/PROBES.md). The JP path checks, stubbed paired-launch arguments, legacy deployment guards and cache tests passed. The last live process check detected the Yostar launcher and XXMI. No game scene, sign-in, playable world, in-game DLSS menu, frame rate, live preview or shader cache reuse was verified in this run.
