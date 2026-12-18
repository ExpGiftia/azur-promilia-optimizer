> [!WARNING]
> **請重新下載 [v2.3.0 LTSC 的 ZIP 附件](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0)。此版已修正記憶體磁碟的背景工作偶爾跳出 PowerShell 視窗的問題。**
>
> 版本號維持不變。請解壓縮至新資料夾，執行新版 `Optimizer.exe`。若已安裝記憶體磁碟，請先關閉遊戲和啟動器，再選擇「記憶體磁碟 → 啟動記憶體磁碟」一次，以更新現有的排程工作。

## v2.3.0 LTSC

> Windows x64 圖形介面正式版。請用 `SHA256SUMS.txt` 核對 ZIP，解壓縮至新資料夾後執行 `Optimizer.exe`。保留舊版和還原記錄。本版採用專案原有的自我簽署憑證。Windows 預設可能顯示發行者不受信任。本版不含 Foxo 及 BAT 工具。

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · **繁體中文** · [简体中文](RELEASE-NOTES.zh-CN.md)

**[加入 Discord 社群](https://discord.gg/vSjsTCJsfH)**

修正台服可偵測到 `AzurPromilia_TC\AzurPromilia_TC_game` 內的遊戲主程式，卻找不到啟動器的問題。工具會優先使用 `AzurPromilia_TC\launcher.exe`。若找不到，會從含有 `launcher.exe` 的版本資料夾中選用版本號最新的啟動器。執行記錄會顯示啟動器路徑，找不到時會顯示 `launcher=<not found>`。若您遇到這個問題，請重新下載 v2.3.0 的 ZIP 檔。

### 快速開始

1. 首次啟動時，請選擇「快速開始」，按兩次「下一步」，再按「完成教學」。教學只會示範操作，不會變更設定。
2. 選取用戶端，按一下「最佳化並啟動遊戲」。日服請透過 Yostar 啟動器進入遊戲，遊玩期間請勿關閉啟動器。
3. 進入遊戲後，建議先將畫質設為「極高」，影格率上限設為 120 FPS，並關閉垂直同步。若影格率不穩定，可將上限降至 60 FPS。v2.3.0 的教學也建議關閉 DLSS 並選擇 FSR。

首次使用時，若在完成教學前關閉最佳化工具，下次啟動時會再次顯示教學。完成後仍可從「設定 → 新手教學」重新觀看。

**進階教學（選用）**

如需瞭解畫質調整、快取移轉、記憶體磁碟設定、效能記錄及還原步驟，請在教學首頁選擇「進階設定」。確認畫面預設選取「返回」。按一下「繼續」，等候 3 秒後按「確定嗎？」，再等候 3 秒，按「真的確定嗎？」即可進入教學。

### 記憶體磁碟

請先退出遊戲和啟動器。建立、手動啟動或登入重建記憶體磁碟前，工具會檢查已遷移的連結，將可辨識的路徑還原至目前使用者 %TEMP% 下的一般資料夾，停用舊遷移修復工作，保留原磁碟檔案。備份衝突或連結不明時停止。

舊版使用者請先用舊版還原記憶體磁碟，再用新版重新建立，以更新登入重建指令碼。

### 測試範圍

已使用模擬用戶端測試啟動流程，實際遊戲及記憶體磁碟掛載仍待驗證。此版本僅手動檢查更新。

| 安裝包 | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip) |

若已安裝相同版本的未簽署套件，請將已簽署的套件完整解壓縮到新資料夾。

### 日服畫面翻譯

如需將日文翻譯成簡體中文並顯示在遊戲畫面上，請下載 [Foxo v0.7.1](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.1/Foxo-OCR-JP-win-x64-v0.7.1.zip)，解壓縮後執行 `Foxo.exe` 並選取遊戲視窗。壓縮檔內含日文文字辨識模型及日文與簡體中文對照詞彙表。
