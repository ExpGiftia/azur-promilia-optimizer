# XXMI · Windows guide · v2.3.1

**English** · [日本語](WINDOWS-XXMI.ja.md) · [繁體中文](WINDOWS-XXMI.zh-TW.md) · [简体中文](WINDOWS-XXMI.zh-CN.md)

After you finish the guide, select **XXMI** between **Rescan** and **Options**. Click **Watch tutorial** to open the [DLSS 5 video on Bilibili](https://www.bilibili.com/video/BV1831JziE5U/).

Run `Optimizer.exe` without administrator privileges and click **Install / open XXMI**. On first use, the optimizer downloads [XXMI Launcher 2.5.0 Portable](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0), verifies the ZIP and extracts it. Windows may ask for administrator approval when XXMI starts. Use the same button to reopen the manager. If it’s already running, switch to its window.

For offline setup, use **Release page** to download `XXMI-Launcher-Portable-v2.5.0.zip` in advance. Put the original ZIP next to `Optimizer.exe` without renaming it. The optimizer checks for this file before downloading.

Nexus and ReShade are separate downloads. Opening the manager alone does not enable DLSS 5.

For the Japanese version, start the game from the Yostar launcher and leave it open while you play.

Installation folder `%LOCALAPPDATA%\ExpGiftia\XXMI-2.5.0`

[XXMI Launcher 2.5.0 ZIP](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) · SHA-256

`b519f223c8fa9493ecfae0661524d281d8086041d4413fcef0223dfb80d30493`

### NVIDIA App settings for GeForce RTX

For smoother gameplay and finer control over image quality, we recommend **NVIDIA App**. Go to **Graphics → Program Settings**, select the game and scroll to **Driver Settings**.

- For smoother motion, turn on **NVIDIA Smooth Motion** (AI frame interpolation) if available.
- To fine-tune upscaling, use **DLSS Override** to adjust **DLSS Super Resolution** where supported.

Available options depend on your GPU, driver and game support. You don’t need XXMI for these settings.

### Test coverage

We checked the guide, online download, offline extraction and file verification. Launch tests used a stand-in. We haven’t confirmed the XXMI window after administrator approval or tested in-game results.
