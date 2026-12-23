## 蓝色星原 · 日服 · Mac v1.1.0

[蓝色星原 · 日服 · Mac v1.1.0](docs/MAC-v1.1.0-mac.zh-CN.md) · [下载 Mac 版](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) · [Windows 版请前往主分支](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/main/RELEASE-NOTES.zh-CN.md)

> Mac 版工具支持 Apple M 系列，推荐 M4 及以上。日服请看 [Mac v1.1.0 使用说明](tools/mac-test-kit/使用说明.md)。M4 的四种组合都通过了独立图形测试，尚未验证游戏登录和实际游玩。[安装条件和测试结果](docs/MAC-v1.1.0-mac.zh-CN.md)

<details><summary>历史资料 · Windows v2.2.3</summary>

## v2.2.3

修复了已找到日服游戏，却找不到或无法打开官方启动器的问题。

> **Windows 默认仍可能显示发行者不受信任。** 此版本使用自签名证书，不会修改 Windows 信任设置。请先验证证书，再自行导入。 [证书验证说明](docs/SIGNING.cn.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 本版变化

- 日服游戏和启动器分开安装在同一父目录时，现在可以找到配套的启动器。Windows 安装记录中路径为空时，也会通过已登记的启动器位置查找游戏。
- 官方启动器要求管理员权限时，Windows 会显示权限确认窗口。取消后会回到优化器。仅有日服游戏本体时，直启模式也能识别这份安装。
- 韩服启动脚本也会在所选游戏主程序旁查找 NexonLauncher.exe。

## 快速开始

下载本语言的 ZIP，完整解压到可写入的目录，运行 `Optimizer.exe`。遇到问题可在「运行日志」右上角展开菜单导出日志。反馈时请附区服、操作步骤和错误码，并先检查日志中的个人路径。

[使用说明 · v2.0.0](docs/GUI-v2.0.0.zh-CN.md)

</details>
