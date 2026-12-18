> [!WARNING]
> **Please [download the v2.3.0 LTSC ZIP again](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0). This update fixes a PowerShell window that could briefly appear during background RAM disk tasks.**
>
> The version number is the same. Extract the ZIP into a new folder and run the new `Optimizer.exe`. If you already use a RAM disk, close the game and launcher, then select **RAM disk → Start RAM disk** once to update the scheduled tasks.

## v2.3.0 LTSC

> Windows x64 GUI stable release. Verify the ZIP against `SHA256SUMS.txt`. Extract into a new folder and run `Optimizer.exe`. Keep your previous installation and recovery files. This build uses the project’s original self-signed certificate. Windows may show an untrusted publisher by default. This package excludes Foxo and BAT tools.

**English** · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

**[Join our Discord](https://discord.gg/vSjsTCJsfH)**

Fixed an issue where the optimizer could find the TW game in `AzurPromilia_TC\AzurPromilia_TC_game` but miss its launcher. It now checks `AzurPromilia_TC\launcher.exe` first, then uses the newest version folder containing `launcher.exe`. The log shows the launcher path or `launcher=<not found>`. If you ran into this issue, download the v2.3.0 ZIP again.

### Quick start

1. On first launch, select **Quick start**. Click **Next** twice, then **Finish**. The guide explains the settings without changing them.
2. Select your client and click **Optimize & launch game**. For the Japanese version, start the game from the Yostar launcher and leave it open while you play.
3. In the game, try **Very High** graphics, a **120 FPS** cap and **VSync off**. If the frame rate fluctuates, try **60 FPS**. The original v2.3.0 guide also suggests turning off DLSS and using FSR.

If you exit before finishing the first-run guide, it reappears on the next launch. To replay it later, choose **Options → Getting started**.

**Optional advanced guide** — Choose **Advanced** instead of **Quick start** to review graphics, cache migration, RAM disk setup, performance recording and recovery. **Go back** is selected by default. Click **Continue**, wait three seconds and select **Are you sure?** when the button becomes available. After another three seconds, select **Really sure?** to begin.

### RAM disk

Close the game and launcher first. Setup, manual start and logon rebuild check for migrated cache links before mounting the RAM disk. Recognized paths return to normal directories under the current user’s %TEMP%. The old migration repair task is disabled and files on the original drive stay intact. Conflicting backups or unknown links stop the operation.

If you installed a RAM disk with an earlier version, restore it with that version and set it up again to update the logon worker.

### Test coverage

Launch tests used simulated clients. Live game sessions and physical RAM disk mounts are pending. Update checks are manual in this build.

| Packages | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip) |

If you already have the unsigned build of this version, extract the signed package into a new folder.

### Japanese server screen translation

For a Japanese-to-Simplified-Chinese overlay, download [Foxo v0.7.1](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.1/Foxo-OCR-JP-win-x64-v0.7.1.zip), extract the ZIP, run `Foxo.exe` and select the game window. The package includes Japanese OCR models and a bilingual glossary.
