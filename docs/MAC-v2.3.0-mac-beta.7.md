# v2.3.0-mac-beta.7 — JP deployment GUI for CrossOver

**Japanese client only · Apple silicon · Experimental pre-release**

[Download mac-test-kit-v2.3.0-mac-beta.7-int.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0-mac-beta.7/mac-test-kit-v2.3.0-mac-beta.7-int.zip) · [Report a test result](https://github.com/ExpGiftia/azur-promilia-optimizer/issues/new?title=%5BMac%20beta.7%5D%20JP%20%E2%80%94%20%3Cchip%3E%20%E2%80%94%20%3Cresult%3E&body=%23%23%23%20Mac%20and%20setup%0A-%20Chip%2C%20unified%20memory%2C%20macOS%2C%20CrossOver%20version%20and%20runtime%20type%0A-%20JP%20game%20and%20launcher%20versions%2C%20new%20or%20existing%20bottle%0A-%20Check%20and%20deployment%20result%2C%20actual%20resolution%2C%20launcher%20Dock%20icon%0A%0A%23%23%23%20Compare%20two%20sessions%0A-%20DXMT%20and%20D3DMetal%20results%2C%20furthest%20screen%20and%20time%20to%20reach%20it%0A-%20Login%20method%20and%20whether%20the%20page%20rendered%2C%20with%20no%20personal%20information%0A-%20Memory%20pressure%2C%20swap%2C%20FPS%20if%20measured%20and%20visible%20stalls%0A-%20Unity%20and%20DXMT%20sizes%20before%20and%20after%2C%20snapshot%20status%20and%20error%20counts%0A-%20Reproduction%20steps%2C%20normal%20exit%20and%20return%20to%20DXMT%0A%0ADo%20not%20attach%20raw%20logs%2C%20personal%20paths%2C%20account%20IDs%2C%20tokens%2C%20codes%20or%20sign-in%20URLs.) · [Build and usage guide](https://github.com/ExpGiftia/azur-promilia-optimizer/tree/release/v2.3.0-mac-beta.7/tools/mac-test-kit)

Beta.7 replaces the separate deployment, report and removal entry points in the download with one native SwiftUI app. It launches the official Japanese Windows launcher through an installed copy of CrossOver. The Windows optimizer and CN release are unchanged.

## Run the test

1. Use macOS 13 or later with Rosetta 2 and a trusted CrossOver installation with DXMT and the Win10 64-bit template. D3DMetal needs the corresponding Apple libraries. Bring your own JP client and official launcher. Keep guest data backed up.
2. Verify the ZIP checksum and extract **Azur Promilia JP.app**. The app is ad hoc signed and has no Developer ID signature or Apple notarization. If blocked, keep macOS protections enabled. Source and build instructions are linked above.
3. Quit other Wine programs. Start with **DXMT**. Verify the CrossOver path and bottle name. A sole compatible JP bottle is selected automatically when no beta.7 bottle exists. Existing bottles support checking, reporting and launching without importing another game copy.
4. For a separate test choose **Create a new beta.7 bottle**. Select the local folder containing both `AZUPRO_JP` and `AZUPRO_JP_Gamelauncher` on the same APFS volume as your bottles. Keep at least 12 GiB free plus room for updates. Use **Check**, then **Deploy bottle** if needed.
5. Choose **Open launcher**. If prompted, select `C:\AZUPRO_JP` and use **Start Game**. Record the furthest screen. Stop on an anti-cheat error or severe memory pressure.
6. Exit both Windows programs completely. Switch to **D3DMetal** to compare, or return to **DXMT** to roll back. Verify the CrossOver path for each backend. No reinstall is needed.

## What changed since beta.6

- **Graphics selection.** Each launch requests DXMT or D3DMetal through CrossOver. The app remembers the chosen CrossOver location for each backend locally. The session choice leaves the bottle default intact. The GUI opens on DXMT.
- **Deployment.** The app checks required files, clones a new installation on APFS and compares the two executable hashes with the source. Only new bottles receive the window targets of 854 × 480 below 16 GiB or 1280 × 720 otherwise, plus a DXMT 30 FPS target. The game may override the window size.
- **Caches.** Unity keeps write access. The separate read-only experiment produced 96 write failures and a crash. It has been retired. Optional DXMT snapshots run only on the managed beta.7 DXMT path, require Apple developer tools with Python 3 and preserve existing live databases. D3DMetal uses its own caches. Repeated writes can continue. No performance improvement is claimed.
- **Diagnostics.** Tools → Local report includes Unity and DXMT sizes, memory pressure, swap, audio stalls, allocation and null-reference errors, shader write failures, KCP timeouts, crash markers and Chromium shared-image errors. Logs can belong to a previous run. No automatic upload.
- **Icon and cleanup.** The app has a new icon. Wine may still crop the official launcher's separate Dock icon. The local driver experiment is excluded. Removal requires confirmation and moves only the marked beta.7 bottle, including its local data and snapshots, to Trash. Other bottles are protected.

## What we verified

- Compiled and rendered the arm64 GUI. Both backend selections passed setup and local report checks. The extracted app passed signature and resource checks. Cache and bottle safety tests passed.
- On an 8 GiB A18 Pro Mac with stock CrossOver 26.3, isolated Direct3D 11 probes using the same saved DXMT default returned Apple A18 Pro with DXMT and AMD Compatibility Mode with D3DMetal. Both reported feature level 11.1.
- Separate local game tests used a modified compatibility runtime. DXMT reached guest resource updates. D3DMetal reached the login flow. The public ZIP contains no game, Wine build, driver patch, account data or shader database. A clean end-to-end game launch from this GUI on stock CrossOver remains unverified.

## Known issues

Stock CrossOver may stop at Rosetta EmulateForward. Vuplex can show a blank authorization page or crash. DXMT logs showed shared-image and SkSurface failures. Apple web login under D3DMetal has yet to be tested. Guest authentication can succeed while the game gateway times out. No proxy, login, browser security or anti-cheat settings are changed. M4 performance, authorization callbacks and sustained play need separate reports.

## Feedback

[Open the prefilled issue form](https://github.com/ExpGiftia/azur-promilia-optimizer/issues/new?title=%5BMac%20beta.7%5D%20JP%20%E2%80%94%20%3Cchip%3E%20%E2%80%94%20%3Cresult%3E&body=%23%23%23%20Mac%20and%20setup%0A-%20Chip%2C%20unified%20memory%2C%20macOS%2C%20CrossOver%20version%20and%20runtime%20type%0A-%20JP%20game%20and%20launcher%20versions%2C%20new%20or%20existing%20bottle%0A-%20Check%20and%20deployment%20result%2C%20actual%20resolution%2C%20launcher%20Dock%20icon%0A%0A%23%23%23%20Compare%20two%20sessions%0A-%20DXMT%20and%20D3DMetal%20results%2C%20furthest%20screen%20and%20time%20to%20reach%20it%0A-%20Login%20method%20and%20whether%20the%20page%20rendered%2C%20with%20no%20personal%20information%0A-%20Memory%20pressure%2C%20swap%2C%20FPS%20if%20measured%20and%20visible%20stalls%0A-%20Unity%20and%20DXMT%20sizes%20before%20and%20after%2C%20snapshot%20status%20and%20error%20counts%0A-%20Reproduction%20steps%2C%20normal%20exit%20and%20return%20to%20DXMT%0A%0ADo%20not%20attach%20raw%20logs%2C%20personal%20paths%2C%20account%20IDs%2C%20tokens%2C%20codes%20or%20sign-in%20URLs.)

### Mac and setup
- Chip, unified memory, macOS, CrossOver version and runtime type
- JP game and launcher versions, new or existing bottle
- Check and deployment result, actual resolution, launcher Dock icon

### Compare two sessions
- DXMT and D3DMetal results, furthest screen and time to reach it
- Login method and whether the page rendered, with no personal information
- Memory pressure, swap, FPS if measured and visible stalls
- Unity and DXMT sizes before and after, snapshot status and error counts
- Reproduction steps, normal exit and return to DXMT

Do not attach raw logs, personal paths, account IDs, tokens, codes or sign-in URLs.

**ZIP SHA-256** `dfae02c5eb8dad888d278a582108f2b76336c7feb437008d21c87a777ec2229a`
