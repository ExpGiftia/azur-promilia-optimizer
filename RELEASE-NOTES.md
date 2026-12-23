## Azur Promilia JP · Mac v1.1.0

[Azur Promilia JP · Mac v1.1.0](docs/MAC-v1.1.0-mac.md) · [Download for Mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) · [Windows on the main branch](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/main/RELEASE-NOTES.md)

> The Mac tool supports Apple M-series Macs. We recommend M4 or newer. See the [Mac v1.1.0 guide](tools/mac-test-kit/README.en.md). All four standalone graphics tests passed on M4. Game sign-in and play remain unverified. [Requirements and test results](docs/MAC-v1.1.0-mac.md)

<details><summary>Archived Windows v2.2.3 documentation</summary>

## v2.2.3

This release fixes cases where the optimizer could find the Japanese game but could not find or start its official launcher.

> **Windows may show an untrusted publisher by default.** This release uses a self-signed certificate and does not change Windows trust settings. Verify the certificate before importing it manually. [Certificate instructions](docs/SIGNING.en.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## What changed

- The optimizer can locate the Japanese launcher when it is installed beside the game or when the installer left the installation path blank in Windows.
- If the official launcher requires administrator approval, Windows now shows the permission prompt. Cancelling returns you to the optimizer. Direct launch can still detect a Japanese installation that contains only the game.
- The launch scripts now also look for NexonLauncher.exe beside the selected Korean game executable.

## Quick start

Extract the ZIP for your language to a writable folder and open `Optimizer.exe`. To report a problem, expand the menu beside the activity log and export it. Include the server, steps and any error code. Review personal paths before sharing the log.

[User guide · v2.0.0](docs/GUI-v2.0.0.md)

</details>
