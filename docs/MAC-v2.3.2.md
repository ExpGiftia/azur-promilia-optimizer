# Azur Promilia JP · Mac v2.3.2 · Build 14

The app verifies its signed resource list before starting. If verification fails, replace the entire app with a fresh copy from the official ZIP. This check leaves the game and XXMI alone. This build also fixes the Yostar startup error that could occur while recording frame times. macOS may hide individual frame intervals. In that case, the corresponding statistics remain empty.

Mac JP can create a new Wine repair profile or use an existing repaired bottle. Frame timing and cache comparisons are optional. Standard CrossOver passed four standalone graphics tests. Wine repair offers external MetalFX preview only. Sign-in, gameplay and frame rate still need testing.

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [User guide](../tools/mac-test-kit/README.en.md)

## 2.3.2 · Wine repair and measurements

Standard CrossOver retains four routes. If the JP process has no window, try Clone with fix. Use CrossOver 26.3 (26.3.0.39832) in /Applications, macOS 14+, Apple's Python 3.9+ and the [DXMT 0.81 archive](https://github.com/3Shain/dxmt/releases/tag/v0.81). Save dxmt-v0.81.tar.gz unchanged in Downloads. Pick the original JP bottle and XXMI, check paths and run setup. Build 14 combines the supplied Wine 11 components with local libraries in an isolated runtime. The new DXMT bottle ends in -W13. Wine repair offers external MetalFX preview only. The in-game DLSS instructions below apply only to standard CrossOver.

Select an existing repaired bottle and Use fixed bottle to keep its sync, DPI, frame cap and sign-in session. Game data will be saved there. Switch back to CrossOver and your original bottle to revert. Keep both copies. New copies do not migrate sign-in data.

Select Record frame times and cache changes before launching. Metal HUD will appear. Quit normally and use Open reports. frames.csv only contains Metal present intervals matched to the JP process. Null game_fps and p99_ms in result.json mean no valid samples. The separate window and preview intervals in preview-*.csv do not measure engine FPS.

Launch twice with matching versions and graphics settings. Compare previous_exit_to_start and launch_to_exit. Unity .spcb files and the shared DXMT database and WAL are tracked separately. Unchanged files do not prove cache hits or avoided compilation. Snapshotting reads the cache without writing it and can increase disk activity.

This tool supports Apple M-series Macs (ARM64). We recommend M4 or newer. Standalone tests used an M4. Gameplay remains unverified.

**Azur Promilia JP.app** manages the Japanese Windows client in CrossOver.

Choose English from the globe menu at the top right. Choose User guide to open this page.
