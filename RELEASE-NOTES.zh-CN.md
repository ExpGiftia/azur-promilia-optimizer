> **Windows 默认仍可能显示发行者不受信任。** 此版本使用自签名证书，不会修改 Windows 信任设置。请先验证证书，再自行导入。 [证书验证说明](docs/SIGNING.cn.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 本版变化

- 启动游戏、清理和迁移缓存、还原设置、记录性能都放进了同一个窗口。主题可选深色、浅色或跟随系统，点击底部状态就能查看并复制脚本输出。
- 打开工具时会自动查找游戏。检测到多个客户端时可以自己选，也可以手动指定同时包含游戏程序和对应 `_Data` 目录的文件夹。
- 日服会保留启动器，避免游戏随启动器一起退出。
- 更新检查以最新正式版为准，部分诊断信息沿用原脚本的语言。

## 快速开始

任选 ZIP 或 7z，完整解压到可写入的目录，再双击 `Optimizer.exe`。需要 Windows 10 或 11 和 Windows PowerShell 5.1。压缩包里也保留了原来的 BAT 入口。
