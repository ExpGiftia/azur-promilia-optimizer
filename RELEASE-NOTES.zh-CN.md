## v2.3.1

Windows x64 图形界面正式版。对照 `SHA256SUMS.txt` 校验 ZIP，完整解压到新目录，运行 `Optimizer.exe`。请保留旧版和还原记录。沿用项目原自签证书，Foxo 和 BAT 工具单独下载。

**Foxo v0.7.2** · 日文转简体中文 · [Windows x64 完整便携包](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [更新程序](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · **简体中文**

**[加入 Discord 社区](https://discord.gg/vSjsTCJsfH)**

### NVIDIA 显卡推荐设置

如果你使用 GeForce RTX 显卡，建议通过 **NVIDIA App** 提升画面流畅度和清晰度。打开「图形 → 程序设置」，选中游戏，向下滚动到「驱动程序设置」。

- 想让画面更流畅，可在支持的设备上开启 **NVIDIA AI 插帧（Smooth Motion）**。
- 如需调整超采样画质，可在 **DLSS 优设** 中选择合适的 **DLSS 超分辨率** 模式。

可用选项取决于显卡型号、驱动版本和游戏支持情况。这些设置无需安装 XXMI。

### 新手教程与游戏启动

国际服提供英语、日语和繁体中文界面。以下按钮名以英文版为例。

1. 首次启动时，选择「Quick start」（快速开始），点击两次「Next」（下一步），再点击「Finish」（完成）。教程只演示操作，不会更改设置。
2. 选择客户端，点击「Optimize & launch game」（优化并启动游戏）。日服请通过 Yostar 启动器进入游戏，游玩期间请保持启动器运行。
3. 进入游戏后，建议先将画质设为「极高」，帧率上限设为 120 FPS，并关闭垂直同步。如果帧率不稳定，可将上限降至 60 FPS。

首次使用时，如果中途退出优化工具，下次启动时会再次显示教程。完成后可通过「Options → Getting started」（设置 → 新手教程）重看。

### XXMI 便携版

完成新手教程后，点击主窗口顶部「Rescan」和「Options」之间的「XXMI」，再点击「Watch tutorial」（观看教程），即可打开 [B 站的 DLSS 5 视频教程](https://www.bilibili.com/video/BV1831JziE5U/)。

请以普通用户身份运行 `Optimizer.exe`，点击「Install / open XXMI」（部署并打开 XXMI）。首次使用时，工具会下载 [XXMI Launcher 2.5.0 便携版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，校验 ZIP 后解压。启动 XXMI 时，Windows 可能会请求管理员授权。之后点击同一按钮即可直接打开管理器。如果 XXMI 已在运行，请切换到原窗口。

如需离线安装，请在联网时点击「Release page」（发布页）下载 `XXMI-Launcher-Portable-v2.5.0.zip`，保留原文件名，将 ZIP 放到 `Optimizer.exe` 所在目录，无需解压。工具会优先使用这个文件。

视频中的 Nexus 和 ReShade 需另行下载。仅打开管理器不会自动启用 DLSS 5。

### 内存盘

退出游戏和启动器后再操作内存盘。创建、手动启动和登录重建前，工具会检查缓存路径。识别到已迁移的链接时，先将路径还原为当前用户 %TEMP% 下的普通目录，停用对应的旧迁移自愈任务，保留迁移盘原文件。遇到备份冲突或无法确认的链接时停止。

旧版已安装内存盘的用户，请先用旧版还原，再用新版重新创建，才能更新登录重建脚本。

### 本次测试

已检查教程入口、在线下载、离线包和文件校验。启动分支用模拟程序测试，尚未确认管理员授权后的 XXMI 窗口和实机游戏效果。

| 安装包 | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip) |
