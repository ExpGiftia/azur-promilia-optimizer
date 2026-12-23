# Mac support — status and test request

[English](MAC-SUPPORT.md) · [日本語](MAC-SUPPORT.ja.md) · [繁體中文](MAC-SUPPORT.zh-TW.md) · [简体中文](MAC-SUPPORT.zh-CN.md)

The Mac tool supports Apple M-series Macs. We recommend M4 or newer. See the [Mac v1.1.0 guide](../tools/mac-test-kit/README.en.md). All four standalone graphics tests passed on M4. Game sign-in and play remain unverified. [Requirements and test results](MAC-v1.1.0-mac.md)

## Previous Boot Camp and CrossOver tests

These early tests covered the Windows client and the Windows optimizer under Boot Camp. For the current Mac app, use the guide above.

## Short version

| Mac | Result |
|---|---|
| Apple Silicon (M1–M5), macOS + CrossOver / FineWine | **Blocked by ACE.** The anti-cheat refuses the ARM host with error `1-1811-0`: “the security system does not support the current processor architecture; use an x86 device.” |
| Apple Silicon, CrossOver with Rosetta 2 | Gets further (ACE sees x86-64). Earlier runs died in Rosetta’s signal handling (`rosetta error: unexpectedly need to EmulateForward on a synchronous exception`); with the third-party Endfield patch (tested 2026-12-05) the game starts and no `1-1811-0` appears, but it never presents a frame. **Not usable.** |
| Apple Silicon + Boot Camp | **Impossible.** Boot Camp does not exist on Apple Silicon. |
| **Intel Mac + Boot Camp Windows 10** | **Proposed Boot Camp test.** Native x86-64 Windows: no Rosetta, no Wine, no architecture check. |

**Update 2026-12-05.** The patched CrossOver runtime does pass the ACE architecture check: the game process starts, Unity initialises, the SDK reaches `SDK Init`, and no `1-1811-0` dialog appears. It then stays on a black screen for 20+ minutes with the process at 30–34 % CPU while the Vulkan instance is destroyed. No login screen. The configuration is unstable and is not recommended — see [the 2026-12-05 experiment](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0-mac/docs/MAC-WINE-2026-12-05.md) for the values involved, why they are suspect, and the risk of a ban.

## Issues observed in earlier Apple silicon tests

The PC client is an x86-64 Windows build protected by ACE (Anti-Cheat Expert). On Apple Silicon:

1. **Native ARM Wine (FineWine):** ACE reads the ARM64 host and refuses with `1-1811-0`. No graphics backend (DXMT, D3DMetal, MoltenVK) changes this.
2. **Wine under Rosetta 2 (CrossOver):** ACE accepts the x86-64 process, but Rosetta cannot deliver some faults the protector/ACE relies on. The observed failure is:
   ```
   rosetta error: unexpectedly need to EmulateForward on a synchronous exception
   x86_rip=... x86 instruction bytes: ... (function prologue)
   ```
   The patched CrossOver Wine used by the Endfield project fixes two known Rosetta bugs and the new `ACE-CORE` driver, but it is tested for one game only and is not a guaranteed fix for this client.
3. **The client also ships `ACE-BASE.sys` and `ACE-CORE*.sys`** (the JP build we inspected has `ACE-CORE 27.6.2606.411`). Those are kernel drivers; Wine needs explicit support for every export they call.

## Original Intel Mac test request

An **Intel Mac** that officially supports macOS 26 (Tahoe), the last macOS release for Intel:

- MacBook Pro 16-inch 2019 (Radeon Pro 5500M / 5600M)
- MacBook Pro 13-inch 2020, four Thunderbolt ports
- iMac 27-inch 2020 (Radeon Pro 5700 / 5700 XT)
- Mac Pro 2019

Please report:

1. Exact Mac model, CPU, GPU, VRAM, RAM.
2. macOS version and Boot Camp Windows build (`winver`).
3. GPU driver version (AMD / Boot Camp).
4. Whether the official launcher reaches the login screen, and the first error text if it does not.
5. Launcher log `AppData\logs\main.log` from the same session.
6. ACE versions and hashes from `C:\Program Files\AntiCheatExpert`.
7. A screenshot of the login screen (or the error dialog) with the system clock visible.

## Test procedure (summary)

1. Boot Camp Assistant → Windows 10 22H2 x64 ISO → **≥ 200 GB** partition.
2. Install Boot Camp drivers, then update the AMD GPU driver.
3. Turn **off** Core Isolation / Memory Integrity, Hyper-V, Virtual Machine Platform, WSL and Windows Sandbox.
4. Install the official client (or copy the existing ~80 GB install through an exFAT drive).
5. Run the launcher **as administrator**, allow the ACE driver/service prompts, click Start.
6. Capture evidence with [`bootcamp-capture.ps1`](bootcamp-capture.ps1):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\bootcamp-capture.ps1 -WatchMinutes 10 -Screenshot
   ```

## What this branch adds

- This status page and the test procedure.
- `bootcamp-capture.ps1`: a read-only Windows collector for system/GPU/driver/ACE/game-log evidence, with optional 5-second process samples and screenshots.

It does **not** modify the optimizer or the game. For the current Apple silicon tool, see the [Mac v1.1.0 guide](MAC-v1.1.0-mac.md).

## Reporting

Open an issue on this repository with the model, macOS/Windows versions, GPU driver, and the captured files. Remove personal paths from logs before attaching them.

## Scope and risk

This is compatibility testing on hardware the game vendor does not officially list. Running the client in an unsupported configuration may violate the game’s terms of service. No bypass of ACE is involved: the goal is stock Windows on stock hardware.
