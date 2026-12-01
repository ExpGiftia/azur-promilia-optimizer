# 蓝色星原 PC 优化工具（国际服）

> **Windows 默认仍会显示发行者不受信任。** 这是自签证书的信任限制。工具不会修改 Windows 的证书信任设置。
>
> 如果要让当前 Windows 用户信任此签名，请先核对证书 SHA-256，再按需手动导入。 [自签名证书核验与信任](docs/SIGNING.cn.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

一键启动和独立性能优化都会保留日服启动器。实测关闭启动器时，游戏也随之退出。

## 本版变化

- 双击 `Start-Optimized.bat` 打开工具列表，输入 **1** 进入模式菜单。
- 清理或优化完成后会回到模式菜单，输入 **0** 返回上一级。
- 使用 `Restore-Performance.bat` 可恢复电源计划、游戏进程优先级和缓存位置。

## 快速开始

完整解压 ZIP 后运行 `Start-Optimized.bat`。在模式菜单选择 **1** 仅清理缓存，选择 **2** 则依次清理、优化并启动游戏。

## 服务器支持

- **日服（Yostar）** 已实机验证
- **台服（JIMI）** 支持社区报告的两种缓存目录
- **韩服（Nexon）** 支持自动检测缓存目录，尚未实机验证

需要 Windows 10 或 11 和 Windows PowerShell 5.1。详细使用说明见 [简体中文 README](README.zh-CN.md)。

- 许可：代码采用 [PolyForm Noncommercial 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md)，文档采用 [CC BY-SA 4.0](LICENSE)。

v1.0.1 提供英文、日文和繁体中文独立安装包，每种语言都有 ZIP 和 7z 两种格式。 [v1.0.1 Release](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1)
