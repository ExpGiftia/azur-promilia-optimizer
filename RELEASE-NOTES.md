> **Windows may show an untrusted publisher by default.** This release uses a self-signed certificate and does not change Windows trust settings. Verify the certificate before importing it manually. [Certificate instructions](docs/SIGNING.en.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## What changed

- Mode **5** in the launch menu starts the JP client with Foxo. The game launcher stays open. Foxo checks and starts under your standard user account. Before starting it again, the script checks the selected Python environment in the current session.
- With duplicate JP installation records, the optimizer prefers one that includes both executables. With only the launcher available, it waits for `AzurPromiliaJP`. The elevated worker keeps the selected installation and interface language. The TW drive scan also handles known mainland installations correctly.
- Cleanup removes only active `.spcb` shader files and preserves RAM-cache backups, crash logs and junctions. Migration checks for name collisions and attempts to restore moved files if a step fails.

Extract one complete archive for your language. For screen translation, install Foxo separately and bind the JP game window in Foxo. [Setup and usage](README.md)

The JP launch flow was tested with isolated processes. In-game OCR accuracy, click-through and latency still need live testing.
