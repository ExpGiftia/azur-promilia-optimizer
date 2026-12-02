> **Windows 默认仍可能显示发行者不受信任。** 此版本使用自签名证书，不会修改 Windows 信任设置。请先验证证书，再自行导入。 [证书验证说明](docs/SIGNING.cn.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 本版变化

- 默认使用 `-start=azurpromilia_launcher` 直接启动选中的游戏，重复点击会复用已运行的游戏进程。
- 需要更新或登录时，可开启「设置 → 兼容模式（使用官方启动器）」。BAT 模式菜单的 **6** 可切换同一设置。兼容模式下会保留日服启动器。
- 「屏幕翻译」可独立启动 Foxo v0.2.0，首次使用会引导安装，并记住 `Foxo.exe` 的位置。
- 性能优化和还原按可执行文件路径匹配进程，全服工具也能识别台服的 `AzurPromiliaTW.exe`。
- 补齐繁体中文脚本的缓存监控说明和采样摘要。

## 快速开始

下载本语言的 ZIP 或 7z，完整解压到可写入的目录，运行 `Optimizer.exe`。遇到问题可在「运行日志」右上角展开菜单导出日志。反馈时请附区服、操作步骤和错误码，并先检查日志中的个人路径。

[使用说明 · v2.0.0-beta.1](docs/GUI-v2.0.0-beta.1.zh-CN.md)
