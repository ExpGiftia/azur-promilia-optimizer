## v2.1.0

If the power plan or Game DVR cannot be changed, you can still launch the game. System setup requests elevation once. External helpers have bounded wait times.

> **Windows may show an untrusted publisher by default.** This release uses a self-signed certificate and does not change Windows trust settings. Verify the certificate before importing it manually. [Certificate instructions](docs/SIGNING.en.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## What changed

- Performance CSVs now include the selected game’s PID, memory usage and read activity alongside its installation drive’s read latency. You can record for up to eight hours. Unavailable readings are left blank.
- You can run maintenance in a second optimizer window while recording performance. Each recording gets a separate timestamped CSV.
- The GUI uses the official launcher by default. JP always keeps its launcher open in compatibility mode. Other supported servers each have their own toggle.
- Turning off compatibility mode shows a warning for players who launch through platforms such as TapTap or WeGame. After 15 seconds, you can confirm direct launch or cancel.
- **Translate screen** opens Foxo v0.2.0 and guides you through installation. The optimizer remembers the folder containing `Foxo.exe`.
- Optimization and restore identify each game by its executable path. The all-server tools recognize `AzurPromiliaTW.exe`.
- The Traditional Chinese scripts now display the cache monitoring instructions and sampling summaries in Traditional Chinese.

## Quick start

Extract the ZIP for your language to a writable folder and open `Optimizer.exe`. To report a problem, expand the menu beside the activity log and export it. Include the server, steps and any error code. Review personal paths before sharing the log.

[User guide · v2.0.0](docs/GUI-v2.0.0.md)
