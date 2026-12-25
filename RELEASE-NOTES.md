## v2.3.1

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

| Packages | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip) |
