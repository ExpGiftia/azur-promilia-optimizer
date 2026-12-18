# v2.3.0-mac-beta.6 — JP on Apple Silicon: shader cache reuse and Dock icon findings

**JP client only · Apple Silicon · Experimental**

[Download mac-test-kit-v2.3.0-mac-beta.6-int.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0-mac-beta.6/mac-test-kit-v2.3.0-mac-beta.6-int.zip) · [Report a test result](https://github.com/ExpGiftia/azur-promilia-optimizer/issues/new?title=%5BMac%20beta.6%5D%20JP%20%E2%80%94%20%3Cchip%3E%20%E2%80%94%20%3Cresult%3E&body=%23%23%23%20Mac%20and%20client%0A-%20Mac%20model%2C%20chip%2C%20unified%20memory%2C%20macOS%20version%3A%0A-%20CrossOver%20version%2C%20stock%20or%20modified%2C%20graphics%20backend%3A%0A-%20JP%20game%20and%20launcher%20versions%2C%20storage%20type%3A%0A%0A%23%23%23%20Two%20launches%20with%20the%20same%20settings%0A-%20Furthest%20stage%20for%20each%20run%20and%20time%20to%20the%20Yostar%20login%20screen%3A%0A-%20Actual%20game%20window%20or%20full-screen%20resolution%3A%0A-%20Memory%20pressure%2C%20swap%20and%20measured%20FPS%20if%20available%3A%0A-%20Unity%20SPCB%2C%20DXMT%20DB%20plus%20WAL%20and%20snapshot%20sizes%20before%20and%20after%3A%0A-%20Snapshot%20message%20and%20any%20visible%20stutter%3A%0A-%20Launcher%20Dock%20icon%20%28complete%2C%20cropped%20or%20missing%29%20and%20game%20icon%3A%0A-%20Errors%2C%20reproduction%20steps%20and%20whether%20both%20processes%20quit%20normally%3A%0A)

Beta.6 adds a local DXMT cache backup and a cache-size report. The JP client can still rewrite its own cache. The Dock icon fix was verified in a separate Wine build and is documented below. The Windows optimizer is unchanged.

## Run the test

1. Use Rosetta 2, a working CrossOver installation with DXMT and your own extracted JP game and official launcher. Keep `AZUPRO_JP` and `AZUPRO_JP_Gamelauncher` together on the same local APFS volume as the bottles. Allow at least 12 GiB free for setup. The scripts are unsigned. Keep macOS security protections enabled.
2. Extract all five files and open **mac-deploy.command**. The kit creates `AzurPromilia-JP-beta.6` and leaves beta.5 intact. It targets 854 × 480 below 16 GiB or 1280 × 720 on larger Macs, with a 30 FPS cap. The game can override the requested resolution.
3. Start at normal memory pressure. Type **y** to open the official launcher. If asked, select `C:\AZUPRO_JP`. Use **Start Game** and stop at the Yostar login screen. Quit if the Mac becomes unresponsive, pressure rises sharply or an anti-cheat error appears.
4. Run **mac-capture.command** before and after two comparable launches. Keep caches intact. **mac-remove.command** moves only the marked beta.6 bottle and its snapshots to Trash after confirmation.

## What we verified

On an A18 Pro Mac with 8 GiB, macOS 27.0 and a locally modified CrossOver 26.3.0 runtime, the JP client previously reached the Yostar login screen. A tester also reported reaching the resource update via guest access. Third-party web login can stall or crash in Vuplex. Stock CrossOver previously stopped at Rosetta `EmulateForward`. The kit includes no runtime patches, game files or anti-cheat changes.

We tested isolated deployment, reuse, removal and recovery safeguards. A restore into a temporary directory reproduced all 5,356 key/value pairs from one DXMT database. This count measures stored variants. Cache hits during gameplay, sustained performance and M4 compatibility still need testing.

## Shader cache reuse

The JP client can discard and rewrite Unity `.spcb` files during startup. On the test Mac, the directory measured about 466 MiB during loading and about 59 MiB later. These are samples of disk occupancy. They do not measure total writes or prove that Metal recompiled every shader.

[DXMT](https://github.com/3Shain/dxmt/releases/tag/v0.71) keeps translated shaders separately. The current [D3D11 cache implementation](https://github.com/3Shain/dxmt/blob/main/src/d3d11/d3d11_pipeline_cache.cpp) uses a shader digest and a variant digest. Identical input bytecode can need different Metal libraries. Leave both cache layers in place between tests.

- **Normal launch.** DXMT uses the existing per-executable database. The helper leaves an existing database or associated sidecar files alone. Other bottles running the same executable can share this cache.
- **After a clean exit.** With Apple developer tools and their Python 3 installed, the optional helper saves a local SQLite snapshot in the test bottle's `.dxmt-snapshots` folder. It recognizes `shaders_320.db` with the `cache_7` schema. It keeps older variants in the offline copy for the same environment and prefers newer entries for matching keys. Allow space for the database and a temporary copy. No snapshots are included in the ZIP.
- **When the database is missing.** The helper checks the snapshot checksum, schema, Metal library headers, macOS build, chip, DXMT components, JP executable and Unity player before restoring. A missing helper, unsupported format or incompatible backup leaves recovery to DXMT. Do not copy caches between Macs or delete caches to force a test.
- **Limits.** The helper does not prevent Unity writes, precompile unseen variants or restore Apple's separate pipeline cache. Launch time, FPS and frame pacing improvements have not been measured.

## Dock icon

Only the top of the JP launcher's Dock icon appeared on the test Mac. A local Wine driver change read the full PNG resource length and restored the complete icon. This is a display issue. A cropped icon alone tells us nothing about the game's launch status. The kit leaves the installed Wine driver unchanged, so the clipping can still occur. Please report the launcher and game icons separately.

## Feedback

[Open the English feedback form](https://github.com/ExpGiftia/azur-promilia-optimizer/issues/new?title=%5BMac%20beta.6%5D%20JP%20%E2%80%94%20%3Cchip%3E%20%E2%80%94%20%3Cresult%3E&body=%23%23%23%20Mac%20and%20client%0A-%20Mac%20model%2C%20chip%2C%20unified%20memory%2C%20macOS%20version%3A%0A-%20CrossOver%20version%2C%20stock%20or%20modified%2C%20graphics%20backend%3A%0A-%20JP%20game%20and%20launcher%20versions%2C%20storage%20type%3A%0A%0A%23%23%23%20Two%20launches%20with%20the%20same%20settings%0A-%20Furthest%20stage%20for%20each%20run%20and%20time%20to%20the%20Yostar%20login%20screen%3A%0A-%20Actual%20game%20window%20or%20full-screen%20resolution%3A%0A-%20Memory%20pressure%2C%20swap%20and%20measured%20FPS%20if%20available%3A%0A-%20Unity%20SPCB%2C%20DXMT%20DB%20plus%20WAL%20and%20snapshot%20sizes%20before%20and%20after%3A%0A-%20Snapshot%20message%20and%20any%20visible%20stutter%3A%0A-%20Launcher%20Dock%20icon%20%28complete%2C%20cropped%20or%20missing%29%20and%20game%20icon%3A%0A-%20Errors%2C%20reproduction%20steps%20and%20whether%20both%20processes%20quit%20normally%3A%0A) or copy the template below. Failed launches are welcome. Use `N/A` for unknown values. Omit account details, personal paths, tokens, full logs, login screenshots and cache files.

```markdown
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
```

**ZIP SHA-256** `b6e3cb7a0569b31f8c8165ce6c3f96c9693f604cd7b0284ce944c1a125a928f3`
