# Azur Promilia - Performance Analysis

> **Windows may still report an untrusted publisher by default.** This is a trust limitation of self-signed certificates. The tool does not change Windows certificate trust settings.
>
> To trust the signature for your Windows user account, verify the certificate’s SHA-256 hash before importing it manually. [Verify and trust the self-signed certificate](SIGNING.en.md)

- Analysis date: 2026-11-30
- Reference videos:
  - [Technical analysis: what actually causes the performance issues?](https://www.bilibili.com/video/BV1xv1Nz9Ewf)
  - [Optimization trick: why closing the game launcher makes the game smoother](https://www.bilibili.com/video/BV1js11zXEBd)
- Test machine: AMD Ryzen 9 5900X (12C/24T) / RTX 4090 / 32 GB RAM / game and cache on NVMe SSD
- Scope: international servers - JP (Yostar), TW (JIMI), KR (Nexon). Global/EN planned for 2027.

## 1. Conclusion

**The bottleneck is not the GPU.** It is CPU single-thread performance + RAM + the engine itself. The stutter mainly comes from:

1. A **broken DLSS implementation** (enabling DLSS can reduce FPS and cause intermittent drops);
2. The **launcher stealing CPU/RAM in the background** (the core finding of the second video);
3. A **memory leak** (the longer you play, the worse it gets - restart to clear it);
4. **Shader cache recompiled on every launch** (the ~450 MB per-launch rewrite bug; causes slow loads and stutter at the start);
5. **Unstable frame times (poor 1% lows)** across all configurations - an engine-level issue.

So the right direction is: **reduce CPU/RAM contention + disable the buggy DLSS + restart to clear leaked memory** - not GPU overclocking.

## 2. Anti-cheat confirmation (what can and cannot be done)

The game ships the kernel-level anti-cheat **Tencent ACE**.

### Never do (ban risk)

- ❌ DLL injection: OptiScaler / ReShade / SpecialK / any "frame-generation injection" tool;
- ❌ modifying game files, memory, packets, saves, or bypassing integrity checks;
- ❌ third-party "modified client / cheat / private server" tools.

### What this toolkit does (system-level, safe)

The tool applies Windows performance settings and manages the shader cache. When the game window is ready, it attempts to close the verified launcher on supported clients. The JP launcher stays open during startup and standalone optimization because closing it also exited the game in testing.

## 3. Optimization plan (by value)

### 1) In-game settings (most important)

| Setting | Recommendation | Why |
|---|---|---|
| Upscaling / AA | **Turn OFF DLSS**, use FSR or native + TAA | DLSS causes frame drops in this game; the game is CPU/RAM-bound so DLSS doesn't help anyway |
| Adaptive/dynamic resolution | **Off** | Causes resolution instability |
| FPS cap | Lock to monitor refresh rate | Smoother frame times, better 1% lows |
| V-Sync | Off in-game; use driver/G-Sync | Avoids double sync |
| Motion blur / DoF | Off if you prefer | Frees some compute |

### 2) This toolkit

| Script | Purpose | When |
|---|---|---|
| Start-Optimized.ps1 | Clean + optimize + launch, one click | Every session |
| Clean-Cache.ps1 | Cache cleanup only | When you need space |
| Optimize-Performance.ps1 | High performance power plan + verified launcher handling + high priority (optional WSL2 shutdown) | After the game is running |
| Restore-Performance.ps1 | Restore power plan / priority | After gaming |
| System-Setup.ps1 | Defender exclusions for game/cache dirs + Game DVR off | Once (admin) |
| Performance-Diagnostics.ps1 | Sample CPU/RAM/GPU while playing | When diagnosing stutter |
| Move-Cache-to-Other-Drive.ps1 | Relocate cache off the system drive (junction) | Once |
| Login-Healer.ps1 | Logon auto-repair of the junction | Once (install) |

### 3) Driver / system (manual + scripted)

- **NVIDIA Control Panel** (manual): Power management mode = Prefer maximum performance; Texture filtering quality = High performance; Low latency mode = Ultra; Shader cache size = Unlimited (pairs well with relocating the cache to an NVMe drive).
- **Power plan**: scripts switch to High performance (one-command switch/restore).
- **Windows Defender**: add the game and cache directories to exclusions so real-time scanning doesn't slow the 450 MB cache rewrite (admin script).
- **Background apps**: close video editors / IM apps / extra browser tabs before playing; optionally `-ShutdownWsl` to free vmmem.
- **Memory leak**: when it gets worse over time, a full restart is the most effective fix - scripts can't fix a game bug.

### 4) Shader cache (the "C: drive gets filled" issue)

Move the cache to another drive (NVMe) with a junction; the system drive stops growing.
Cache locations by server (all auto-detected):

- JP (Yostar): `%TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache`
- TW (JIMI): `%TEMP%\manju\AzurPromilia\...` or `%TEMP%\manjuu\...` (both variants handled)
- KR (Nexon): exact folder not publicly documented; any `AzurPromilia*` folder under `%TEMP%\nexon\` is auto-discovered
- Global/EN: not released yet (planned 2027)

Note: **don't clean the cache before every session** - cleaning gains no performance (the game recompiles it anyway); clean only when you need the space.

## 4. Usage examples

```powershell
# All-in-one: clean + optimize + launch
.\Start-Optimized.bat

# Clean only (auto-detected paths)
.\Start-Optimized.bat Clean-Cache -DryRun

# Power plan only
.\Start-Optimized.bat Optimize-Performance -NoWait

# Restore after gaming
.\Start-Optimized.bat Restore-Performance

# One-time system setup (UAC)
.\Start-Optimized.bat System-Setup

# Diagnose while playing (5 minutes)
.\Start-Optimized.bat Performance-Diagnostics -Seconds 300
```

## 5. Main sources

- Videos: BV1C714zyEs7, BV1xv1Nz9Ewf, BV1js11zXEBd
- [PTT: SSD 疯狂读写问题](https://pttweb.tw/C_Chat/M.1795713708.A.86D)
- [PTT reply: JP/TW folder differences](https://pttweb.tw/C_Chat/M.1795714607.A.276)
- [AAYYY: PC 掉帧卡顿怎么办（台服 manjuu 文件夹膨胀）](https://www.aayyy.net/藍色星原-旅謠/藍色星原-旅謠-pc-掉幀卡頓怎麼辦-配置需求-ssd-讀寫與常見問題排查一次看/)
- [NGA: 非国服每次启动重生成着色器缓存](https://ngabbs.com/read.php?tid=47993201)
- [NGA: 所有 PC 端玩家注意，检查 C 盘](https://ngabbs.com/read.php?tid=47997774)
- [NGA: turning off DLSS makes it smoother](https://ngabbs.com/read.php?tid=47577630)
- [NGA: a possible fix for the stutter](https://ngabbs.com/read.php?tid=47583453)
- [Zhihu: launch experience / performance](https://www.zhihu.com/question/2109019420349814610/answer/2109275828626510545)
- [TapTap: disk-killer shader-cache bug](https://www.taptap.cn/moment/875401334814149512)
- [TapTap: shader warm-up misses 2,253 variants and other feedback](https://www.taptap.cn/moment/876000051493601659)
- [MMORPGBR: global version planned for 2027; publishers Yostar(JP)/Nexon(KR)/JIMI(TW)/Manjuu(CN)](https://mmorpgbr.com.br/azur-promilia-ganha-data-de-lancamento-para-novembro-mas-versao-global-ficara-para-2027/)
