# Mac 兼容性测试与反馈

[English](MAC-SUPPORT.md) · [日本語](MAC-SUPPORT.ja.md) · [繁體中文](MAC-SUPPORT.zh-TW.md) · [简体中文](MAC-SUPPORT.zh-CN.md)

本次预发布招募 Intel Mac 用户，验证在 Boot Camp 安装的 Windows 10 中，各区官方启动器能否进入登录界面。具体机型仍待实测，优化器本体请使用 Windows 稳定版。

Apple 芯片机型无法使用 Boot Camp。此前在 ARM 环境测试时出现 ACE 错误 `1-1811-0`，使用 Rosetta 2 测试也未能启动游戏。

## 测试与记录

1. 在 Boot Camp 的 Windows 10 中，从对应区服的官方启动器启动游戏。请记下能否进入登录界面；如有报错，请记录第一条错误原文和时间。
2. 解压 ZIP，在[采集脚本](bootcamp-capture.ps1)所在的文件夹打开 PowerShell，运行下方命令。脚本每 5 秒记录一次进程状态，持续 10 分钟。

   ```powershell
   powershell -File .\bootcamp-capture.ps1 -WatchMinutes 10
   ```

3. 结果保存在桌面的 `promilia-bootcamp-<时间戳>` 目录。如需同时截屏，请在命令末尾加上 `-Screenshot`。

## 反馈信息

请在本仓库的 Issues 中附上区服、Mac 机型、CPU、显卡、显存、内存、macOS 版本、Windows 内部版本号（`winver`）、显卡驱动版本和启动结果。上传同一时段的日志或错误截图前，请先遮盖用户名、个人路径和画面中的隐私信息。
