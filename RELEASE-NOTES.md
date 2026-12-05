## v2.2.5

This release updates the international GUI and launcher detection.

> **Windows may show an untrusted publisher by default.** This release uses a self-signed certificate and does not change Windows trust settings. Verify the certificate before importing it manually. [Certificate instructions](docs/SIGNING.en.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md)

## What changed

- The international GUI supports English, Japanese and Traditional Chinese.
- The optimizer can locate the Japanese launcher when it is installed beside the game or when the installer left the installation path blank in Windows.
- If the official launcher requires administrator approval, Windows now shows the permission prompt. Cancelling returns you to the optimizer. Direct launch can still detect a Japanese installation that contains only the game.
- The launch scripts now also look for NexonLauncher.exe beside the selected Korean game executable.

## Quick start

Extract the ZIP for your language to a writable folder and open `Optimizer.exe`. To report a problem, expand the menu beside the activity log and export it. Include the server, steps and any error code. Review personal paths before sharing the log.

[User guide · v2.0.0](docs/GUI-v2.0.0.md)
