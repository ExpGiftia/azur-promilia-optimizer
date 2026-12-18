<div align="center">

<img src="docs/assets/project-logo.png" width="144" height="144" alt="Azur Promilia Optimizer" />

# Azur Promilia PC Optimizer (International servers: JP / KR / TW)

Adjust launch settings, manage the shader cache, and record CPU, memory, and GPU usage to investigate stuttering on Windows.

<a href="https://github.com/ExpGiftia/azur-promilia-optimizer/releases/latest">Download</a> · <a href="#quick-start">Quick start</a>

<a href="./README.zh-CN.md" lang="zh-CN">简体中文</a> · <a href="./README.zh-TW.md" lang="zh-TW">繁體中文</a> · <strong>English</strong> · <a href="./README.ja.md" lang="ja">日本語</a>

<a href="./LICENSE-PolyForm-Noncommercial-1.0.0.md">Code · PolyForm Noncommercial 1.0.0</a> &nbsp;|&nbsp; <a href="./LICENSE">Documentation · CC BY-SA 4.0</a>

</div>

### [Windows x64 v2.3.0 LTSC · Stable release](./RELEASE-NOTES.md) · [GitHub](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/SHA256SUMS.txt)

[en ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip) · [ja ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip) · [zh-TW ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip)

> Complete the in-window guide before using the dashboard. Closing it early brings it back on the next launch. Replay it from Settings.

1. Choose Quick start on the left. In the game, select Very High graphics and 120 FPS, turn off VSync and DLSS, and select FSR. The guide leaves your settings unchanged.
2. Select your client and click Optimize & launch game. Keep the JP launcher open.
3. Advanced opens a confirmation with Go back selected. Choose Continue, then confirm twice after two separate three-second waits. The guide covers graphics, cache migration, RAM disk, recording and recovery steps.

Set textures to Very High and models to High or higher. Turn off volumetric fog. Try 60 FPS for stability on slower PCs. If you uncap the game, consider matching the driver frame cap to your refresh rate. FSR can reconstruct 1920 × 1080 from 1280 × 720. The internal resolution varies by preset. Adjust other effects to taste.

Close the game and launcher first. Setup, manual start and logon rebuild check for migrated cache links before mounting the RAM disk. Recognized paths return to normal directories under the current user’s %TEMP%. The old migration repair task is disabled and files on the original drive stay intact. Conflicting backups or unknown links stop the operation. If you installed a RAM disk with an earlier version, restore it with that version and set it up again to update the logon worker.

> **Mac:** Apple Silicon is not supported — ACE blocks the PC client on ARM. The only test path is an Intel Mac running Windows 10 via Boot Camp. [Status and test request](docs/MAC-SUPPORT.md) · **Intel x86 Mac testers wanted.**

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| GUI language | Optimizer only | Full ZIP · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

Extract one ZIP to a new folder and run `Optimizer.exe`. The full ZIP includes Foxo v0.6.2 for Japanese to Simplified Chinese translation. Choose **Translate screen** or run `Foxo/Foxo.exe`. Neither ZIP includes BAT scripts.

Foxo only v0.6.2 · [Portable ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [Update EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)

Choose the **en**, **ja** or **zh-TW** ZIP. Simplified Chinese is a documentation option only. Updates use GitHub Releases.


**Project overview videos (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows may still report an untrusted publisher by default.** This is a trust limitation of self-signed certificates. The tool does not change Windows certificate trust settings.
>
> To trust the signature for your Windows user account, verify the certificate’s SHA-256 hash before importing it manually. [Verify and trust the self-signed certificate](docs/SIGNING.en.md)

The release includes a standalone Windows GUI. Download the ZIP for your language, extract it and open `Optimizer.exe`. To build it from source, use Visual Studio 2022 with Desktop development with C++ and the Windows SDK. The client card selects the installation. Options contains the language and recording duration. Cache cleanup targets active `.spcb` shader files and keeps RAM-cache backups.

Open **Options → Software updates** to check the installed version against GitHub Releases or open the release page.

    .\gui\Build.ps1 -Language en

The dashboard, menus, dialogs and log use embedded Source Han Sans. Body text uses weight 400, emphasized text 600 and titles 700. The font permits commercial use and requires no installation. [Font license](LICENSE-Source-Han-Sans.txt)

Select your game client and use the large **Optimize & launch game** button on the left. Quick actions sit to its right. In compatibility mode, selecting JP locks **Keep launcher open** on. The dashboard uses the GPU when available and switches to software rendering if the graphics device fails. The activity log shows the graphics adapter or the fallback error code.

Click the arrow in the upper-right corner of **Activity log** and choose **Export log**. File Explorer opens the folder containing the file. A failed operation also saves a log. When reporting it on GitHub, include your server, the steps you took, and the expected and actual results. Check the log for personal paths before attaching it.

Compatibility mode is on by default and opens the official launcher. Turn it off to start the selected game executable directly with `-start=azurpromilia_launcher`. Keep launcher open is unavailable during direct launch. Turn compatibility mode back on if you need to update or sign in through the launcher, or if direct launch fails. In compatibility mode, TW and KR each have a Keep launcher open setting for the current session. The switch is locked on for JP to prevent the game from closing with the launcher.

When turning off compatibility mode, wait 15 seconds in the confirmation dialog, then confirm or cancel.

**[Archived international GUI v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0)** · [User guide · v2.0.0](docs/GUI-v2.0.0.md)

[Stable scripts v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0)

<details>
<summary>All versions, newest version number first</summary>

| Version | Distribution |
| --- | --- |
| [v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) | Stable GUI release |
| [v2.2.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.6) | Stable GUI release |
| [v2.2.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.5) | Stable GUI release |
| [v2.2.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.2) | Stable GUI release |
| [v2.2.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.1) | Stable GUI release |
| [v2.2.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.0) | Stable GUI |
| [v2.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.1.0) | Stable GUI |
| [v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0) | Stable GUI |
| [v2.0.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0-beta.1) | GUI prerelease |
| [v1.3.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.3.0-beta.1) | GUI prerelease |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI prerelease |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI prerelease |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI prerelease |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | Stable scripts |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | Stable scripts |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | Stable scripts |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | Stable scripts |

</details>

Download the ZIP for your language, extract the whole archive to a writable folder, and open `Optimizer.exe`. The GUI requires 64-bit Windows.

Extract the whole folder, double-click `Start-Optimized.bat` and choose **[1]** to open the mode menu. After an operation finishes, you can choose another mode. Enter **[0]** to return to the tools list.

One-click toolkit that fixes the two best-known PC issues of **Azur Promilia** on the international servers (anything outside mainland China):

1. **The system drive gets endlessly filled with shader cache** - every launch re-writes `450 MB of `ShaderProgramCodeCache` into `%TEMP%` and never cleans up the old files. A few days of playing can waste several GB and burn SSD write endurance.
   - Reference: [你的C盘正在被蓝色星原无限塞屎 (Bilibili)](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **Stuttering** can have several causes. Record CPU, GPU and memory usage during the same scene before and after changing one setting.
   - References: [technical analysis](https://www.bilibili.com/video/BV1xv1Nz9Ewf), [why closing the launcher makes the game smoother](https://www.bilibili.com/video/BV1js11zXEBd)

## Screen translation with Foxo

Use **Translate screen** to open Foxo v0.6.2 independently. This release translates Japanese into Simplified Chinese.

1. If you chose the full ZIP, skip the separate download. Otherwise, extract the [Foxo ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) to a writable folder.
2. The portable ZIP includes the Japanese–Simplified Chinese glossary and both Japanese OCR models.
3. Click **Translate screen**. If prompted, choose **Select folder and start** and select the folder containing `Foxo.exe`. The optimizer remembers it for the next launch. If you move Foxo, use **Foxo setup and location** in Options.

In Foxo, choose application-window translation and select the game window. By default, MyMemory receives recognized text that the glossary cannot match.

For BAT option 5, use the Foxo source installation in the [v1.1.0 guide](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0/README.md). Open the BAT as a standard user. The optimizer requests elevation separately.

### Foxo FAQ

**Which ZIP should I download?**

Choose the optimizer alone if you already have Foxo or do not need translation. For a first installation with translation, extract the Full ZIP and keep the entire `Foxo/` folder.

**What if Translate screen does nothing or opens an older copy?**

Run `Foxo/Foxo.exe` from the extracted Full ZIP. If it starts, open **Options → Foxo setup and location** and select the folder containing that executable. If files are missing, verify the ZIP against SHA256SUMS.txt and extract it to a new folder.

**How do I update Foxo separately?**

Check for updates in Foxo under **Settings → Software updates**. To update a stable copy manually, close Foxo and replace only `Foxo.exe` using the standalone download above. Keep your settings, glossary and models.

**What if a model fails to load or no text is recognized?**

Check for model files in `models/ocr/` next to `Foxo.exe`. If missing, extract the Full ZIP again. If the model loads, reselect the game window and compare both Japanese models under **Settings → Performance** using a clear Japanese menu.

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

## Directory structure

```text
Start-Optimized.bat
Restore-Performance.bat
tools/
docs/
```

## Quick start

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

- **Turn OFF DLSS** (it causes frame drops / intermittent stutter in this game) - use FSR or native + TAA;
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
