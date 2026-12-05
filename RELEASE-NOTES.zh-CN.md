## v2.2.5

更新国际服 GUI 与启动器检测。

> **Windows 默认仍可能显示发行者不受信任。** 此版本使用自签名证书，不会修改 Windows 信任设置。请先验证证书，再自行导入。 [证书验证说明](docs/SIGNING.cn.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 本版变化

- 日服游戏和启动器分开安装在同一父目录时，现在可以找到配套的启动器。Windows 安装记录中路径为空时，也会通过已登记的启动器位置查找游戏。
- 官方启动器要求管理员权限时，Windows 会显示权限确认窗口。取消后会回到优化器。仅有日服游戏本体时，直启模式也能识别这份安装。
- 韩服启动脚本也会在所选游戏主程序旁查找 NexonLauncher.exe。

## 快速开始

下载本语言的 ZIP，完整解压到可写入的目录，运行 `Optimizer.exe`。遇到问题可在「运行日志」右上角展开菜单导出日志。反馈时请附区服、操作步骤和错误码，并先检查日志中的个人路径。

[使用说明 · v2.0.0](docs/GUI-v2.0.0.zh-CN.md)
