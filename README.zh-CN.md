# Azur Promilia PC 优化工具（国际服：日服 / 韩服 / 台服）

[![English](https://img.shields.io/badge/Language-English-2ea44f)](README.md) [![日本語](https://img.shields.io/badge/Language-日本語-e36209)](README.ja.md) [![繁體中文](https://img.shields.io/badge/Language-繁體中文-ea4aaa)](README.zh-TW.md) [![简体中文](https://img.shields.io/badge/Language-简体中文-b07219)](README.zh-CN.md)
[![Docs: CC BY-SA 4.0](https://img.shields.io/badge/Docs-CC%20BY--SA%204.0-lightgrey)](LICENSE) [![Code: PolyForm Noncommercial 1.0.0](https://img.shields.io/badge/Code-PolyForm%20Noncommercial%201.0.0-blue)](LICENSE-PolyForm-Noncommercial-1.0.0.md)

**项目介绍视频 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows 默认仍会显示发行者不受信任。** 这是自签证书的信任限制。工具不会修改 Windows 的证书信任设置。
>
> 如果要让当前 Windows 用户信任此签名，请先核对证书 SHA-256，再按需手动导入。 [自签名证书核验与信任](docs/SIGNING.cn.md)

完整解压后，双击 `Start-Optimized.bat`，在工具列表中输入 **1** 进入模式菜单。清理或优化完成后会回到该菜单，输入 **0** 可返回工具列表。

一键解决《蓝色星原：旅谣》(Azur Promilia) PC 版在国际服（中国大陆以外服务器）最常被反馈的两个问题：

1. **系统盘被着色器缓存无限塞满**：每次启动游戏都会把约 **450 MB** 的 `ShaderProgramCodeCache` 重新写进 `%TEMP%`，而且不会清理旧文件。玩上几天就可能浪费数 GB 空间，还白白消耗 SSD 写入寿命。
   - 参考视频：[你的C盘正在被蓝色星原无限塞屎（Bilibili）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **卡顿**：瓶颈**不是显卡**，而是 CPU 单线程 + 内存 + 引擎本身。启动器在后台抢 CPU/内存、DLSS 有 bug、游戏越玩越卡（内存泄漏）。
   - 参考视频：[技术分析：性能问题究竟因何而起？](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[为什么关掉游戏启动器，游戏能够变流畅？](https://www.bilibili.com/video/BV1js11zXEBd)

[脚本正式版 v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) · [GUI 预发布版 v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1)

<details>
<summary>查看全部版本（按版本号从高到低）</summary>

| 版本 | 发布方式 |
| --- | --- |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI 预发布版 |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI 预发布版 |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI 预发布版 |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | 脚本正式版 |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | 脚本正式版 |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | 脚本正式版 |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | 脚本正式版 |

</details>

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
- 游戏主窗口就绪后关闭已确认的启动器，日服启动器保持运行
- 调整游戏进程优先级（Windows 标准 API）
- 将当前用户的 Game DVR 捕获设置设为关闭，并在写入后读取确认
- 添加 Windows Defender 排除项（避免实时扫描拖慢每次 450 MB 的缓存重写）
- 删除 / 迁移着色器缓存目录（游戏会自行重建）

**本工具不注入代码，也不修改游戏文件、内存、网络封包或存档。** 为避免触发腾讯 ACE，请勿在运行《蓝色星原：旅谣》的电脑上使用 **OptiScaler**、**ReShade** 等注入类工具。

## 目录结构

```text
Start-Optimized.bat
Restore-Performance.bat
tools/
docs/
```

## 快速开始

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
[2] 清理 + 优化 + 启动游戏（一次完成，推荐）
[3] 优化 + 启动游戏（不清理）
[4] 仅应用优化（切电源计划，不启动游戏）
[5] 优化日服并启动 Foxo 屏幕翻译
[0] 返回
```

模式 2 会清理缓存、应用性能设置并启动游戏。等游戏主窗口就绪后，工具会尝试关闭符合条件的启动器，并将游戏进程优先级设为「高」。

若检测到多个客户端，工具会启动检测结果中的第一个。也可以带参数直接执行：

```powershell
.\Start-Optimized.bat -Mode 2          # 一键全套
.\Start-Optimized.bat -Mode 1 -DryRun  # 只预览清理量
.\Start-Optimized.bat -DetectOnly      # 只打印检测结果
```

| 参数 | 说明 |
|---|---|
| `-Mode 1/2/3/4/5/0` | 跳过菜单直接执行对应模式 |
| `-DryRun` | 清理只预览、不删除 |
| `-WaitSeconds N` | 等待游戏进程出现的最长秒数（默认 180） |
| `-Priority High/AboveNormal/Normal` | 游戏进程优先级（默认 High） |
| `-KeepLauncher` | 不关闭启动器 |
| `-ShutdownWsl` | 顺带关闭 WSL2 释放内存 |

一键启动和独立性能优化都会保留日服启动器。实测关闭启动器时，游戏也随之退出。其他服务器如果也要保留启动器，可以指定 `-KeepLauncher`。

启动前会检查检测到的客户端和启动文件，并分别显示启动器和游戏进程的状态。启动失败时，请根据警告处理，再返回模式菜单重试。Game DVR 的读取检查确认的是当前用户的注册表值，无法确认正在进行的录制是否已经停止。

### 日服 Foxo 屏幕翻译

安装 64 位 Python 3.12，并单独下载 [Foxo 源码](https://github.com/miaoyu2233/Foxo#readme)。在含有 `requirements.txt` 的 Foxo 根目录打开 PowerShell，运行以下命令。

~~~powershell
py -3.12 -m venv .venv312
.\.venv312\Scripts\python.exe -m pip install -r requirements.txt
[Environment]::SetEnvironmentVariable('AZUR_FOXO_HOME', (Get-Location).Path, 'User')
~~~

重新以普通用户身份打开所下载语言包中的启动 BAT，依次选 **1 → 5**。确认优化步骤的 UAC 后，在日服启动器点击开始游戏。在 Foxo 的「应用窗口翻译」里绑定 `AzurPromiliaJP`，选择目标语言和翻译服务。使用联网翻译时，识别出的文字会发送给所选服务。普通日服启动可使用模式 **3** 搭配 `-ServerKey JP`。

## 独立清理脚本

只想单独清理缓存（不动性能设置、不启动游戏）：

```powershell
.\Start-Optimized.bat Clean-Cache          # 清理
.\Start-Optimized.bat Clean-Cache -DryRun  # 预览
```

它会**自动检测**：缓存目录（日服 `%TEMP%\YostarJP`、台服 `%TEMP%\manju` / `%TEMP%\manjuu`、韩服 `%TEMP%\nexon\AzurPromilia*`）、游戏/启动器是否在运行、以及已安装客户端位置（注册表 + 磁盘扫描，仅供显示）。**没有任何写死的路径。** 删除缓存是安全的：游戏会重新生成，不影响账号和存档。若缓存已迁移到别的盘（是目录联接），清理只移除当前的 `.spcb` 着色器文件，保留联接、RAM 缓存备份和崩溃日志。

## 各脚本一览

游戏运行时双击 `Performance-Monitor.bat`，默认采样 5 分钟，CSV 写入工具所在目录。

| 脚本 | 用途 | 何时运行 |
|---|---|---|
| Start-Optimized | 清理 + 优化 + 启动一次完成 | 每次玩游戏 |
| Clean-Cache | 只清缓存 | 需要腾空间时 |
| Optimize-Performance | 只做优化（不启动游戏） | 游戏已在运行 / 已手动启动时 |
| Restore-Performance | 还原电源计划与优先级 | 玩完之后 |
| System-Setup | Defender 排除 + 关 Game DVR | 一次性（管理员） |
| Performance-Diagnostics | 采样 CPU/内存/GPU | 卡顿排查时 |
| Cache-Monitor | 统计每次启动的写入量 | 想量化问题时 |
| Move-Cache-to-Other-Drive | 缓存搬到别的盘 | 一次性 / 联接丢失后 |
| Login-Healer | 登录自动重建联接 | 一次性安装 |

## 游戏内设置建议（最重要）

- **关掉 DLSS**（这游戏的 DLSS 会掉帧、间歇卡顿），改用 FSR 或原生 + TAA；
- 关闭自适应/动态分辨率；
- 帧率上限锁到显示器刷新率；游戏内垂直同步关掉、改用驱动/G-Sync；
- 越玩越卡 = 内存泄漏，**整个游戏大退重进**最有效。

## 系统要求

- Windows 10 / 11（64 位）
- Windows PowerShell 5.1（系统自带）
- 脚本为 **UTF-8 with BOM** 编码，PowerShell 5.1 直接运行不会乱码
- **Windows 11 说明**：完全支持。现代待机（S0）笔记本可能没有「高性能」电源计划——脚本会自动改用「卓越性能」或创建该计划（需管理员）；若仍失败，请到 设置 > 系统 > 电源 把电源模式设为「最佳性能」。
- 模式 2、3 和等待游戏的独立性能优化会按需请求管理员权限。仅清理、仅查看检测结果和仅切换电源计划不会主动提权。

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
