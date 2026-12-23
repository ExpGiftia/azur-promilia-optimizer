# XXMI · Windows 使用说明 · v2.3.1

[English](WINDOWS-XXMI.md) · [日本語](WINDOWS-XXMI.ja.md) · [繁體中文](WINDOWS-XXMI.zh-TW.md) · **简体中文**

完成新手教程后，点击主窗口顶部「Rescan」和「Options」之间的「XXMI」，再点击「Watch tutorial」（观看教程），即可打开 [B 站的 DLSS 5 视频教程](https://www.bilibili.com/video/BV1831JziE5U/)。

请以普通用户身份运行 `Optimizer.exe`，点击「Install / open XXMI」（部署并打开 XXMI）。首次使用时，工具会下载 [XXMI Launcher 2.5.0 便携版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，校验 ZIP 后解压。启动 XXMI 时，Windows 可能会请求管理员授权。之后点击同一按钮即可直接打开管理器。如果 XXMI 已在运行，请切换到原窗口。

如需离线安装，请在联网时点击「Release page」（发布页）下载 `XXMI-Launcher-Portable-v2.5.0.zip`，保留原文件名，将 ZIP 放到 `Optimizer.exe` 所在目录，无需解压。工具会优先使用这个文件。

视频中的 Nexus 和 ReShade 需另行下载。仅打开管理器不会自动启用 DLSS 5。

日服请通过 Yostar 启动器进入游戏，游玩期间请保持启动器运行。

解压目录 `%LOCALAPPDATA%\ExpGiftia\XXMI-2.5.0`

[XXMI Launcher 2.5.0 ZIP](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) · SHA-256

`b519f223c8fa9493ecfae0661524d281d8086041d4413fcef0223dfb80d30493`

### NVIDIA 显卡推荐设置

如果你使用 GeForce RTX 显卡，建议通过 **NVIDIA App** 提升画面流畅度和清晰度。打开「图形 → 程序设置」，选中游戏，向下滚动到「驱动程序设置」。

- 想让画面更流畅，可在支持的设备上开启 **NVIDIA AI 插帧（Smooth Motion）**。
- 如需调整超采样画质，可在 **DLSS 优设** 中选择合适的 **DLSS 超分辨率** 模式。

可用选项取决于显卡型号、驱动版本和游戏支持情况。这些设置无需安装 XXMI。

### 本次测试

已检查教程入口、在线下载、离线包和文件校验。启动分支用模拟程序测试，尚未确认管理员授权后的 XXMI 窗口和实机游戏效果。
