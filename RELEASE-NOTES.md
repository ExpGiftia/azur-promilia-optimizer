## v2.3.2 · Windows x64 / Mac ARM64

Windows revision 15 fixes exit code 87 when using `Start-Process` in Windows PowerShell 5.1. Both `--self-check` and `--verify-package` now work. If you downloaded the earlier Windows package, download the new ZIP and the three verification files together. Mac Build 14 is unchanged.

Windows and Mac now ship together. Choose English, Japanese or Traditional Chinese for Windows. Extract the entire ZIP to a new folder and keep the original file names. Windows checks all 56 listed files before opening the GUI or running a worker. If a check fails, extract a fresh official copy.

For a newly started game, Windows now watches the process for up to two seconds within the startup timeout. If the process exits during confirmation or startup times out, the optimizer tries to restore the power plan and Game DVR settings it changed. It does not monitor later gameplay for crashes.

### Mac · JP · Build 14

The app verifies its signed resource list before starting. If verification fails, replace the entire app with a fresh copy from the official ZIP. This check leaves the game and XXMI alone. This build also fixes the Yostar startup error that could occur while recording frame times. macOS may hide individual frame intervals. In that case, the corresponding statistics remain empty.

Mac JP can create a new Wine repair profile or use an existing repaired bottle. Frame timing and cache comparisons are optional. Standard CrossOver passed four standalone graphics tests. Wine repair offers external MetalFX preview only. Sign-in, gameplay and frame rate still need testing.

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip)

## 2.3.2 · Wine repair and measurements

Standard CrossOver retains four routes. If the JP process has no window, try Clone with fix. Use CrossOver 26.3 (26.3.0.39832) in /Applications, macOS 14+, Apple's Python 3.9+ and the [DXMT 0.81 archive](https://github.com/3Shain/dxmt/releases/tag/v0.81). Save dxmt-v0.81.tar.gz unchanged in Downloads. Pick the original JP bottle and XXMI, check paths and run setup. Build 14 combines the supplied Wine 11 components with local libraries in an isolated runtime. The new DXMT bottle ends in -W13. Wine repair offers external MetalFX preview only. The in-game DLSS instructions below apply only to standard CrossOver.

Select an existing repaired bottle and Use fixed bottle to keep its sync, DPI, frame cap and sign-in session. Game data will be saved there. Switch back to CrossOver and your original bottle to revert. Keep both copies. New copies do not migrate sign-in data.

Select Record frame times and cache changes before launching. Metal HUD will appear. Quit normally and use Open reports. frames.csv only contains Metal present intervals matched to the JP process. Null game_fps and p99_ms in result.json mean no valid samples. The separate window and preview intervals in preview-*.csv do not measure engine FPS.

Launch twice with matching versions and graphics settings. Compare previous_exit_to_start and launch_to_exit. Unity .spcb files and the shared DXMT database and WAL are tracked separately. Unchanged files do not prove cache hits or avoided compilation. Snapshotting reads the cache without writing it and can increase disk activity.

This tool supports Apple M-series Macs (ARM64). We recommend M4 or newer. Standalone tests used an M4. Gameplay remains unverified.

**Azur Promilia JP.app** manages the Japanese Windows client in CrossOver.

Choose English from the globe menu at the top right. Choose User guide to open this page.

### Windows x64

Windows x64 GUI stable release. Check the ZIP against `SHA256SUMS.txt`, extract it into a new folder and run `Optimizer.exe`. Keep the previous version and your recovery files. We used the same self-signed project certificate. Foxo and the BAT tools are separate downloads.

**Foxo v0.7.2** · Japanese to Simplified Chinese · [Windows x64 portable ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [Update EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

**English** · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

**[Join our Discord](https://discord.gg/vSjsTCJsfH)**

### NVIDIA App settings for GeForce RTX

For smoother gameplay and finer control over image quality, we recommend **NVIDIA App**. Go to **Graphics → Program Settings**, select the game and scroll to **Driver Settings**.

- For smoother motion, turn on **NVIDIA Smooth Motion** (AI frame interpolation) if available.
- To fine-tune upscaling, use **DLSS Override** to adjust **DLSS Super Resolution** where supported.

Available options depend on your GPU, driver and game support. You don’t need XXMI for these settings.

### Getting started

1. On first launch, select **Quick start**. Click **Next** twice, then **Finish**. The guide explains the settings without changing them.
2. Select your client and click **Optimize & launch game**. For the Japanese version, start the game from the Yostar launcher and leave it open while you play.
3. In the game, try **Very High** graphics, a **120 FPS** cap and **VSync off**. If the frame rate fluctuates, try **60 FPS**.

If you exit before finishing the first-run guide, it reappears on the next launch. To replay it later, choose **Options → Getting started**.

### XXMI Portable

After you finish the guide, select **XXMI** between **Rescan** and **Options**. Click **Watch tutorial** to open the [DLSS 5 video on Bilibili](https://www.bilibili.com/video/BV1831JziE5U/).

Run `Optimizer.exe` without administrator privileges and click **Install / open XXMI**. On first use, the optimizer downloads [XXMI Launcher 2.5.0 Portable](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0), verifies the ZIP and extracts it. Windows may ask for administrator approval when XXMI starts. Use the same button to reopen the manager. If it’s already running, switch to its window.

For offline setup, use **Release page** to download `XXMI-Launcher-Portable-v2.5.0.zip` in advance. Put the original ZIP next to `Optimizer.exe` without renaming it. The optimizer checks for this file before downloading.

Nexus and ReShade are separate downloads. Opening the manager alone does not enable DLSS 5.

### RAM disk

Close the game and launcher first. Setup, manual start and logon rebuild check for migrated cache links before mounting the RAM disk. Recognized paths return to normal directories under the current user’s %TEMP%. The old migration repair task is disabled and files on the original drive stay intact. Conflicting backups or unknown links stop the operation.

If you installed a RAM disk with an earlier version, restore it with that version and set it up again to update the logon worker.

### Test coverage

We checked the guide, online download, offline extraction and file verification. Launch tests used a stand-in. We haven’t confirmed the XXMI window after administrator approval or tested in-game results.

| Packages | Windows x64 / Mac ARM64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip) |
| Mac ARM64 · JP | [Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) |
