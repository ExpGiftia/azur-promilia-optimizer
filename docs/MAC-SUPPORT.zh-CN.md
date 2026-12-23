# Mac 兼容性测试与反馈

[English](MAC-SUPPORT.md) · [日本語](MAC-SUPPORT.ja.md) · [繁體中文](MAC-SUPPORT.zh-TW.md) · [简体中文](MAC-SUPPORT.zh-CN.md)

Mac 版工具支持 Apple M 系列，推荐 M4 及以上。日服请看 [Mac v1.1.0 使用说明](../tools/mac-test-kit/使用说明.md)。M4 的四种组合都通过了独立图形测试，尚未验证游戏登录和实际游玩。[安装条件和测试结果](MAC-v1.1.0-mac.zh-CN.md)

## 此前的 Boot Camp 与 CrossOver 测试记录

早期预发布招募 Intel Mac 用户，验证在 Boot Camp 安装的 Windows 10 中，各区官方启动器能否进入登录界面。具体机型仍待实测，优化器本体请使用 Windows 稳定版。

Apple 芯片机型无法使用 Boot Camp。此前在 ARM 环境测试时出现 ACE 错误 `1-1811-0`，使用 Rosetta 2 测试也未能启动游戏。

2026-12-05 补测了第三方补丁版 CrossOver：ACE 架构检查确实过了（无 `1-1811-0`），游戏进程启动、Unity 与 SDK 初始化完成，但画面持续全黑 20 分钟以上，进程仍在 30–34 % CPU 空转，Vulkan 实例被销毁，始终没有登录界面。该配置**不稳定、不推荐**，详见[实验记录](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0-mac/docs/MAC-WINE-2026-12-05.md)。

## 测试与记录

1. 在 Boot Camp 的 Windows 10 中，从对应区服的官方启动器启动游戏。请记下能否进入登录界面；如有报错，请记录第一条错误原文和时间。
2. 解压 ZIP，在[采集脚本](bootcamp-capture.ps1)所在的文件夹打开 PowerShell，运行下方命令。脚本每 5 秒记录一次进程状态，持续 10 分钟。

   ```powershell
   powershell -File .\bootcamp-capture.ps1 -WatchMinutes 10
   ```

3. 结果保存在桌面的 `promilia-bootcamp-<时间戳>` 目录。如需同时截屏，请在命令末尾加上 `-Screenshot`。

## 反馈信息

请在本仓库的 Issues 中附上区服、Mac 机型、CPU、显卡、显存、内存、macOS 版本、Windows 内部版本号（`winver`）、显卡驱动版本和启动结果。上传同一时段的日志或错误截图前，请先遮盖用户名、个人路径和画面中的隐私信息。
