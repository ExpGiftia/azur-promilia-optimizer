## v2.2.1

The official launcher starts the game even when compatibility mode is off. The optimizer leaves the launcher open and passes no arguments to the game.

> **Windows may show an untrusted publisher by default.** This release uses a self-signed certificate and does not change Windows trust settings. Verify the certificate before importing it manually. [Certificate instructions](docs/SIGNING.en.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## What changed

- With compatibility mode off, the optimizer opens the official launcher without arguments.
- If the official launcher cannot be found, the optimizer asks you to check the installation folder. Clicking launch while the game is running does not start a second copy.
- File Explorer and the optimizer window now show the same project icon.

## Quick start

Extract the ZIP for your language to a writable folder and open `Optimizer.exe`. To report a problem, expand the menu beside the activity log and export it. Include the server, steps and any error code. Review personal paths before sharing the log.

[User guide · v2.0.0](docs/GUI-v2.0.0.md)
