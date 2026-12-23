# 蓝色星原 · 日服 Mac v1.1.0

[日本語](MAC-v1.1.0-mac.ja.md) · [简体中文](MAC-v1.1.0-mac.zh-CN.md) · [繁體中文](MAC-v1.1.0-mac.zh-TW.md) · [English](MAC-v1.1.0-mac.md)

**Mac 版 · Build 12**

支持 Apple M 系列 Mac（ARM64），推荐 M4 及以上机型。当前独立图形测试使用 M4，游戏内表现仍待验证。

## 这版怎么用

- 右上角「语言」可以选简体中文、繁體中文、日本語或 English。「使用说明」会跟着切换，点这里也能看[中文说明](../tools/mac-test-kit/使用说明.md)。
- 日服用 Direct3D 11 时，先在「日服联动」里选 **DXMT 和「游戏内 DLSS 超分」**。图形后端和超分路线可以分别选。需要 Direct3D 12 时改用 D3DMetal。
- 点「启动日服和 XXMI」后，Yostar 官方启动器和 XXMI 管理器会分别打开。游戏还是从 Yostar 手动开始。XXMI 使用单独的容器，调整了启动时的字体初始化。

## 安装和设置

需要 macOS 13 或更高版本、Rosetta、CrossOver 和已有的日服容器。外部预览需要 macOS 15.2 或更高版本。安装包不含游戏、官方启动器、CrossOver 或 XXMI。

1. 核对 `Azur-Promilia-JP-v1.1.0-mac-arm64.zip` 的 SHA-256 后解压。应用使用本地临时签名，未经 Apple 公证。
2. 暂停更新，正常退出游戏和启动器。在日服容器外解压 [XXMI Launcher 2.5.0 便携版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，在「XXMI 管理器」选择 `Resources/Bin/XXMI Launcher.exe`。
3. 首次部署在同一 APFS 卷创建副本，默认开启 MSync 和高分辨率模式（192 DPI）。四种组合可以共用副本。改动 MSync 或 DPI 会另建一份，原容器和副本各自更新。
4. 如果游戏画质设置里有 DLSS，选择并应用。DXMT 把支持的超分请求交给 MetalFX。想用外部预览时，先退出游戏和启动器，选择「XXMI 联动 · 外部 MetalFX」。进入游戏后选取窗口，预览会把整个画面和界面一起放大 1.5 倍。操作请用原窗口。

DLSS 5 教程请到 Windows 版优化器顶部的「XXMI」查看。

## M4 测试结果

Apple M4 · macOS 27.2.1（26B131）· CrossOver 26.3

| 图形后端 | 超分路线 | 独立测试结果 |
| --- | --- | --- |
| DXMT | 游戏内 DLSS 超分接口 | 720p → 1080p，红绿像素回读通过 |
| DXMT | 外部 MetalFX | 游戏内转接关闭，合成图像放大通过 |
| D3DMetal | 游戏内 DLSS 超分接口 | 720p → 1080p，红绿像素回读通过 |
| D3DMetal | 外部 MetalFX | 游戏内转接关闭，合成图像放大通过 |

四组都检查了 MSync、192 DPI 和 Direct3D 11 像素回读。DLSS 接口用合成画面测试。实际进程最远确认到 Yostar 启动器和 XXMI，尚未确认游戏内 DLSS 菜单、登录、进入世界、帧率、真实游戏预览和缓存复用。

删除应用会保留容器。清理副本前请先确认账号可以找回，用「查看部署目录」核对副本位置。[复测方法（英文）](../tools/mac-test-kit/PROBES.md)
