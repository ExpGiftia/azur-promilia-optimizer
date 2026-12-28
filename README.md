<div align="center">

<img src="docs/assets/project-logo.png" width="144" height="144" alt="Azur Promilia Optimizer" />

<a href="https://discord.gg/vSjsTCJsfH"><img src="https://img.shields.io/badge/Join%20Discord-5865F2?style=for-the-badge&amp;logo=discord&amp;logoColor=white" alt="Join Discord" /></a>

# Azur Promilia PC Optimizer (International servers: JP / KR / TW)

Adjust launch settings, manage the shader cache, and record CPU, memory, and GPU usage to investigate stuttering on Windows.

<a href="https://github.com/ExpGiftia/azur-promilia-optimizer/releases/latest">Download Windows v2.3.2</a> · <a href="docs/MAC-v2.3.2.md">Mac v2.3.2 guide</a> · <a href="#quick-start">Quick start</a> · <a href="#version-history">Version history</a>

<a href="./README.zh-CN.md" lang="zh-CN">简体中文</a> · <a href="./README.zh-TW.md" lang="zh-TW">繁體中文</a> · <strong>English</strong> · <a href="./README.ja.md" lang="ja">日本語</a>

<a href="./LICENSE-PolyForm-Noncommercial-1.0.0.md">Code · PolyForm Noncommercial 1.0.0</a> &nbsp;|&nbsp; <a href="./LICENSE">Documentation · CC BY-SA 4.0</a>

</div>

## [Windows x64 v2.3.2 · Stable release](./RELEASE-NOTES.md) · [GitHub](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt)

[English ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) · [日本語 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) · [繁體中文 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip)

Foxo only v0.7.2 · [Portable ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [Update EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

Extract the entire ZIP to a writable folder and run `Optimizer.exe`. The Windows archive contains the Windows GUI only. Foxo and the BAT tools are separate downloads.

### NVIDIA App settings for GeForce RTX

For smoother gameplay and finer control over image quality, we recommend **NVIDIA App**. Go to **Graphics → Program Settings**, select the game and scroll to **Driver Settings**.

- For smoother motion, turn on **NVIDIA Smooth Motion** (AI frame interpolation) if available.
- To fine-tune upscaling, use **DLSS Override** to adjust **DLSS Super Resolution** where supported.

Available options depend on your GPU, driver and game support. You don’t need XXMI for these settings.

## Quick start

1. On first launch, select **Quick start**. Click **Next** twice, then **Finish**. The guide explains the settings without changing them.
2. Select your client and click **Optimize & launch game**. For the Japanese version, start the game from the Yostar launcher and leave it open while you play.
3. In the game, try **Very High** graphics, a **120 FPS** cap and **VSync off**. If the frame rate fluctuates, try **60 FPS**.

If you exit before finishing the first-run guide, it reappears on the next launch. To replay it later, choose **Options → Getting started**.

**Optional advanced guide** — Choose **Advanced** instead of **Quick start** to review graphics, cache migration, RAM disk setup, performance recording and recovery. **Go back** is selected by default. Click **Continue**, wait three seconds and select **Are you sure?** when the button becomes available. After another three seconds, select **Really sure?** to begin.

### XXMI Portable

After you finish the guide, select **XXMI** between **Rescan** and **Options**. Click **Watch tutorial** to open the [DLSS 5 video on Bilibili](https://www.bilibili.com/video/BV1831JziE5U/).

Run `Optimizer.exe` without administrator privileges and click **Install / open XXMI**. On first use, the optimizer downloads [XXMI Launcher 2.5.0 Portable](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0), verifies the ZIP and extracts it. Windows may ask for administrator approval when XXMI starts. Use the same button to reopen the manager. If it’s already running, switch to its window.

For offline setup, use **Release page** to download `XXMI-Launcher-Portable-v2.5.0.zip` in advance. Put the original ZIP next to `Optimizer.exe` without renaming it. The optimizer checks for this file before downloading.

Nexus and ReShade are separate downloads. Opening the manager alone does not enable DLSS 5.

### In-game settings

Try **Very High** textures, **High** or better models and volumetric fog off. If you leave the in-game frame rate uncapped, you can use the graphics driver to match the cap to your display’s refresh rate. For example, try 144 FPS on a 144 Hz display. FSR can upscale a 1280 × 720 image to 1920 × 1080. The rendering resolution depends on the preset.

### RAM disk

Close the game and launcher first. Setup, manual start and logon rebuild check for migrated cache links before mounting the RAM disk. Recognized paths return to normal directories under the current user’s %TEMP%. The old migration repair task is disabled and files on the original drive stay intact. Conflicting backups or unknown links stop the operation.

If you installed a RAM disk with an earlier version, restore it with that version and set it up again to update the logon worker.

## [Mac v2.3.2 · Japanese client](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2)

Mac JP can create a new Wine repair profile or use an existing repaired bottle. Frame timing and cache comparisons are optional. Standard CrossOver passed four standalone graphics tests. Wine repair offers external MetalFX preview only. Sign-in, gameplay and frame rate still need testing.


[ARM64 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt) · [Setup and test results](docs/MAC-v2.3.2.md) · [User guide](tools/mac-test-kit/README.en.md) · [Source and tests](tools/mac-test-kit/) · [Earlier Mac tests](docs/MAC-SUPPORT.md)

On Apple M-series Macs, this separate utility sets up a copy of the Japanese Windows client in CrossOver. It supports DXMT and D3DMetal, with an optional external MetalFX preview. You’ll need macOS 13 or later, Rosetta 2, CrossOver and your own JP client. The preview requires macOS 15.2 or later.

All four standalone graphics tests passed on M4. Sign-in, gameplay and in-game frame rates remain unverified.

<details>
<summary>Previous release · Windows x64 v2.2.7 · Optimizer and Foxo bundles</summary>

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| GUI language | Optimizer only | Full ZIP · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

Extract one ZIP to a new folder and run `Optimizer.exe`. The full ZIP includes Foxo v0.6.2 for Japanese to Simplified Chinese translation. Choose **Translate screen** or run `Foxo/Foxo.exe`. Neither ZIP includes BAT scripts.

Foxo only v0.6.2 · [Portable ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [Update EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)

</details>

## Using the Windows GUI

Choose the **en**, **ja** or **zh-TW** ZIP. Simplified Chinese is a documentation option only. Updates use GitHub Releases.

**Project overview videos (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows may still report an untrusted publisher by default.** This is a trust limitation of self-signed certificates. The tool does not change Windows certificate trust settings.
>
> To trust the signature for your Windows user account, verify the certificate’s SHA-256 hash before importing it manually. [Verify and trust the self-signed certificate](docs/SIGNING.en.md)

Select the client card to choose an installation. Open **Options** to change the language or recording duration. Cache cleanup removes active `.spcb` shader files and keeps RAM cache backups.

Open **Options → Software updates** to check the installed version against GitHub Releases or open the release page.

To build the GUI from source, install Visual Studio 2022 with the Desktop development with C++ workload and the Windows SDK. Then run `.\gui\Build.ps1 -Language en`.

The dashboard, menus, dialogs and log use embedded Source Han Sans. Body text uses weight 400, emphasized text 600 and titles 700. The font permits commercial use and requires no installation. [Font license](LICENSE-Source-Han-Sans.txt)

Select your game client and use the large **Optimize & launch game** button on the left. Quick actions sit to its right. In compatibility mode, selecting JP locks **Keep launcher open** on. The dashboard uses the GPU when available and switches to software rendering if the graphics device fails. The activity log shows the graphics adapter or the fallback error code.

Click the arrow in the upper-right corner of **Activity log** and choose **Export log**. File Explorer opens the folder containing the file. A failed operation also saves a log. When reporting it on GitHub, include your server, the steps you took, and the expected and actual results. Check the log for personal paths before attaching it.

Compatibility mode is on by default and opens the official launcher. Turn it off to start the selected game executable directly with `-start=azurpromilia_launcher`. Keep launcher open is unavailable during direct launch. Turn compatibility mode back on if you need to update or sign in through the launcher, or if direct launch fails. In compatibility mode, TW and KR each have a Keep launcher open setting for the current session. The switch is locked on for JP to prevent the game from closing with the launcher.

When turning off compatibility mode, wait 15 seconds in the confirmation dialog, then confirm or cancel.

## Version history

<details>
<summary>Windows releases, newest first · v2.3.2</summary>

| Version | Release | Highlights |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Windows x64 | Combined release with the existing Windows features |
| [v2.3.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.1) | Stable GUI | Added the XXMI guide and manager button. Added NVIDIA App recommendations for GeForce RTX |
| [v2.3.0 LTSC](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0) | Stable GUI | TW launcher detection and a fix for flashing PowerShell windows |
| [v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) | Stable GUI | Rollback after failed optimization and optional Foxo bundles |
| [v2.2.7-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7-beta.1) | GUI beta | Rollback after failed optimization and launch checks |
| [v2.2.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.6) | Stable GUI | RAM disk controls and unified cache management |
| [v2.2.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.5) | Stable GUI | GUI language options and JP launcher detection |
| [v2.2.3](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.3) | Stable GUI | Fix for locating and starting the JP launcher |
| [v2.2.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.2) | Stable GUI | Choice of direct launch or the official launcher |
| [v2.2.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.1) | Stable GUI | Official launcher used in both launch modes |
| [v2.2.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.0) | Stable GUI | Manual update checks on GitHub |
| [v2.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.1.0) | Stable GUI | Option to launch after a system setting fails |
| [v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0) | Stable GUI | Performance CSVs with process and disk statistics · [User guide · v2.0.0](docs/GUI-v2.0.0.md) |
| [v2.0.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0-beta.1) | GUI beta | Direct launch and compatibility mode |
| [v1.3.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.3.0-beta.1) | GUI beta | Dedicated launch button and JP launcher protection |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI beta | Consistent version labels across builds and logs |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI beta | Themed dialogs and direct access to the log folder |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI beta | Native Windows dashboard and log export |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | Stable scripts | JP launch with optional Foxo translation |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | Stable scripts | Prelaunch checks and Game DVR verification |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | Stable scripts | Japanese menus and a standalone performance monitor |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | Stable scripts | Cache cleanup, relocation and performance tuning |

</details>

<details>
<summary>Mac releases and earlier tests, newest first · v2.3.2</summary>

| Version | Release | Highlights |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Mac ARM64 | JP Wine repair, timing and cache comparisons |
| [v1.1.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) | JP utility for Apple silicon | [Four interface languages, DXMT and D3DMetal options, and a MetalFX preview](docs/MAC-v1.1.0-mac.md) |
| [v1.0.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0-mac) | JP test utility | JP test utility with setup guides in four languages |
| [v2.3.0-mac-beta.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.7) | Mac beta | SwiftUI app for setup, reports and removal |
| [v2.3.0-mac-beta.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.6) | Mac beta | DXMT cache backup and size report |
| [v2.3.0-mac-beta.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.5) | Mac beta | JP login screen test on Apple silicon |
| [v2.3.0-mac-beta.4](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.4) | Mac beta | Read-only diagnostics for Intel Macs with Boot Camp |
| [v2.3.0-mac-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.2) | Mac beta | Processor compatibility test on Apple silicon |
| [v2.3.0-mac-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.1) | Mac beta | Boot Camp test plan for Intel Macs |

</details>

**[Stable scripts v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0)** · Extract the whole folder, double-click `Start-Optimized.bat` and choose **[1]** to open the mode menu. After an operation finishes, you can choose another mode. Enter **[0]** to return to the tools list.

## Cache growth and stuttering

Use these checks to investigate common issues in **Azur Promilia** on Windows.

1. **Shader cache growth.** The game can write about **450 MB** of `ShaderProgramCodeCache` data to `%TEMP%` at launch. The game cleans up by size, so older files can remain. You can check, clear or move the cache.
   - Reference: [你的C盘正在被蓝色星原无限塞屎 (Bilibili)](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **Stuttering** can have several causes. Record CPU, GPU and memory usage during the same scene before and after changing one setting.
   - References: [technical analysis](https://www.bilibili.com/video/BV1xv1Nz9Ewf), [why closing the launcher makes the game smoother](https://www.bilibili.com/video/BV1js11zXEBd)

## Screen translation with Foxo

Use **Translate screen** to open Foxo for Japanese-to-Simplified-Chinese translation.

1. Download the [Foxo v0.7.2 portable ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) and extract it to a writable folder. Skip this step if Foxo is already installed.
2. The portable ZIP includes the Japanese–Simplified Chinese glossary and both Japanese OCR models.
3. Click **Translate screen**. If prompted, choose **Select folder and start** and select the folder containing `Foxo.exe`. The optimizer remembers it for the next launch. If you move Foxo, use **Foxo setup and location** in Options.

In Foxo, choose application-window translation and select the game window. By default, MyMemory receives recognized text that the glossary cannot match.

For BAT option 5, use the Foxo source installation in the [v1.1.0 guide](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0/README.md). Open the BAT as a standard user. The optimizer requests elevation separately.

### Foxo FAQ

**Which ZIP should I download?**

Use the v2.3.2 ZIP for your language. Download Foxo separately if you need translation. The older v2.2.7 Full ZIP includes Foxo v0.6.2.

**What if Translate screen does nothing or opens an older copy?**

Run `Foxo.exe` from its folder. If it starts, select that folder under **Options → Foxo setup and location**. If files are missing, verify the ZIP’s SHA-256 and extract it to a new folder.

**How do I update Foxo separately?**

Check for updates in Foxo under **Settings → Software updates**. To update manually, close Foxo and replace only `Foxo.exe` with the [v0.7.2 executable](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe). Keep the configuration, glossary and models.

**What if a model fails to load or no text is recognized?**

Check for model files in `models/ocr/` next to `Foxo.exe`. If missing, extract the Foxo portable ZIP again. If the model loads, reselect the game window and compare both Japanese models under **Settings → Performance** using a clear Japanese menu.

**Why is there no Simplified Chinese international ZIP?**

The international optimizer comes in English, Japanese and Traditional Chinese. Simplified Chinese is available for documentation. The interface language does not change Foxo’s Japanese to Simplified Chinese translation.

## Server coverage (checked 2026-11-30)

| Server | Publisher | Client files | Cache directory (auto-detected) | Coverage |
|---|---|---|---|---|
| JP | Yostar | `AzurPromiliaJP.exe` / `AZUPRO_JP_Gamelauncher.exe` | `%TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache` | ✅ Verified (tested on a real JP install) |
| TW | JIMI | `AzurPromilia*.exe` / `launcher*.exe` | `%TEMP%\manju\AzurPromilia\...` or `%TEMP%\manjuu\...` - **both variants are handled** | ✅ Community-reported (PTT/Bahamut/NGA); both folder variants cleaned |
| KR | Nexon | `AzurPromilia*.exe` (installed via the official site's GAME START flow) | exact folder not publicly documented - **auto-discovered**: any `AzurPromilia*` folder under `%TEMP%\nexon\` is also handled | ⚠️ **NOT TESTED on a real KR client yet** - if anything behaves differently, please report an issue |
| Global / EN | TBD | TBD | TBD | ⏳ Not released yet (planned 2027) - verify when it ships |

> The mainland-CN client (蓝色星原：旅谣, simplified Chinese) is **excluded** where it can be identified. A Chinese edition that supports the CN client exists in the sibling project `蓝色星原一键优化`.

## Safety (important)

The game ships the kernel-level anti-cheat **Tencent ACE**. This toolkit only performs **system-level, reversible** operations:

- power plan switching (High performance)
- In compatibility mode, closing a verified launcher after the game window is ready, except for JP
- game process priority adjustment (standard Windows API)
- Setting the current user Game DVR capture preference to off and verifying the value after writing
- Windows Defender exclusions (less real-time scanning during the 450 MB cache rewrite)
- deleting / relocating the shader cache directory (the game regenerates it)

**No injection, no game file/memory/packet/save modification** - nothing that ACE looks at. It will not get you banned. Do **not** use injector-style tools (OptiScaler, ReShade, etc.) on this machine.

## Directory structure · BAT

```text
Start-Optimized.bat
Restore-Performance.bat
Performance-Monitor.bat
tools/
docs/
```

## Quick start for the BAT tools

**First-time setup (recommended order):**

```powershell
# 1) Move the cache directory to another drive (optional but recommended; press Enter for the suggested drive)
.\Start-Optimized.bat Move-Cache-to-Other-Drive

# 2) Install the logon self-healer (rebuilds the junction if a cleaner app deletes it)
.\Start-Optimized.bat Login-Healer -Install

# 3) One-time system setup (UAC prompt appears)
.\Start-Optimized.bat System-Setup

# 4) From now on, every time you play:
.\Start-Optimized.bat
```

## Start-Optimized menu

```
[1] Clean cache only (no optimize, no launch)
[3] Optimize + launch game (no clean)
[4] Optimize only (power plan, no launch)
[5] Launch JP with Foxo (source installation)
[6] Toggle compatibility mode
[0] Exit
```

Mode 3 applies performance settings and starts the game. The default game process priority is High.

If several clients are detected, the menu asks which one to launch.

Non-interactive usage:

```powershell
.\Start-Optimized.bat -Mode 1 -DryRun  # preview the cleanup
.\Start-Optimized.bat -DetectOnly      # print detection results only
```

| Parameter | Description |
|---|---|
| `-Mode 1/3/4/5/0` | Skip the menu and run that mode directly |
| `-DryRun` | Cleaning is preview-only |
| `-WaitSeconds N` | Max seconds to wait for the game process (default 180) |
| `-Priority High/AboveNormal/Normal` | Game process priority (default High) |
| `-ServerKey` | Select JP, TW or KR |
| `-CompatibilityMode` | Use the official launcher for this run |
| `-KeepLauncher` | Keep the launcher open in compatibility mode |
| `-ShutdownWsl` | Also shut down WSL2 to free memory |

In compatibility mode, the optimizer keeps the JP launcher running during both startup and standalone optimization. Closing it caused the game to exit during testing. To keep the launcher open on other servers too, use `-KeepLauncher`.

Before launching, the optimizer checks the detected client and executable. In compatibility mode, it reports the launcher and game processes separately. If startup fails, follow the warning and return to the mode menu. The Game DVR check confirms the registry value for the current user; it does not verify whether an existing recording has stopped.

## Standalone cache cleaner

Clean the cache only (no performance changes, no launch):

```powershell
.\Start-Optimized.bat Clean-Cache          # clean
.\Start-Optimized.bat Clean-Cache -DryRun  # preview
```

It **auto-detects everything** - the cache directories (JP `%TEMP%\YostarJP`, TW `%TEMP%\manju` / `%TEMP%\manjuu`, KR `%TEMP%\nexon\AzurPromilia*`), whether the game/launcher is running, and the installed client locations (registry + disk scan, for display only). **No hardcoded paths.** Deleting the cache is safe: the game regenerates it; account/saves are untouched. If a cache dir has been moved to another drive (junction), cleanup clears only its contents and keeps the junction.

## Script overview

Double-click `Performance-Monitor.bat` while playing to capture CPU, memory, and GPU metrics for five minutes. The CSV is saved in the project folder.

| Script | Purpose | When |
|---|---|---|
| Start-Optimized | Optimize and launch the game | Every session |
| Clean-Cache | Cache cleanup only | When you need the space |
| Optimize-Performance | Tweaks only (no launch) | Game already running / manually started |
| Restore-Performance | Restore power plan & priority | After gaming |
| System-Setup | Defender exclusions + Game DVR off | Once (admin) |
| Performance-Diagnostics | Sample CPU/RAM/GPU | When diagnosing stutter |
| Cache-Monitor | Measure per-session writes | When quantifying the issue |
| Move-Cache-to-Other-Drive | Relocate cache off system drive | Once / after junction loss |
| Login-Healer | Logon auto-repair of the junction | Once (install) |

## In-game settings (most important)

- If you see stutter with DLSS, try FSR or native resolution with TAA. Change one setting at a time so you can compare.
- disable adaptive/dynamic resolution;
- cap FPS at your monitor refresh rate; disable in-game V-Sync and use driver/G-Sync instead;
- if the game gets progressively worse, it's the memory leak - **fully restart the game**.

## Requirements

- Windows 10 / 11 (64-bit)
- Windows PowerShell 5.1 (built into Windows)
- Scripts are saved as **UTF-8 with BOM**, so PowerShell 5.1 renders all text correctly out of the box.
- **Windows 11 note**: fully supported. On Modern Standby (S0) laptops the High performance power plan may be hidden - the scripts fall back to Ultimate performance or create the plan (admin required); if it still fails, set **Settings > System > Power > Power mode** to "Best performance".
- Mode 3 and standalone optimization that waits for the game request administrator privileges when needed. Cache cleanup, detection, and power-plan-only mode do not request elevation.

## Restore settings and cache location

Close the game and launcher, then double-click `Restore-Performance.bat`.

- **1** Restore everything (default)
- **2** Restore performance only
- **3** Restore cache location only
- **0** Exit

For cache restoration, review the junctions and logon repair tasks, then type `YES`. Existing cache files on the destination drive are kept.

## FAQ

**Q: Can I get banned?**

No. Everything is a system-level setting; nothing is injected or modified. See Safety.

**Q: Which servers are supported?**

JP (Yostar), TW (JIMI), KR (Nexon). See the coverage table. The global/EN server is planned for 2027 - if it uses a different cache folder, contributions are welcome (see `tools/lib/Azur-Tools.psm1` -> `Get-AzurCachePaths`).

**Q: Does cleaning the cache make loading slower?**

No - the game re-writes the whole cache on every launch anyway (that's the bug). If you want to keep the cache, use menu mode 3.

**Q: My client was not detected?**

Detection scans registry uninstall info plus `<drive>:\YostarGames`, `<drive>:\AzurPromilia` and `<drive>:\Nexon` folders on fixed disks. For unusual locations, start the game manually and run `.\Start-Optimized.bat Optimize-Performance` to finish the tweaks.

**Q: The cache appeared on C: again?**

A cleaner app probably deleted the junction. Run `.\Start-Optimized.bat Move-Cache-to-Other-Drive` again, or install `Login-Healer -Install` to auto-repair it at logon.

**Q: How do I undo everything?**

Run `.\Start-Optimized.bat System-Setup -Remove` as an administrator to remove Defender exclusions added by System Setup.

**Q: How are the scripts signed?**

The PowerShell scripts and modules carry a self-signed Authenticode signature. Windows does not trust this publisher by default. The release includes the public [AzurPromilia-CodeSigning.cer](AzurPromilia-CodeSigning.cer) certificate and the `SHA256SUMS.txt` checksum manifest covering the BAT launchers and the other package files.

## Sources

- Videos: [BV1C714zyEs7](https://www.bilibili.com/video/BV1C714zyEs7/), [BV1xv1Nz9Ewf](https://www.bilibili.com/video/BV1xv1Nz9Ewf), [BV1js11zXEBd](https://www.bilibili.com/video/BV1js11zXEBd)
- [PTT: SSD 疯狂读写问题](https://pttweb.tw/C_Chat/M.1795713708.A.86D) (TW: `%TEMP%\manju\AzurPromilia`, JP: `%TEMP%\YostarJP\AzurPromiliaJP`)
- [PTT reply: JP/TW folder differences](https://pttweb.tw/C_Chat/M.1795714607.A.276)
- [AAYYY: PC 掉帧卡顿怎么办（台服 manjuu 文件夹膨胀）](https://www.aayyy.net/藍色星原-旅謠/藍色星原-旅謠-pc-掉幀卡頓怎麼辦-配置需求-ssd-讀寫與常見問題排查一次看/)
- [NGA: 非国服每次启动重生成着色器缓存](https://ngabbs.com/read.php?tid=47993201)
- [NGA: 所有 PC 端玩家注意，检查 C 盘](https://ngabbs.com/read.php?tid=47997774)
- [TapTap: 磁盘杀手 bug](https://www.taptap.cn/moment/875401334814149512)
- [MMORPGBR: global version planned for 2027; publishers Yostar(JP)/Nexon(KR)/JIMI(TW)/Manjuu(CN)](https://mmorpgbr.com.br/azur-promilia-ganha-data-de-lancamento-para-novembro-mas-versao-global-ficara-para-2027/)
- [Gameple: KR pre-download details](https://www.gameple.co.kr/news/articleView.html?idxno=217064)

## License

Dual license: the **code** (`.ps1` / `.psm1` / `.bat`) is licensed under [PolyForm Noncommercial License 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md); the **docs** (READMEs, release notes) are licensed under [CC BY-SA 4.0](LICENSE).
