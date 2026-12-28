<div align="center">

<img src="docs/assets/project-logo.png" width="144" height="144" alt="Azur Promilia Optimizer" />

<a href="https://discord.gg/vSjsTCJsfH"><img src="https://img.shields.io/badge/%E5%8A%A0%E5%85%A5%20Discord-5865F2?style=for-the-badge&amp;logo=discord&amp;logoColor=white" alt="加入 Discord" /></a>

# Azur Promilia PC 优化工具（国际服：日服 / 韩服 / 台服）

在 Windows 上调整游戏启动设置、管理着色器缓存，并记录 CPU、内存和显卡占用，排查游戏卡顿。

<a href="https://github.com/ExpGiftia/azur-promilia-optimizer/releases/latest">下载 Windows v2.3.2</a> · <a href="docs/MAC-v2.3.2.zh-CN.md">Mac v2.3.2 指南</a> · <a href="#快速开始">快速开始</a> · <a href="#版本记录">版本记录</a>

<strong>简体中文</strong> · <a href="./README.zh-TW.md" lang="zh-TW">繁體中文</a> · <a href="./README.md" lang="en">English</a> · <a href="./README.ja.md" lang="ja">日本語</a>

<a href="./LICENSE-PolyForm-Noncommercial-1.0.0.md">代码 · PolyForm Noncommercial 1.0.0</a> &nbsp;|&nbsp; <a href="./LICENSE">文档 · CC BY-SA 4.0</a>

</div>

## [Windows x64 v2.3.2 · 正式版](./RELEASE-NOTES.zh-CN.md) · [GitHub](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt)

[English ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) · [日本語 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) · [繁體中文 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip)

单独下载 Foxo v0.7.2 · [完整便携包](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [更新程序](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

将 ZIP 完整解压到可写入的目录，运行 `Optimizer.exe`。Windows 压缩包仅含 Windows 图形界面，Foxo 和 BAT 工具需单独下载。

### NVIDIA 显卡推荐设置

如果你使用 GeForce RTX 显卡，建议通过 **NVIDIA App** 提升画面流畅度和清晰度。打开「图形 → 程序设置」，选中游戏，向下滚动到「驱动程序设置」。

- 想让画面更流畅，可在支持的设备上开启 **NVIDIA AI 插帧（Smooth Motion）**。
- 如需调整超采样画质，可在 **DLSS 优设** 中选择合适的 **DLSS 超分辨率** 模式。

可用选项取决于显卡型号、驱动版本和游戏支持情况。这些设置无需安装 XXMI。

## 快速开始

国际服提供英语、日语和繁体中文界面。以下按钮名以英文版为例。

1. 首次启动时，选择「Quick start」（快速开始），点击两次「Next」（下一步），再点击「Finish」（完成）。教程只演示操作，不会更改设置。
2. 选择客户端，点击「Optimize & launch game」（优化并启动游戏）。日服请通过 Yostar 启动器进入游戏，游玩期间请保持启动器运行。
3. 进入游戏后，建议先将画质设为「极高」，帧率上限设为 120 FPS，并关闭垂直同步。如果帧率不稳定，可将上限降至 60 FPS。

首次使用时，如果中途退出优化工具，下次启动时会再次显示教程。完成后可通过「Options → Getting started」（设置 → 新手教程）重看。

**可选的高级教程**

如需了解画质调整、缓存迁移、内存盘设置、性能记录和还原步骤，可在教程首页选择「Advanced」（高级设置）。确认界面默认选中「Go back」（返回）。点击「Continue」（继续），等待 3 秒后点击「Are you sure?」，再等 3 秒，点击「Really sure?」即可进入。

### XXMI 便携版

完成新手教程后，点击主窗口顶部「Rescan」和「Options」之间的「XXMI」，再点击「Watch tutorial」（观看教程），即可打开 [B 站的 DLSS 5 视频教程](https://www.bilibili.com/video/BV1831JziE5U/)。

请以普通用户身份运行 `Optimizer.exe`，点击「Install / open XXMI」（部署并打开 XXMI）。首次使用时，工具会下载 [XXMI Launcher 2.5.0 便携版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，校验 ZIP 后解压。启动 XXMI 时，Windows 可能会请求管理员授权。之后点击同一按钮即可直接打开管理器。如果 XXMI 已在运行，请切换到原窗口。

如需离线安装，请在联网时点击「Release page」（发布页）下载 `XXMI-Launcher-Portable-v2.5.0.zip`，保留原文件名，将 ZIP 放到 `Optimizer.exe` 所在目录，无需解压。工具会优先使用这个文件。

视频中的 Nexus 和 ReShade 需另行下载。仅打开管理器不会自动启用 DLSS 5。

### 游戏设置

建议将材质设为「极高」，模型设为「高」或以上，并关闭体积雾。如果游戏内不限制帧率，可在显卡驱动中按显示器刷新率设置上限，例如 144 Hz 对应 144 FPS。FSR 可将 1280 × 720 的画面重建到 1920 × 1080，实际渲染分辨率取决于所选档位。

### 内存盘

退出游戏和启动器后再操作内存盘。创建、手动启动和登录重建前，工具会检查缓存路径。识别到已迁移的链接时，先将路径还原为当前用户 %TEMP% 下的普通目录，停用对应的旧迁移自愈任务，保留迁移盘原文件。遇到备份冲突或无法确认的链接时停止。

旧版已安装内存盘的用户，请先用旧版还原，再用新版重新创建，才能更新登录重建脚本。

## [Mac 版 v2.3.2 · 日服专用](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2)

Mac 日服新增 Wine 修复副本和沿用现有修复容器两种方式，可选记录帧时间和缓存变化。标准 CrossOver 四组独立图形测试通过。Wine 修复模式只提供外部 MetalFX 预览。登录、进地图和实际帧率待确认。


[ARM64 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt) · [安装条件与测试结果](docs/MAC-v2.3.2.zh-CN.md) · [使用说明](tools/mac-test-kit/使用说明.md) · [源码与测试](tools/mac-test-kit/) · [历次测试记录](docs/MAC-SUPPORT.zh-CN.md)

这款独立工具可在 Apple M 系列 Mac 上通过 CrossOver 创建日服游戏环境的副本，支持切换 DXMT 和 D3DMetal，也可使用 MetalFX 外部预览。请先准备 macOS 13 或更高版本、Rosetta 2、CrossOver 和日服客户端。外部预览需要 macOS 15.2 或更高版本。

M4 已通过四组独立图形测试。游戏登录、实际游玩和游戏内帧率仍待验证。

<details>
<summary>旧版 · Windows x64 v2.2.7 · 单独版和 Foxo 完整包</summary>

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| 界面语言 | 仅优化器 | 完整包 · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

任选一个 ZIP 解压到新目录，运行 `Optimizer.exe`。完整包内含 Foxo v0.6.2，支持日文转简体中文。点击「屏幕翻译」或运行 `Foxo/Foxo.exe` 即可使用。两种包均不含 BAT 脚本。

单独下载 Foxo v0.6.2 · [完整便携包](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [更新程序](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)

</details>

## Windows 图形界面使用说明

国际服仅提供英语、日语和繁体中文安装包。简体中文只作为文档语言提供。更新通过 GitHub Releases 获取。

**项目介绍视频 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows 默认仍会显示发行者不受信任。** 这是自签证书的信任限制。工具不会修改 Windows 的证书信任设置。
>
> 如果要让当前 Windows 用户信任此签名，请先核对证书 SHA-256，再按需手动导入。 [自签名证书核验与信任](docs/SIGNING.cn.md)

点击客户端卡片切换安装位置，在“设置”里调整语言和记录时长。清理只处理当前着色器缓存目录里的 `.spcb` 文件，保留 RAM 缓存备份。

在「设置 → 软件更新」可以检查最新版本，也可以选择 GitHub Releases 打开下载页。

界面、菜单、弹窗和日志内嵌思源黑体。正文为 400，强调文字为 600，标题为 700。字体可免费商用，无需安装。 [字体许可证](LICENSE-Source-Han-Sans.txt)

主界面左侧是「优化并启动游戏」，选好客户端后即可启动，右侧可以预览或清理缓存。在兼容模式下选择日服后会锁定「保留启动器」。界面优先使用 GPU 绘制，显卡不可用或渲染中断时会自动切换为软件渲染。运行日志会显示实际使用的显卡或回退错误码。

在「运行日志」右上角点击小箭头，选择「导出日志」。资源管理器会打开保存目录。操作失败时也会自动保存日志。提交 GitHub Issue 时，请写明服务器、复现步骤、预期和实际结果，检查日志里的个人路径后再附上文件。

默认开启兼容模式，点击「优化并启动游戏」会打开官方启动器。关闭后，优化器会将 `-start=azurpromilia_launcher` 传给所选区服的游戏主程序，直接启动游戏。 直启时「保留启动器」开关不可用。需要更新、登录或直启失败时，请重新开启兼容模式。 兼容模式下，台服和韩服可分别切换「保留启动器」，本次运行期间会记住各区服的选择。日服固定保留启动器，开关显示为开启且锁定，避免游戏随启动器退出。

关闭兼容模式时会显示确认提示。等待 15 秒后可以确认或取消。

## 版本记录

<details>
<summary>Windows 版本（从新到旧） · v2.3.2</summary>

| 版本 | 类型 | 主要改动 |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Windows x64 | Windows 与 Mac 同版发布，保留原有功能 |
| [v2.3.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.1) | GUI 正式版 | 新增 XXMI 教程和管理器入口，补充 GeForce RTX 显卡的 NVIDIA App 设置建议 |
| [v2.3.0 LTSC](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0) | GUI 正式版 | 修复台服启动器识别和内存盘后台窗口闪现问题 |
| [v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) | GUI 正式版 | 优化失败时还原设置，另提供 Foxo 完整包 |
| [v2.2.7-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7-beta.1) | GUI 测试版 | 测试优化失败后的还原和启动确认 |
| [v2.2.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.6) | GUI 正式版 | 新增内存盘操作，整合缓存管理功能 |
| [v2.2.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.5) | GUI 正式版 | 调整界面语言选项和日服启动器识别 |
| [v2.2.3](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.3) | GUI 正式版 | 修复日服启动器的查找和启动问题 |
| [v2.2.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.2) | GUI 正式版 | 可选直接启动或使用官方启动器 |
| [v2.2.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.1) | GUI 正式版 | 两种模式均使用官方启动器 |
| [v2.2.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.0) | GUI 正式版 | 可手动检查 GitHub 上的更新 |
| [v2.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.1.0) | GUI 正式版 | 系统设置修改失败时仍可继续启动 |
| [v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0) | GUI 正式版 | 性能 CSV 新增进程和磁盘数据 · [使用说明 · v2.0.0](docs/GUI-v2.0.0.zh-CN.md) |
| [v2.0.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0-beta.1) | GUI 测试版 | 直接启动和兼容模式 |
| [v1.3.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.3.0-beta.1) | GUI 测试版 | 独立启动按钮，日服固定保留启动器 |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI 测试版 | 统一程序和日志中的版本号 |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI 测试版 | 统一弹窗样式，可直接打开日志文件夹 |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI 测试版 | 原生 Windows 界面和日志导出 |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | 脚本正式版 | 启动日服时可联动 Foxo 翻译 |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | 脚本正式版 | 启动前检查和 Game DVR 设置验证 |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | 脚本正式版 | 日语菜单和独立性能监控工具 |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | 脚本正式版 | 清理和迁移缓存、调整性能 |

</details>

<details>
<summary>Mac 版本和历次测试（从新到旧） · v2.3.2</summary>

| 版本 | 类型 | 主要改动 |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Mac ARM64 | 日服 Wine 修复、帧时间与缓存对照 |
| [v1.1.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) | Apple 芯片 Mac 日服工具 | [支持四语界面、DXMT 与 D3DMetal 切换和 MetalFX 外部预览](docs/MAC-v1.1.0-mac.zh-CN.md) |
| [v1.0.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0-mac) | 日服测试工具 | 日服测试工具和四语安装指南 |
| [v2.3.0-mac-beta.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.7) | Mac 测试版 | 用 SwiftUI 整合部署、报告和移除功能 |
| [v2.3.0-mac-beta.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.6) | Mac 测试版 | DXMT 缓存备份和容量报告 |
| [v2.3.0-mac-beta.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.5) | Mac 测试版 | 在 Apple 芯片 Mac 上测试日服登录界面 |
| [v2.3.0-mac-beta.4](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.4) | Mac 测试版 | Intel Mac 的 Boot Camp 只读诊断工具 |
| [v2.3.0-mac-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.2) | Mac 测试版 | 测试 Apple 芯片的处理器兼容性 |
| [v2.3.0-mac-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.1) | Mac 测试版 | Intel Mac 的 Boot Camp 测试计划 |

</details>

**[正式版脚本 v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0)** · 完整解压后，双击 `Start-Optimized.bat`，在工具列表中输入 **1** 进入模式菜单。清理或优化完成后会回到该菜单，输入 **0** 可返回工具列表。

## 缓存占用和游戏卡顿

这款工具可以帮助处理《蓝色星原：旅谣》PC 版的两个常见问题。

1. **着色器缓存占用空间**　游戏启动时可能向 `%TEMP%` 写入约 **450 MB** 的 `ShaderProgramCodeCache`。游戏按缓存容量清理，旧文件仍可能保留。可以用工具检查、清理或迁移缓存。
   - 参考视频：[你的C盘正在被蓝色星原无限塞屎（Bilibili）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **卡顿**可能与处理器、显卡、内存或后台程序有关。建议每次只改一项设置，在同一场景对比运行记录。
   - 参考视频：[技术分析：性能问题究竟因何而起？](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[为什么关掉游戏启动器，游戏能够变流畅？](https://www.bilibili.com/video/BV1js11zXEBd)

## 用 Foxo 进行屏幕翻译

点击「屏幕翻译」即可打开 Foxo，将游戏画面中的日文翻译成简体中文。

1. 下载 [Foxo v0.7.2 便携包](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip)，解压到可写入的目录。已安装 Foxo 可跳过这一步。
2. 便携版已包含日中词库和两款日文 OCR 模型。
3. 点击「屏幕翻译」。首次提示安装时，点「选择目录并启动」，选中包含 `Foxo.exe` 的目录。以后点击按钮即可直接启动。移动程序后，可在「设置」里的「Foxo 安装与位置」重新选择。

在 Foxo 中点击「应用窗口翻译」，再选择游戏窗口。默认情况下，词库未命中的识别文字会发送给 MyMemory。

BAT 选项 5 使用 Foxo 源码环境，安装步骤见 [v1.1.0 指南](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0/README.zh-CN.md)。请以普通用户身份打开 BAT，优化步骤会单独请求 UAC。

### Foxo 常见问题

**应该下载哪个包？**

请选择对应语言的 v2.3.2 ZIP。需要翻译时，另行下载 Foxo。旧版 v2.2.7 的完整包（Full）内含 Foxo v0.6.2。

**点击「屏幕翻译」没有反应，或打开了旧版怎么办？**

先运行 Foxo 目录中的 `Foxo.exe`。如果能启动，在「设置 → Foxo 安装与位置」重新选择该目录。文件缺失时，核对 ZIP 的 SHA-256，再完整解压到新目录。

**如何单独更新 Foxo？**

可在 Foxo 设置中检查软件更新。手动更新时，先退出 Foxo，再用 [v0.7.2 更新程序](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe) 替换 `Foxo.exe`，保留配置、词库和模型。

**模型加载失败或识别不到文字怎么办？**

确认 `Foxo.exe` 同级的 `models/ocr/` 中有模型文件。缺失时重新解压 Foxo 便携包。若模型已加载，请重新选择游戏窗口，用清晰的日文菜单测试，并在 Foxo「设置 → 性能」切换两款日文模型对比。

**为什么国际服没有简中包？**

国际服只提供英文、日文和繁中界面。简中是文档语言，选择优化器语言不会改变 Foxo 的日文转简体中文功能。

## 服务器覆盖范围（2026-11-30 核查）

| 服务器 | 代理商 | 客户端文件 | 缓存目录（自动检测） | 覆盖状态 |
|---|---|---|---|---|
| 日服 | Yostar | `AzurPromiliaJP.exe` / `AZUPRO_JP_Gamelauncher.exe` | `%TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache` | ✅ 已在真实日服安装上实测 |
| 台服 | JIMI | `AzurPromilia*.exe` / `launcher*.exe` | `%TEMP%\manju\AzurPromilia\...` 或 `%TEMP%\manjuu\...` — **两种目录写法都会处理** | ✅ 社区反馈（PTT/巴哈姆特/NGA），两种变体均已覆盖 |
| 韩服 | Nexon | `AzurPromilia*.exe`（通过官网 GAME START 流程安装） | 官方未公开确切目录名 — **自动发现**：`%TEMP%\nexon\` 下任何 `AzurPromilia*` 目录也会被处理 | ⚠️ **尚未在真实韩服客户端上实测**。如行为不同，请在 issue 中反馈 |
| 全球/英文服 | 未定 | 未定 | 未定 | ⏳ 尚未发布（预计 2027），发布后再验证 |

> 中国大陆国服（简体「蓝色星原：旅谣」）已尽可能**排除在外**。支持国服的中文版工具在姊妹项目 `蓝色星原一键优化` 中。

## 安全性（重要）

游戏内置内核级反作弊 **腾讯 ACE**。本工具集只做**系统级、可回滚**的操作：

- 切换电源计划（高性能）
- 兼容模式下，游戏主窗口就绪后关闭已确认的启动器，日服启动器保持运行
- 调整游戏进程优先级（Windows 标准 API）
- 将当前用户的 Game DVR 捕获设置设为关闭，并在写入后读取确认
- 添加 Windows Defender 排除项（避免实时扫描拖慢每次 450 MB 的缓存重写）
- 删除 / 迁移着色器缓存目录（游戏会自行重建）

**本工具不注入代码，也不修改游戏文件、内存、网络封包或存档。** 为避免触发腾讯 ACE，请勿在运行《蓝色星原：旅谣》的电脑上使用 **OptiScaler**、**ReShade** 等注入类工具。

## 目录结构 · BAT

```text
Start-Optimized.bat
Restore-Performance.bat
Performance-Monitor.bat
tools/
docs/
```

## BAT 工具快速开始

**首次使用（推荐顺序）：**

```powershell
# 1) 把缓存目录搬到别的盘（推荐；提示时直接回车用建议的盘）
.\Start-Optimized.bat Move-Cache-to-Other-Drive

# 2) 安装「登录自愈」：清理软件误删联接后，下次登录自动恢复
.\Start-Optimized.bat Login-Healer -Install

# 3) 一次性系统设置（会弹出 UAC）
.\Start-Optimized.bat System-Setup

# 4) 以后每次玩游戏：
.\Start-Optimized.bat
```

## Start-Optimized 菜单

```
[1] 仅清理缓存（不优化、不启动游戏）
[3] 优化 + 启动游戏（不清理）
[4] 仅应用优化（切电源计划，不启动游戏）
[5] 启动日服并运行 Foxo（源码安装）
[6] 切换兼容模式
[0] 退出
```

模式 3 会应用性能设置并启动游戏，默认游戏进程优先级为「高」。

若检测到多个客户端，工具会启动检测结果中的第一个。也可以带参数直接执行：

```powershell
.\Start-Optimized.bat -Mode 1 -DryRun  # 只预览清理量
.\Start-Optimized.bat -DetectOnly      # 只打印检测结果
```

| 参数 | 说明 |
|---|---|
| `-Mode 1/3/4/5/0` | 跳过菜单直接执行对应模式 |
| `-DryRun` | 清理只预览、不删除 |
| `-WaitSeconds N` | 等待游戏进程出现的最长秒数（默认 180） |
| `-Priority High/AboveNormal/Normal` | 游戏进程优先级（默认 High） |
| `-ServerKey` | 指定 JP、TW 或 KR |
| `-CompatibilityMode` | 使用官方启动器，仅本次运行生效 |
| `-KeepLauncher` | 仅在兼容模式下保留启动器 |
| `-ShutdownWsl` | 顺带关闭 WSL2 释放内存 |

兼容模式下，一键启动和独立性能优化都会保留日服启动器。实测关闭启动器时，游戏也随之退出。其他服务器如果也要保留启动器，可以指定 `-KeepLauncher`。

启动前会检查检测到的客户端和启动文件。在兼容模式下，会分别显示启动器和游戏进程的状态。启动失败时，请根据警告处理，再返回模式菜单重试。Game DVR 的读取检查确认的是当前用户的注册表值，无法确认正在进行的录制是否已经停止。

## 独立清理脚本

只想单独清理缓存（不动性能设置、不启动游戏）：

```powershell
.\Start-Optimized.bat Clean-Cache          # 清理
.\Start-Optimized.bat Clean-Cache -DryRun  # 预览
```

它会**自动检测**：缓存目录（日服 `%TEMP%\YostarJP`、台服 `%TEMP%\manju` / `%TEMP%\manjuu`、韩服 `%TEMP%\nexon\AzurPromilia*`）、游戏/启动器是否在运行、以及已安装客户端位置（注册表 + 磁盘扫描，仅供显示）。**没有任何写死的路径。** 删除缓存是安全的：游戏会重新生成，不影响账号和存档。若缓存已迁移到别的盘（是目录联接），清理只清空内容、**保留联接**。

## 各脚本一览

游戏运行时双击 `Performance-Monitor.bat`，默认采样 5 分钟，CSV 写入工具所在目录。

| 脚本 | 用途 | 何时运行 |
|---|---|---|
| Start-Optimized | 优化并启动游戏 | 每次玩游戏 |
| Clean-Cache | 只清缓存 | 需要腾空间时 |
| Optimize-Performance | 只做优化（不启动游戏） | 游戏已在运行 / 已手动启动时 |
| Restore-Performance | 还原电源计划与优先级 | 玩完之后 |
| System-Setup | Defender 排除 + 关 Game DVR | 一次性（管理员） |
| Performance-Diagnostics | 采样 CPU/内存/GPU | 卡顿排查时 |
| Cache-Monitor | 统计每次启动的写入量 | 想量化问题时 |
| Move-Cache-to-Other-Drive | 缓存搬到别的盘 | 一次性 / 联接丢失后 |
| Login-Healer | 登录自动重建联接 | 一次性安装 |

## 游戏内设置建议（最重要）

- 如果开 DLSS 后出现掉帧，试试 FSR 或原生分辨率搭配 TAA。每次只改一项，方便对比。
- 关闭自适应/动态分辨率；
- 帧率上限锁到显示器刷新率；游戏内垂直同步关掉、改用驱动/G-Sync；
- 越玩越卡 = 内存泄漏，**整个游戏大退重进**最有效。

## 系统要求

- Windows 10 / 11（64 位）
- Windows PowerShell 5.1（系统自带）
- 脚本为 **UTF-8 with BOM** 编码，PowerShell 5.1 直接运行不会乱码
- **Windows 11 说明**：完全支持。现代待机（S0）笔记本可能没有「高性能」电源计划——脚本会自动改用「卓越性能」或创建该计划（需管理员）；若仍失败，请到 设置 > 系统 > 电源 把电源模式设为「最佳性能」。
- 模式 3 和等待游戏的独立性能优化会按需请求管理员权限。仅清理、仅查看检测结果和仅切换电源计划不会主动提权。

## 还原性能设置和缓存位置

退出游戏和启动器后，双击 `Restore-Performance.bat`。

- **1** 全部还原（默认）
- **2** 仅还原性能设置
- **3** 仅恢复缓存位置
- **0** 退出

恢复缓存位置时，核对列出的目录联接和登录自愈任务，再输入 `YES`。迁移盘上的已有缓存文件会保留。

## 常见问题

**Q：会不会封号？**

本工具只执行上文列出的系统级操作。账号处罚由游戏运营方判断，详见「安全性」。

**Q：支持哪些服务器？**

日服（Yostar）、台服（JIMI）、韩服（Nexon）。全球/英文服预计 2027 年推出，若它的缓存目录不同，欢迎贡献修改（见 `tools/lib/Azur-Tools.psm1` 的 `Get-AzurCachePaths`）。

**Q：清缓存会不会让加载变慢？**

不会——这游戏每次启动本来就会重写整份缓存（这就是那个 bug）。想保留缓存就用菜单模式 3。

**Q：检测不到我的客户端？**

检测会扫描注册表卸载信息和各固定磁盘的 `YostarGames`、`AzurPromilia`、`Nexon` 文件夹。特殊安装位置请先手动启动游戏，再运行 `.\Start-Optimized.bat Optimize-Performance` 补做优化。

**Q：缓存又出现在 C 盘了？**

多半是清理软件删掉了目录联接。再运行一次 `.\Start-Optimized.bat Move-Cache-to-Other-Drive`，或安装 `Login-Healer -Install` 让系统在登录时自动修复。

**Q：如何全部还原？**

如需移除系统设置添加的 Defender 排除项，请以管理员身份运行 `.\Start-Optimized.bat System-Setup -Remove`。

**Q：如何核对脚本签名？**

PowerShell 脚本和模块带有自签名 Authenticode 签名。Windows 默认不信任该发行者。发布包内含公开证书 [AzurPromilia-CodeSigning.cer](AzurPromilia-CodeSigning.cer) 和 `SHA256SUMS.txt`，用于核对 BAT 入口与其他包内文件。

## 来源

- 视频：[BV1C714zyEs7](https://www.bilibili.com/video/BV1C714zyEs7/)、[BV1xv1Nz9Ewf](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[BV1js11zXEBd](https://www.bilibili.com/video/BV1js11zXEBd)
- [PTT：SSD 疯狂读写问题](https://pttweb.tw/C_Chat/M.1795713708.A.86D)（台服 `%TEMP%\manju\AzurPromilia`、日服 `%TEMP%\YostarJP\AzurPromiliaJP`）
- [PTT 回帖：日服/台服目录差异](https://pttweb.tw/C_Chat/M.1795714607.A.276)
- [AAYYY：PC 掉帧卡顿怎么办（台服 manjuu 文件夹膨胀）](https://www.aayyy.net/藍色星原-旅謠/藍色星原-旅謠-pc-掉幀卡頓怎麼辦-配置需求-ssd-讀寫與常見問題排查一次看/)
- [NGA：非国服每次启动重生成着色器缓存](https://ngabbs.com/read.php?tid=47993201)
- [NGA：所有 PC 端玩家注意，检查 C 盘](https://ngabbs.com/read.php?tid=47997774)
- [TapTap：磁盘杀手 bug](https://www.taptap.cn/moment/875401334814149512)
- [MMORPGBR：全球版预计 2027；发行商 Yostar(日)/Nexon(韩)/JIMI(台)/Manjuu(中)](https://mmorpgbr.com.br/azur-promilia-ganha-data-de-lancamento-para-novembro-mas-versao-global-ficara-para-2027/)
- [Gameple：韩服预下载说明](https://www.gameple.co.kr/news/articleView.html?idxno=217064)

## 许可证

双许可：**代码**（`.ps1` / `.psm1` / `.bat`）按 [PolyForm Noncommercial License 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md) 授权；**文档**按 [CC BY-SA 4.0](LICENSE) 授权。
