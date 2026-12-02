# Azur Promilia PC 最佳化工具（國際服：日服 / 韓服 / 台服）

[![English](https://img.shields.io/badge/Language-English-2ea44f)](README.md) [![日本語](https://img.shields.io/badge/Language-日本語-e36209)](README.ja.md) [![繁體中文](https://img.shields.io/badge/Language-繁體中文-ea4aaa)](README.zh-TW.md) [![简体中文](https://img.shields.io/badge/Language-简体中文-b07219)](README.zh-CN.md)
[![Docs: CC BY-SA 4.0](https://img.shields.io/badge/Docs-CC%20BY--SA%204.0-lightgrey)](LICENSE) [![Code: PolyForm Noncommercial 1.0.0](https://img.shields.io/badge/Code-PolyForm%20Noncommercial%201.0.0-blue)](LICENSE-PolyForm-Noncommercial-1.0.0.md)

**專案介紹影片 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows 預設仍可能顯示發行者不受信任。** 這是自我簽署憑證的信任限制。工具不會變更 Windows 憑證的信任設定。
>
> 若要讓目前的 Windows 使用者信任此簽章，請先核對憑證的 SHA-256，再視需要手動匯入。 [驗證及信任自我簽署憑證](docs/SIGNING.tw.md)

請先解壓縮整個資料夾，再按兩下 `Start-Optimized-zh-TW.bat`。在工具清單輸入 **1** 即可選擇模式。清理或最佳化完成後會回到模式選單，輸入 **0** 可返回工具清單。

一鍵解決《藍色星原：旅謠》(Azur Promilia) PC 版在國際服（中國大陸以外伺服器）最常被反映的兩個問題：

1. **系統碟被著色器快取無限塞爆**：每次啟動遊戲都會把約 **450 MB** 的 `ShaderProgramCodeCache` 重新寫進 `%TEMP%`，而且不會清掉舊檔案。玩個幾天就可能浪費好幾 GB，還白耗 SSD 寫入壽命。
   - 參考影片：[你的C盘正在被蓝色星原无限塞屎（Bilibili）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **卡頓**：瓶頸**不是顯示卡**，而是 CPU 單執行緒 + 記憶體 + 引擎本身。啟動器在背景搶 CPU/記憶體、DLSS 有 bug、遊戲玩越久記憶體洩漏越嚴重。
   - 參考影片：[技術分析：效能問題究竟因何而起？](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[為什麼關掉遊戲啟動器，遊戲能夠變流暢？](https://www.bilibili.com/video/BV1js11zXEBd)

使用繁體中文介面時，請按兩下 `Start-Optimized-zh-TW.bat` 啟動，或開啟 `Restore-Performance-zh-TW.bat` 還原設定。選單接受半形和全形數字。部分詳細工具輸出與 Windows 系統訊息會以英文或系統顯示語言呈現。

[指令碼正式版 v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) · [GUI 預覽版 v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1)

<details>
<summary>查看所有版本（依版本號由新到舊）</summary>

| 版本 | 發布方式 |
| --- | --- |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI 預覽版 |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI 預覽版 |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI 預覽版 |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | 指令碼正式版 |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | 指令碼正式版 |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | 指令碼正式版 |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | 指令碼正式版 |

</details>

## 伺服器覆蓋範圍（2026-11-30 查證）

| 伺服器 | 代理商 | 用戶端檔案 | 快取目錄（自動偵測） | 覆蓋狀態 |
|---|---|---|---|---|
| 日服 | Yostar | `AzurPromiliaJP.exe` / `AZUPRO_JP_Gamelauncher.exe` | `%TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache` | ✅ 已實機驗證 |
| 台服 | JIMI | `AzurPromilia*.exe` / `launcher*.exe` | `%TEMP%\manju\AzurPromilia\...` 或 `%TEMP%\manjuu\...` — **兩種變體都會處理** | ✅ 社群回報（PTT/巴哈/NGA），兩種資料夾都涵蓋 |
| 韓服 | Nexon | `AzurPromilia*.exe`（透過官網 GAME START 安裝） | 官方未公開確切資料夾 — **自動發現**：`%TEMP%\nexon\` 底下任何 `AzurPromilia*` 資料夾也會處理 | ⚠️ 社群回報；以自動發現機制涵蓋 |
| 全球 / 英文服 | 未定 | 未定 | 未定 | ⏳ 尚未推出（預定 2027），推出後再驗證 |

> 中國大陸國服（簡體中文「蓝色星原：旅谣」）**已盡量排除**。支援國服的中文版工具在姊妹專案 `蓝色星原一键优化`。

## 安全性（重要）

遊戲內建核心層級防外掛 **騰訊 ACE**。本工具集只做**系統層級、可回復**的操作：

- 切換電源計畫（高效能）
- 遊戲主視窗就緒後關閉已確認的啟動器，日服啟動器保持運作
- 調整遊戲處理程序優先權（Windows 標準 API）
- 將目前使用者的 Game DVR 擷取設定設為關閉，並在寫入後讀回確認
- 加入 Windows Defender 排除項目（避免即時掃描拖慢每次 450 MB 的快取重寫）
- 刪除 / 搬移著色器快取目錄（遊戲會自行重建）

**不注入、不改遊戲檔案/記憶體/封包/存檔**，與 ACE 的偵測範圍無關，不會被判定作弊。請**不要**在這台機器上使用 OptiScaler、ReShade 等注入類工具。

## 目錄結構

```text
Start-Optimized-zh-TW.bat
Restore-Performance-zh-TW.bat
tools/
docs/
```

## 快速開始

**首次使用（建議順序）：**

```powershell
# 1) 把快取目錄搬到其他硬碟（建議；提示時直接按 Enter 用建議的磁碟）
.\Start-Optimized-zh-TW.bat Move-Cache-to-Other-Drive

# 2) 安裝「登入自動修復」：清理軟體誤刪聯結後，下次登入自動恢復
.\Start-Optimized-zh-TW.bat Login-Healer -Install

# 3) 一次性系統設定（會跳出 UAC）
.\Start-Optimized-zh-TW.bat System-Setup

# 4) 以後每次玩遊戲：
.\Start-Optimized-zh-TW.bat
```

## Start-Optimized 選單

```
[1] 僅清理快取（不最佳化、不啟動遊戲）
[2] 清理 + 最佳化 + 啟動遊戲（一次完成，推薦）
[3] 最佳化 + 啟動遊戲（不清理）
[4] 僅套用最佳化（切電源計畫，不啟動遊戲）
[5] 最佳化日服並啟動 Foxo 螢幕翻譯
[0] 返回
```

模式 2 會清理快取、套用效能設定並啟動遊戲。遊戲主視窗就緒後，工具會嘗試關閉符合條件的啟動器，並將遊戲處理程序的優先順序設為「高」。

若偵測到多個用戶端，工具會啟動偵測結果中的第一個。也可用參數直接執行：

```powershell
.\Start-Optimized-zh-TW.bat -Mode 2          # 一次全套
.\Start-Optimized-zh-TW.bat -Mode 1 -DryRun  # 只預覽清理量
.\Start-Optimized-zh-TW.bat -DetectOnly      # 只列印偵測結果
```

| 參數 | 說明 |
|---|---|
| `-Mode 1/2/3/4/5/0` | 跳過選單直接執行對應模式 |
| `-DryRun` | 清理只預覽、不刪除 |
| `-WaitSeconds N` | 等待遊戲程序出現的最長秒數（預設 180） |
| `-Priority High/AboveNormal/Normal` | 遊戲處理程序優先權（預設 High） |
| `-KeepLauncher` | 不關閉啟動器 |
| `-ShutdownWsl` | 順便關閉 WSL2 釋放記憶體 |

一鍵啟動與獨立效能最佳化都會保留日服啟動器。實測關閉啟動器時，遊戲也會一併結束。其他伺服器若也要保留啟動器，可指定 `-KeepLauncher`。

啟動前會檢查偵測到的用戶端與啟動檔案，並分別顯示啟動器和遊戲處理程序的狀態。啟動失敗時，請依警告內容處理，再回到模式選單重試。Game DVR 的讀回檢查確認的是目前使用者的登錄值，無法確認正在進行的錄影是否已停止。

### 在日服使用 Foxo 螢幕翻譯

請先安裝 64 位元版 Python 3.12，並下載 [Foxo 原始碼](https://github.com/miaoyu2233/Foxo#readme)。在含有 `requirements.txt` 的 Foxo 資料夾中開啟 PowerShell，執行以下指令。

~~~powershell
py -3.12 -m venv .venv312
.\.venv312\Scripts\python.exe -m pip install -r requirements.txt
[Environment]::SetEnvironmentVariable('AZUR_FOXO_HOME', (Get-Location).Path, 'User')
~~~

以一般使用者身分重新開啟 `Start-Optimized-zh-TW.bat`，依序選擇 **1 → 5**。允許最佳化步驟的 UAC 提示後，在日服啟動器按下開始遊戲。Foxo 開啟後，請在應用程式視窗翻譯中選取 `AzurPromiliaJP`，再選擇目標語言與翻譯服務。使用線上翻譯時，辨識出的文字會傳送給所選服務。只想啟動日服時，可使用模式 **3** 搭配 `-ServerKey JP`。

## 獨立清理腳本

只想單獨清理快取（不動效能設定、不啟動遊戲）：

```powershell
.\Start-Optimized-zh-TW.bat Clean-Cache          # 清理
.\Start-Optimized-zh-TW.bat Clean-Cache -DryRun  # 預覽
```

它會**自動偵測**：快取目錄（日服 `%TEMP%\YostarJP`、台服 `%TEMP%\manju` / `%TEMP%\manjuu`、韓服 `%TEMP%\nexon\AzurPromilia*`）、遊戲/啟動器是否在執行、以及已安裝用戶端位置（登錄檔 + 磁碟掃描，僅供顯示）。**沒有任何寫死的路徑。** 刪除快取是安全的：遊戲會重新產生，不影響帳號與存檔。若快取已搬到其他硬碟（是目錄聯結），清理只會移除目前的 `.spcb` 著色器檔案，並保留目錄聯結、RAM 快取備份及當機記錄。

## 各腳本一覽

遊戲執行時按兩下 `Performance-Monitor.bat`，預設取樣 5 分鐘，CSV 儲存在工具所在的資料夾。

| 腳本 | 用途 | 何時執行 |
|---|---|---|
| Start-Optimized | 清理 + 最佳化 + 啟動一次完成 | 每次玩遊戲 |
| Clean-Cache | 只清快取 | 需要騰出空間時 |
| Optimize-Performance | 只做最佳化（不啟動遊戲） | 遊戲已在執行 / 已手動啟動時 |
| Restore-Performance | 還原電源計畫與優先權 | 玩完之後 |
| System-Setup | Defender 排除 + 關 Game DVR | 一次性（系統管理員） |
| Performance-Diagnostics | 取樣 CPU/記憶體/GPU | 卡頓排查時 |
| Cache-Monitor | 統計每次啟動的寫入量 | 想量化問題時 |
| Move-Cache-to-Other-Drive | 快取搬到其他硬碟 | 一次性 / 聯結遺失後 |
| Login-Healer | 登入自動重建聯結 | 一次性安裝 |

## 遊戲內設定建議（最重要）

- **關掉 DLSS**（這遊戲的 DLSS 會掉幀、間歇卡頓），改用 FSR 或原生 + TAA；
- 關閉自適應/動態解析度；
- 幀率上限鎖到螢幕更新率；遊戲內垂直同步關掉、改用驅動/G-Sync；
- 玩越久越卡 = 記憶體洩漏，**整個遊戲重開**最有效。

## 系統需求

- Windows 10 / 11（64 位元）
- Windows PowerShell 5.1（系統內建）
- 腳本為 **UTF-8 with BOM** 編碼，PowerShell 5.1 直接執行不會亂碼
- **Windows 11 說明**：完整支援。Modern Standby（S0）筆電可能沒有「高效能」電源計畫——腳本會自動改用「終極效能」或建立該計畫（需系統管理員）；若仍失敗，請到 設定 > 系統 > 電源 把「電源模式」設為「最佳效能」。
- 模式 2、3 與等待遊戲的獨立效能最佳化會在需要時要求系統管理員權限。僅清理、檢視偵測結果或切換電源計畫時，不會主動要求提高權限。

## 還原效能設定與快取位置

關閉遊戲與啟動器後，按兩下 `Restore-Performance-zh-TW.bat`。

- **1** 全部還原（預設）
- **2** 只還原效能設定
- **3** 只還原快取位置
- **0** 離開

還原快取位置前，請確認列出的目錄聯結與登入自動修復工作，再輸入 `YES`。移轉到其他磁碟的既有快取檔案會保留。

## 常見問題

**Q：會不會被鎖帳號？**

不會。全部都是系統層級設定，不注入、不修改遊戲。詳見「安全性」。

**Q：支援哪些伺服器？**

日服（Yostar）、台服（JIMI）、韓服（Nexon）。全球/英文服預定 2027 推出，若它的快取資料夾名稱不同，歡迎貢獻修改（見 `tools/lib/Azur-Tools.psm1` 的 `Get-AzurCachePaths`）。

**Q：清快取會不會讓讀取變慢？**

不會——這遊戲每次啟動本來就會重寫整份快取（這就是那個 bug）。想保留快取就用選單模式 3。

**Q：偵測不到我的用戶端？**

偵測會掃登錄檔卸載資訊，以及各固定磁碟的 `YostarGames`、`AzurPromilia`、`Nexon` 資料夾。特殊安裝位置請先手動啟動遊戲，再執行 `.\Start-Optimized-zh-TW.bat Optimize-Performance` 補做最佳化。

**Q：快取又出現在 C 碟了？**

多半是清理軟體刪掉了目錄聯結。再執行一次 `.\Start-Optimized-zh-TW.bat Move-Cache-to-Other-Drive`，或安裝 `Login-Healer -Install` 讓系統在登入時自動修復。

**Q：如何全部還原？**

若要移除系統設定新增的 Defender 排除項目，請以系統管理員身分執行 `.\Start-Optimized-zh-TW.bat System-Setup -Remove`。

**Q：如何驗證指令碼簽章？**

PowerShell 指令碼與模組附有自我簽署的 Authenticode 簽章。Windows 預設不信任此發行者。發行套件包含公開憑證 [AzurPromilia-CodeSigning.cer](AzurPromilia-CodeSigning.cer) 和 `SHA256SUMS.txt`，可用來核對 BAT 啟動檔與其他套件檔案。

## 來源

- 影片：[BV1C714zyEs7](https://www.bilibili.com/video/BV1C714zyEs7/)、[BV1xv1Nz9Ewf](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[BV1js11zXEBd](https://www.bilibili.com/video/BV1js11zXEBd)
- [PTT：SSD 瘋狂讀寫問題](https://pttweb.tw/C_Chat/M.1795713708.A.86D)（台服 `%TEMP%\manju\AzurPromilia`、日服 `%TEMP%\YostarJP\AzurPromiliaJP`）
- [PTT 回文：日服/台服資料夾差異](https://pttweb.tw/C_Chat/M.1795714607.A.276)
- [AAYYY：PC 掉幀卡頓怎麼辦（台服 manjuu 資料夾膨脹）](https://www.aayyy.net/藍色星原-旅謠/藍色星原-旅謠-pc-掉幀卡頓怎麼辦-配置需求-ssd-讀寫與常見問題排查一次看/)
- [NGA：非國服每次啟動重生成著色器快取](https://ngabbs.com/read.php?tid=47993201)
- [NGA：所有 PC 端玩家注意，檢查 C 碟](https://ngabbs.com/read.php?tid=47997774)
- [TapTap：磁碟殺手 bug](https://www.taptap.cn/moment/875401334814149512)
- [MMORPGBR：全球版預定 2027；代理商 Yostar(日)/Nexon(韓)/JIMI(台)/Manjuu(中)](https://mmorpgbr.com.br/azur-promilia-ganha-data-de-lancamento-para-novembro-mas-versao-global-ficara-para-2027/)
- [Gameple：韓服預先下載說明](https://www.gameple.co.kr/news/articleView.html?idxno=217064)

## 授權

雙授權：**程式碼**（`.ps1` / `.psm1` / `.bat`）依 [PolyForm Noncommercial License 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md) 授權；**文件**依 [CC BY-SA 4.0](LICENSE) 授權。
