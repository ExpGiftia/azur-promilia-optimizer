# Azur Promilia JP · Mac v1.1.0

**Local release candidate for review · Apple silicon · Japanese client only**

## Changes

- Launch introduction, JP deployment, independent test results and legacy tools are separate tabs. The Windows-only Bilibili tutorial is in the Windows optimizer.
- DXMT is the initial D3D11 choice for a new profile. Existing preferences are retained. Choose D3DMetal when the app needs D3D12. Select the super resolution route separately.
- The app prepares an isolated APFS copy with MSync and 192 DPI on by default. It reuses the copy for the four graphics choices. Changing MSync or DPI creates a different profile. Launching the managed copy supplies the chosen graphics settings to CrossOver.
- The paired launch opens Yostar and the portable XXMI manager separately. XXMI has its own bottle and a font initialization workaround. Select Start in Yostar yourself.
- The optional 1.5× window preview has separate capture, processing and presentation counts. It requires macOS 15.2 or later. The preview includes UI and adds GPU work.

## Install

Verify the SHA-256 of `Azur-Promilia-JP-v1.1.0-mac-arm64.zip` before extracting it. The app was built with Apple Swift 6.4.2, signed ad hoc and checked after extraction. It has no Developer ID signature or Apple notarization. It contains no client, CrossOver, XXMI, NGX runtime, mods or account data.

Use macOS 13 or later on Apple silicon with Rosetta and CrossOver 26.3. Supply an existing JP bottle with the official launcher and game. Put a trusted [XXMI 2.5.0 portable package](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) outside the game bottle and select Resources/Bin/XXMI Launcher.exe. Close the game and launcher normally before first deployment or switching graphics. Keep a backup and sufficient space for independent updates. Follow [the English guide](../tools/mac-test-kit/README.en.md) or [中文说明](../tools/mac-test-kit/使用说明.md).

## Test record

The target was an Apple M4 Mac16,10 running macOS 27.2.1 (26B131) and CrossOver 26.3. All four independent D3D11 tests verified 192 DPI, WINEMSYNC=1, route flags and the expected RGBA pixel. The two in-game API tests used synthetic NGX requests. The external tests ran the MetalFX spatial self-test outside the game.

| Backend | Route | Independent result |
| --- | --- | --- |
| DXMT | In-game DLSS SR API | 1280 × 720 to 1920 × 1080, red and green readback passed |
| DXMT | External MetalFX | NGX bridge off, synthetic spatial pass |
| D3DMetal | In-game DLSS SR API | 1280 × 720 to 1920 × 1080, red and green readback passed |
| D3DMetal | External MetalFX | NGX bridge off, synthetic spatial pass |

**DLSS 5 neural rendering remains unavailable in these tests.** The [community implementation](https://github.com/williamstosh/DLSS5-NR-Nexus/blob/925680725c5af163d69b0f82ac7c0178d8e3df25/dlssnr.hpp) uses feature 18. The public NGX SDK header reserves this ID. The first DXMT diagnostic was `NVSDK_NGX_D3D11_GetFeatureRequirements: unsupported feature 18`. A separate dispatch returned `NVSDK_NGX_D3D11_CreateFeature: feature 18 not handled`, code `0bad0000`, handle 0. This DXMT build did not expose a D3D12 device. D3DMetal reported `bad00000` for feature 18 on both APIs. The [DXMT source](https://github.com/3Shain/dxmt/blob/f9bff574266e135291e00099de2268738b1f72ce/src/nvngx/nvngx.cpp#L312-L327) and [CrossOver documentation](https://support.codeweavers.com/advanced-settings-in-crossover-mac-26?kb_language=en_US) describe the ordinary super resolution route. A game must expose and enable it. There is no DLSS 5 toggle, frame generation, injection or anti-cheat modification in this release.

Tested DXMT x64 nvngx.dll SHA-256 · `706d046c71bfac7e400f95be3fd1742203f28031108e9567a3ed5f1f19837f05`. See [reproduction instructions](../tools/mac-test-kit/PROBES.md). The JP path checks, stubbed paired-launch arguments, legacy deployment guards and cache tests passed. The last live process check detected the Yostar launcher and XXMI. No game scene, sign-in, playable world, in-game DLSS menu, frame rate, live preview or shader cache reuse was verified in this run.

## 中文审阅摘要

日服专用。先选 DXMT 和游戏内超分，在游戏画质设置中确认是否有 DLSS。若需 Direct3D 12 请改用 D3DMetal。外部路线仅放大用户选中的日服窗口。四组通过的是独立图形测试。DXMT 未实现社区 DLSS 5 神经渲染请求，本版本不提供该开关。原始容器保留，联动副本与原容器的更新互不自动同步。移除应用会保留容器。清理副本前请先确认登录资料可以找回。
