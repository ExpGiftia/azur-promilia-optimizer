# Azur Promilia | Mac test kit v2.3.0-mac-beta.6 · International

**Japanese PC client · Apple Silicon · Experimental.** Double-click **mac-deploy.command** to set up a separate CrossOver bottle. The kit uses your existing client and installed CrossOver. It does not install or patch CrossOver, download the game, modify ACE, or sign you in.

The earlier Yostar login screen observation used a locally modified Wine runtime. Stock CrossOver previously stopped at a Rosetta `EmulateForward` error. This kit automates the bottle setup only. Reaching the login screen, signing in and playing are separate milestones.

## Before opening the kit

- Use an Apple Silicon Mac with Rosetta 2 and a working CrossOver installation with DXMT and the Windows 10 64-bit template. Open CrossOver once to complete its setup. Close other Wine bottles. The setup script uses macOS system tools including /usr/bin/perl. No administrator access is needed.
- Extract your own trusted JP PC client and its official launcher to the same local APFS volume as your CrossOver bottles. Keep the two folders together. The kit checks these paths under ~/Downloads/YostarGames-JP or ~/Downloads/YostarGames, then offers a folder picker if needed.

```text
YostarGames-JP/
  AZUPRO_JP/
    AzurPromiliaJP.exe
    AzurPromiliaJPBase.dll
    AzurPromiliaJP_Data/
    AntiCheatExpert/
    GameAssembly.dll
    UnityPlayer.dll
  AZUPRO_JP_Gamelauncher/
    AZUPRO_JP_Gamelauncher.exe
```

- Keep the complete game and launcher folders including files omitted above. Network shares, symlinks and compressed archives are unsupported. Setup requires at least 12 GiB free beyond the extracted client. APFS cloning can share data initially. Updates and copies can need considerably more space.
- Confirm normal memory pressure in Activity Monitor before testing. On an 8 GiB Mac, close virtual machines first. If macOS blocks these unsigned scripts, stop and report the warning. Leave system security settings enabled.

If you tested beta.5, keep that bottle for rollback. This kit creates a separate beta.6 bottle and does not migrate guest sessions or account data.

## Deploy and launch

1. Extract the ZIP. Keep all five files together and double-click **mac-deploy.command**. Select the folder containing both JP folders if prompted.
2. The script creates **AzurPromilia-JP-beta.6** under the default user CrossOver Bottles directory. It copies the two folders with APFS cloning requested and compares the SHA-256 of both EXEs with your copies. This checks the copy. Verify the source independently.
3. The bottle uses DXMT, MSync off and a 30 FPS target cap. The initial window target is 854 × 480 below 16 GiB, or 1280 × 720 with 16 GiB or more. The game can override these settings. They do not impose a memory limit.
4. When prompted, type **y** to open the official launcher or press Return to leave the bottle ready for later. If asked to locate the installed game, choose **C:\AZUPRO_JP**. Stop if only a download is offered. Do not start another installation.
5. Use **Start Game** in the official launcher. Stop at the Yostar login screen without entering credentials. Stop earlier if the system becomes unresponsive, memory pressure rises sharply or an anti-cheat error appears. The kit has no background monitor.

Opening **mac-deploy.command** again reuses the marked bottle and preserves its current settings and files. It does not refresh the game from the source. A failed or interrupted CrossOver setup may leave an unmarked bottle. Inspect it in CrossOver before retrying. The kit refuses to overwrite unmarked bottles.

## Shader cache reuse

The JP client can discard and rewrite Unity `.spcb` files during startup. On the test Mac, the directory measured about 466 MiB during loading and about 59 MiB later. These are samples of disk occupancy. They do not measure total writes or prove that Metal recompiled every shader.

[DXMT](https://github.com/3Shain/dxmt/releases/tag/v0.71) keeps translated shaders separately. The current [D3D11 cache implementation](https://github.com/3Shain/dxmt/blob/main/src/d3d11/d3d11_pipeline_cache.cpp) uses a shader digest and a variant digest. Identical input bytecode can need different Metal libraries. Leave both cache layers in place between tests.

- **Normal launch.** DXMT uses the existing per-executable database. The helper leaves an existing database or associated sidecar files alone. Other bottles running the same executable can share this cache.
- **After a clean exit.** With Apple developer tools and their Python 3 installed, the optional helper saves a local SQLite snapshot in the test bottle's `.dxmt-snapshots` folder. It recognizes `shaders_320.db` with the `cache_7` schema. It keeps older variants in the offline copy for the same environment and prefers newer entries for matching keys. Allow space for the database and a temporary copy. No snapshots are included in the ZIP.
- **When the database is missing.** The helper checks the snapshot checksum, schema, Metal library headers, macOS build, chip, DXMT components, JP executable and Unity player before restoring. A missing helper, unsupported format or incompatible backup leaves recovery to DXMT. Do not copy caches between Macs or delete caches to force a test.
- **Limits.** The helper does not prevent Unity writes, precompile unseen variants or restore Apple's separate pipeline cache. Launch time, FPS and frame pacing improvements have not been measured.

## Dock icon

Only the top of the JP launcher's Dock icon appeared on the test Mac. A local Wine driver change read the full PNG resource length and restored the complete icon. This is a display issue. A cropped icon alone tells us nothing about the game's launch status. The kit leaves the installed Wine driver unchanged, so the clipping can still occur. Please report the launcher and game icons separately.

## Feedback and removal

- **mac-capture.command** prints the chip, OS, memory pressure, swap usage and selected keyword counts from the last available Unity log. This is a local summary. It also reports cache file counts and sizes. It sends nothing and cannot measure FPS or confirm login. Record the values at 30 seconds and 3 minutes if the Mac stays responsive.
- [Open the English feedback form in the release notes](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.6#feedback). The prefilled issue link opens a draft for your review. Omit account details, full logs, personal paths and login screenshots.
- **mac-remove.command** moves only the marked test bottle, including any changes made inside it, to Trash after you type **MOVE**. Quit Wine first. Save any files you need from the test copy beforehand. Source folders stay in place. If the move fails, inspect the bottle in CrossOver.

## Optional Terminal commands

From the extracted folder, run a read-only layout check or prepare the bottle without opening the launcher. Use explicit paths for a nonstandard CrossOver location or source directory.

```sh
./mac-deploy.command --check --source "$HOME/Downloads/YostarGames-JP"
./mac-deploy.command --deploy-only --app "/Applications/CrossOver.app" --source "$HOME/Downloads/YostarGames-JP"
```

## Feedback form

### Mac and client
- Mac model, chip, unified memory, macOS version:
- CrossOver version, stock or modified, graphics backend:
- JP game and launcher versions, storage type:

### Two launches with the same settings
- Furthest stage for each run and time to the Yostar login screen:
- Actual game window or full-screen resolution:
- Memory pressure, swap and measured FPS if available:
- Unity SPCB, DXMT DB plus WAL and snapshot sizes before and after:
- Snapshot message and any visible stutter:
- Launcher Dock icon (complete, cropped or missing) and game icon:
- Errors, reproduction steps and whether both processes quit normally:
