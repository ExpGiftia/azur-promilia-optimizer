# Azur Promilia JP · Mac v2.3.2 · Build 14

启动时会核对签名清单和应用内资源。若检查失败，请从官方压缩包重新解压并替换整个应用。自检不涉及游戏和 XXMI。本次还修复了打开帧时间记录后 Yostar 可能无法启动的问题。 如果 macOS 日志隐藏了逐帧间隔，相应统计项会留空。

Mac 日服新增 Wine 修复副本和沿用现有修复容器两种方式，可选记录帧时间和缓存变化。标准 CrossOver 四组独立图形测试通过。Wine 修复模式只提供外部 MetalFX 预览。登录、进地图和实际帧率待确认。

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [使用说明](../tools/mac-test-kit/使用说明.md)

## 2.3.2 · Wine 修复与测量

标准 CrossOver 路线仍有四种组合。日服创建进程后没有窗口时，可选「新建修复副本」。需要 /Applications 下的 CrossOver 26.3（26.3.0.39832）、macOS 14 以上、Apple 的 Python 3.9 以上和 [DXMT 0.81 原始压缩包](https://github.com/3Shain/dxmt/releases/tag/v0.81)。将 dxmt-v0.81.tar.gz 原样保存到下载文件夹。选原日服容器和 XXMI，检查路径再部署。应用从随附的 Wine 11 修复组件和本机依赖创建独立运行时，新容器以 -W13 结尾，使用 DXMT。修复模式只提供外部 MetalFX 预览。下方游戏内 DLSS 的说明仅适用于标准 CrossOver。

已有修复容器时可直接选择它并选「沿用修复容器」，保留原先的同步、DPI、帧率上限和登录数据。游戏会在所选容器里写入。回到 CrossOver 并选回原容器即可切回，先不要删除旧副本。新建副本不迁移登录数据。

启用「记录帧时间和缓存变化」后再联动。Metal HUD 会显示在画面上。正常退出后从「查看记录」打开最新会话。frames.csv 只收录与日服进程匹配的 Metal 呈现间隔。result.json 中 game_fps 和 p99_ms 为空表示没有可用数据。外部窗口的 preview-*.csv 将窗口更新和预览呈现分开，不能代表游戏帧率。

同一配置连续正常启动两次，比较上次退出到本次启动（previous_exit_to_start）和启动到退出（launch_to_exit）。分别记录 Unity .spcb 与共享 DXMT 数据库和 WAL。unchanged 表示指纹相同，metadata_only 表示仅元数据变化，content_changed 表示内容变化。保留文件不能证明实际命中或免编译。比较时固定版本和画质。采集不改缓存，计算指纹会增加读盘。

支持 Apple M 系列 Mac（ARM64），推荐 M4 及以上机型。当前独立图形测试使用 M4，游戏内表现仍待验证。

点右上角的地球图标，选择「简体中文」即可切换界面。选择「使用说明」可打开本文。
