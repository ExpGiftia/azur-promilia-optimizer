> [!WARNING]
> **请重新下载 [v2.3.0 LTSC 的 ZIP 附件](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0)。已修复内存盘后台任务偶尔弹出 PowerShell 窗口的问题。**
>
> 版本号不变。请解压到新目录，运行新版 `Optimizer.exe`。已安装内存盘的用户，请先退出游戏和启动器，再选择「RAM disk → Start RAM disk」（内存盘 → 启动内存盘）一次，更新已有计划任务。

## v2.3.0 LTSC

> Windows x64 图形界面正式版。请用 `SHA256SUMS.txt` 核对 ZIP，解压至新目录后运行 `Optimizer.exe`。保留原版和还原记录。本次构建使用项目原自签证书。Windows 默认可能提示发行者不受信任。此版本不包含 Foxo 和 BAT 工具。

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · **简体中文**

**[加入 Discord 社区](https://discord.gg/vSjsTCJsfH)**

修复了台服能识别 `AzurPromilia_TC\AzurPromilia_TC_game` 下的游戏主程序，却找不到启动器的问题。工具会优先使用 `AzurPromilia_TC\launcher.exe`。如果找不到，会在包含 `launcher.exe` 的版本目录中选择版本号最高的一个。运行日志会记录启动器路径，找不到时显示 `launcher=<not found>`。遇到这个问题的用户请重新下载 v2.3.0 的 ZIP 包。

### 快速开始

国际服提供英语、日语和繁体中文界面。以下按钮名以英文版为例。

1. 首次启动时，选择「Quick start」（快速开始），点击两次「Next」（下一步），再点击「Finish」（完成）。教程只演示操作，不会更改设置。
2. 选择客户端，点击「Optimize & launch game」（优化并启动游戏）。日服请通过 Yostar 启动器进入游戏，游玩期间请保持启动器运行。
3. 进入游戏后，建议先将画质设为「极高」，帧率上限设为 120 FPS，并关闭垂直同步。如果帧率不稳定，可将上限降至 60 FPS。v2.3.0 的教程还建议关闭 DLSS 并选择 FSR。

首次使用时，如果中途退出优化工具，下次启动时会再次显示教程。完成后可通过「Options → Getting started」（设置 → 新手教程）重看。

**可选的高级教程**

如需了解画质调整、缓存迁移、内存盘设置、性能记录和还原步骤，可在教程首页选择「Advanced」（高级设置）。确认界面默认选中「Go back」（返回）。点击「Continue」（继续），等待 3 秒后点击「Are you sure?」，再等 3 秒，点击「Really sure?」即可进入。

### 内存盘

退出游戏和启动器后再操作内存盘。创建、手动启动和登录重建前，工具会检查缓存路径。识别到已迁移的链接时，先将路径还原为当前用户 %TEMP% 下的普通目录，停用对应的旧迁移自愈任务，保留迁移盘原文件。遇到备份冲突或无法确认的链接时停止。

旧版已安装内存盘的用户，请先用旧版还原，再用新版重新创建，才能更新登录重建脚本。

### 测试范围

启动流程使用模拟客户端测试。完整游戏和真实内存盘挂载仍待验证。此版本仅手动检查更新。

| 安装包 | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip) |

如已安装同版本的未签名包，请将签名包完整解压到新目录。

### 日服画面翻译

如需在游戏画面上显示日文的简体中文译文，请下载 [Foxo v0.7.1](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.1/Foxo-OCR-JP-win-x64-v0.7.1.zip)，解压后运行 `Foxo.exe`，选择游戏窗口。压缩包内含日文文字识别模型及日文与简体中文对照词表。
