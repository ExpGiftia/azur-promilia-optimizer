# Windows 2.3.0 · XXMI guide

In the top toolbar, choose **XXMI**. The [Windows video](https://www.bilibili.com/video/BV1831JziE5U/) and [official XXMI release](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) open separately. You can also run Optimizer.exe --xxmi-guide. The optimizer runs as a standard user. Select **Install / open XXMI** to prepare the portable manager. The original manager asks Windows for administrator approval. Review that system prompt yourself. The optimizer never answers it.

The package is pinned to 2.5.0. A local XXMI-Launcher-Portable-v2.5.0.zip beside Optimizer.exe takes precedence over the release download. The archive must match SHA-256 b519f223c8fa9493ecfae0661524d281d8086041d4413fcef0223dfb80d30493. New installations go to %LOCALAPPDATA%\ExpGiftia\XXMI-2.5.0. The helper checks the program hash on each launch. It leaves an existing installation in place on mismatch. A pending or malformed launch configuration stops the operation.

Launch the JP client separately from Yostar. If the game's own DLSS option is present, it can be selected in Graphics. Opening XXMI does not turn on neural rendering. The helper installs no Nexus, ReShade, game extensions or alternate graphics DLLs. It passes no game path. Check the rules for your game before using third-party tools.

## Local review

This is a local test build based on 2.3.0. No release signature or publisher approval is implied. The three language builds share the same implementation.

- Run python tools/test_xxmi_guide.py to check normal dispatch, duplicates, pending tasks, malformed configuration, cancellation and unexpected program contents using a stub launcher.
- Add --archive PATH for an official portable ZIP or --online for the GitHub release. Both exercise verification and extraction in a temporary directory. No real manager is launched by these tests.
- For live confirmation, open the manager from the guide and check that the manager window appears. If the system prompt ends without approval, leave this test unconfirmed. No game is required.

## Windows 日服

在工具栏点击 XXMI。可分别打开 B 站教程、官方发布页或部署并打开 XXMI。首次使用会校验便携包。启动 XXMI 需本人在 Windows 确认授权。日服通过官方 Yostar 启动器进入，管理器独立打开。工具不安装视频中的第三方注入组件。管理器启动、游戏内超分和 DLSS 5 神经渲染需要分别确认。
