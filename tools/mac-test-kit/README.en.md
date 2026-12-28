# Azur Promilia JP for CrossOver · Mac 2.3.2

The app verifies its signed resource list before starting. If verification fails, replace the entire app with a fresh copy from the official ZIP. This check leaves the game and XXMI alone. This build also fixes the Yostar startup error that could occur while recording frame times. macOS may hide individual frame intervals. In that case, the corresponding statistics remain empty.

## 2.3.2 · Wine repair and measurements

Standard CrossOver retains four routes. If the JP process has no window, try Clone with fix. Use CrossOver 26.3 (26.3.0.39832) in /Applications, macOS 14+, Apple's Python 3.9+ and the [DXMT 0.81 archive](https://github.com/3Shain/dxmt/releases/tag/v0.81). Save dxmt-v0.81.tar.gz unchanged in Downloads. Pick the original JP bottle and XXMI, check paths and run setup. Build 14 combines the supplied Wine 11 components with local libraries in an isolated runtime. The new DXMT bottle ends in -W13. Wine repair offers external MetalFX preview only. The in-game DLSS instructions below apply only to standard CrossOver.

Select an existing repaired bottle and Use fixed bottle to keep its sync, DPI, frame cap and sign-in session. Game data will be saved there. Switch back to CrossOver and your original bottle to revert. Keep both copies. New copies do not migrate sign-in data.

Select Record frame times and cache changes before launching. Metal HUD will appear. Quit normally and use Open reports. frames.csv only contains Metal present intervals matched to the JP process. Null game_fps and p99_ms in result.json mean no valid samples. The separate window and preview intervals in preview-*.csv do not measure engine FPS.

Launch twice with matching versions and graphics settings. Compare previous_exit_to_start and launch_to_exit. Unity .spcb files and the shared DXMT database and WAL are tracked separately. Unchanged files do not prove cache hits or avoided compilation. Snapshotting reads the cache without writing it and can increase disk activity.

This tool supports Apple M-series Macs (ARM64). We recommend M4 or newer. Standalone tests used an M4. Gameplay remains unverified.

**Azur Promilia JP.app** manages the Japanese Windows client in CrossOver.

Choose English from the globe menu at the top right. Choose User guide to open this page.

## In-game DLSS super resolution with DXMT

For the D3D11 client, choose DXMT and In-game DLSS SR in JP setup. Launch Yostar from the app. Start the game and enable DLSS in Graphics if offered. DXMT passes supported DLSS super resolution requests to MetalFX on your Mac. XXMI runs independently. No XXMI setting is required for scaling. If DLSS is missing, try another in-game option or switch to the external preview after quitting the game and launcher.

For the DLSS 5 tutorial, open the Windows optimizer and select XXMI in the top toolbar.

## Prepare

- Use macOS 13 or later on Apple silicon with Rosetta 2. Use a trusted CrossOver build with DXMT, the Win11 64-bit template for JP setup and the Win10 64-bit template for Legacy tools. D3DMetal also needs the Apple graphics libraries included with compatible CrossOver builds. The reference test used CrossOver 26.3.
- Supply your own official Japanese game and launcher. No client, CrossOver, patched Wine libraries, drivers, accounts or shader data are included.
- This ARM64 test app has a local ad hoc signature. It has no Developer ID signature or Apple notarization. Verify the release checksum. If macOS blocks it, keep protections enabled and review or build the source.
- Back up important sign-in data before testing. Do not sign out of an unlinked guest account. An existing bottle shares game updates and login state across sessions.
- Quit other Wine programs before deployment, launch or removal. Start with normal memory pressure. On Macs below 16 GiB, close virtual machines first.

## JP setup

1. Select the original CrossOver bottle containing both official JP directories in drive_c/YostarGames or drive_c. Extract [XXMI Launcher 2.5.0 Portable](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) outside that bottle and select Resources/Bin/XXMI Launcher.exe. Click **Check paths**. Use CrossOver 26.3 with the Win11 64-bit template for this workflow.
2. Quit the game and the Yostar launcher normally. Choose DXMT first for D3D11. Use D3DMetal for D3D12. Choose in-game DLSS super resolution or the external MetalFX preview separately. CrossOver forwards supported in-game DLSS SR requests to MetalFX. Enable DLSS in game if offered.
3. **Set up** creates a sibling PromiliaJP-FX-* bottle. The two JP folders are APFS clones. Updates consume additional disk space and do not sync to the original. The four routes reuse a copy for each MSync and DPI pair. The default uses MSync and 192 DPI. Switch only after quitting both the game and its launcher. The Open JP and XXMI button runs setup first, opens XXMI separately and starts Yostar. Start the game yourself from Yostar. The tool does not install mods, inject code or change ACE.
4. For the external route, use macOS 15.2 or newer and select only the JP game window. The 1.5× spatial preview includes UI. Interact with the original window. Stop if content is protected or blank. The preview counts are independent of engine FPS. **Test GPU** uses synthetic images. The results tab describes independent probes, with no gameplay claim.
5. Removing the app leaves bottles intact. To retire a managed copy, first secure account access, quit the software and locate the managed folder with **Show copy**. Keep the original. Legacy rollback commands below only apply to the legacy tools.

## Legacy tools

1. Extract the ZIP and open **Azur Promilia JP.app**. Select **DXMT** for the first run. The path next to **CrossOver** refers to the selected backend. Browse to a trusted CrossOver.app if needed. Each backend remembers its own selection locally.
2. Check **Bottle**. An existing standard JP installation can be reused. When no managed bottle exists and exactly one compatible bottle is found, it is selected automatically. Choose the new bottle entry if you want a separate installation.
3. For a new installation, select the extracted folder containing both `AZUPRO_JP` and `AZUPRO_JP_Gamelauncher`. Keep these on the same local APFS volume as your CrossOver bottles. Allow 12 GiB free at minimum and additional room for updates and changed files.
4. Click **Check** to validate the files and runtime layout. For a new installation click **Deploy bottle**. The app creates `AzurPromilia-JP-beta.7`, clones the directories on APFS and compares both executable SHA-256 values with the source. This checks the copy, not the authenticity of the original.
5. Click **Open launcher**. Keep the app open. If prompted, select the installed directory `C:\AZUPRO_JP` in the official launcher. Avoid a second download. Click **Start Game**. Record the furthest visible screen and stop on an anti-cheat error or severe memory pressure.
6. Quit the game and the official launcher, including its tray process. Wait for the session to end. Select the other backend, check its CrossOver path and launch again. The app requests the chosen backend for this session with `CX_GRAPHICS_BACKEND`. It defaults to DXMT on app startup. CrossOver launches outside this app use the bottle's own settings.
7. **Details** shows local output. **Tools → Local report** counts cache files, memory and log events. A log can be from a prior session. No report is sent automatically. Review paths and identifiers before sharing.

## Changes and limits

- Existing JP bottles support check, report and launch. The app leaves their registry presets and snapshot folders alone. The game and launcher still write to the bottle. The app only recognizes the standard JP layout under `drive_c` in the default CrossOver Bottles directory.
- New bottles use DXMT as the saved default. Their initial window target is 854 × 480 below 16 GiB and 1280 × 720 otherwise. The DXMT target is 30 FPS. The client can override the window size. D3DMetal can have different frame pacing.
- Unity's SPCB cache stays writable. A separate read-only experiment caused write errors and a crash. The app does not block writes, simulate success or purge caches.
- On the managed DXMT path only, optional local snapshots retain compatible shader records after normal exit. Restore requires a missing live database and no busy sidecars. The helper checks the game, runtime, OS, chip and database format. It requires Python 3 from the Apple developer tools. Without it, normal DXMT caching remains available. No DXMT database is imported into D3DMetal. Repeated Unity writes and shader compilation can still occur.
- The app has its own icon. A cropped official launcher Dock icon can still occur under Wine. A separate local driver experiment is excluded from this download.
- Stock CrossOver can stop at Rosetta EmulateForward. A separate local runtime reached the Yostar login flow. Guest resource updates were observed. Web login can show a blank page or crash in Vuplex. D3DMetal is available for comparison. Apple authorization, account callbacks, game gateway connectivity, M4 performance and sustained play remain unverified. The app makes no network, anti-cheat or browser security changes.

## Rollback and feedback

Quit both Windows programs, select DXMT again and reopen the launcher. To discard the legacy beta.7 bottle, select it, choose **Tools → Move beta.7 bottle to Trash** and confirm. This includes its game copy, sign-in data and snapshots. Keep your source and back up any account data first. The tool refuses to remove existing installations or unmarked folders. If setup stops before creating its marker, inspect the partial bottle in CrossOver before retrying.

[Feedback](https://github.com/ExpGiftia/azur-promilia-optimizer/issues). Share counts and reproduction steps only. Omit raw logs, credentials, codes, cookies, account IDs and authorization URLs.

## Build and test from source

Use the release branch and current Xcode Command Line Tools on Apple silicon. From `tools/mac-test-kit` run the following in a terminal with a fresh output directory.

- `/usr/bin/python3 -B test_locales.py`
- `/usr/bin/python3 -B test_cache.py`
- `/usr/bin/python3 -B test_deploy.py`
- `/bin/bash build.sh ./build`

The build draws the icon, compiles the SwiftUI app, embeds the Perl helper, cache helper and all four guides, signs ad hoc and produces the release ZIP. The tests do not launch the game. Only the app is distributed in the ZIP.
