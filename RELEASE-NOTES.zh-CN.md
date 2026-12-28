## v2.3.2 · Windows x64 / Mac ARM64

Windows 修订版 15 修复了在 Windows PowerShell 5.1 中通过 `Start-Process` 自检返回 87 的问题。`--self-check` 和 `--verify-package` 均可使用。已下载旧版的用户请重新下载 Windows 压缩包和三个校验文件。Mac Build 14 无需重新下载。

本次 Windows 与 Mac 合并发布。Windows 可选英文、日文或繁中包。请完整解压到新文件夹并保留文件原名。Windows 每次打开界面或执行后台任务前，都会核对清单中的 56 个文件。检查失败时，请重新解压官方原包。

Windows 版在启动时限内观察新启动的游戏进程，最长 2 秒。确认期间进程退出或等待启动超时，工具会尝试恢复本次更改的电源计划和 Game DVR 设置。确认完成后不持续监控游戏崩溃。

### Mac · JP · Build 14

启动时会核对签名清单和应用内资源。若检查失败，请从官方压缩包重新解压并替换整个应用。自检不涉及游戏和 XXMI。本次还修复了打开帧时间记录后 Yostar 可能无法启动的问题。 如果 macOS 日志隐藏了逐帧间隔，相应统计项会留空。

Mac 日服新增 Wine 修复副本和沿用现有修复容器两种方式，可选记录帧时间和缓存变化。标准 CrossOver 四组独立图形测试通过。Wine 修复模式只提供外部 MetalFX 预览。登录、进地图和实际帧率待确认。

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip)

## 2.3.2 · Wine 修复与测量

标准 CrossOver 路线仍有四种组合。日服创建进程后没有窗口时，可选「新建修复副本」。需要 /Applications 下的 CrossOver 26.3（26.3.0.39832）、macOS 14 以上、Apple 的 Python 3.9 以上和 [DXMT 0.81 原始压缩包](https://github.com/3Shain/dxmt/releases/tag/v0.81)。将 dxmt-v0.81.tar.gz 原样保存到下载文件夹。选原日服容器和 XXMI，检查路径再部署。应用从随附的 Wine 11 修复组件和本机依赖创建独立运行时，新容器以 -W13 结尾，使用 DXMT。修复模式只提供外部 MetalFX 预览。下方游戏内 DLSS 的说明仅适用于标准 CrossOver。

已有修复容器时可直接选择它并选「沿用修复容器」，保留原先的同步、DPI、帧率上限和登录数据。游戏会在所选容器里写入。回到 CrossOver 并选回原容器即可切回，先不要删除旧副本。新建副本不迁移登录数据。

启用「记录帧时间和缓存变化」后再联动。Metal HUD 会显示在画面上。正常退出后从「查看记录」打开最新会话。frames.csv 只收录与日服进程匹配的 Metal 呈现间隔。result.json 中 game_fps 和 p99_ms 为空表示没有可用数据。外部窗口的 preview-*.csv 将窗口更新和预览呈现分开，不能代表游戏帧率。

同一配置连续正常启动两次，比较上次退出到本次启动（previous_exit_to_start）和启动到退出（launch_to_exit）。分别记录 Unity .spcb 与共享 DXMT 数据库和 WAL。unchanged 表示指纹相同，metadata_only 表示仅元数据变化，content_changed 表示内容变化。保留文件不能证明实际命中或免编译。比较时固定版本和画质。采集不改缓存，计算指纹会增加读盘。

支持 Apple M 系列 Mac（ARM64），推荐 M4 及以上机型。当前独立图形测试使用 M4，游戏内表现仍待验证。

点右上角的地球图标，选择「简体中文」即可切换界面。选择「使用说明」可打开本文。

### Windows x64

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

| 安装包 | Windows x64 / Mac ARM64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip) |
| Mac ARM64 · JP | [Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) |
