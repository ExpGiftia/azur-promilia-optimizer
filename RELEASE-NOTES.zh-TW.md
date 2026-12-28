## v2.3.2 · Windows x64 / Mac ARM64

Windows 修訂版 15 修正了使用 Windows PowerShell 5.1 的 `Start-Process` 執行自我檢查時傳回結束代碼 87 的問題。`--self-check` 和 `--verify-package` 皆可使用。若已下載舊版，請重新下載 Windows 壓縮檔和三個驗證檔案。Mac Build 14 無須重新下載。

Windows 與 Mac 改為同一版本發佈。Windows 可選英文、日文或繁中套件。請完整解壓縮至新資料夾並保留原始檔名。Windows 每次開啟介面或執行背景工作前，都會核對清單中的 56 個檔案。檢查失敗時，請重新解壓縮官方檔案。

Windows 版會在啟動時限內觀察新啟動的遊戲程序，最長 2 秒。若確認期間程序結束或等待啟動逾時，工具會嘗試還原本次變更的電源計劃與 Game DVR 設定。確認完成後不會持續監控遊戲是否當機。

### Mac · JP · Build 14

啟動時會核對簽章清單和 App 內的資源。若檢查失敗，請重新解壓縮官方檔案並替換整個 App。自我檢查不會檢查遊戲或 XXMI。這次也修正了啟用幀時間記錄後，Yostar 啟動器可能無法啟動的問題。 如果 macOS 記錄隱藏了逐幀間隔，對應的統計欄位會留空。

Mac 日服可建立 Wine 修復副本或沿用現有修復容器，另可記錄幀時間與快取變化。標準 CrossOver 已通過四組獨立測試。Wine 修復模式只提供外部 MetalFX 預覽。登入、進入地圖及實際幀率仍待確認。

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip)

## 2.3.2 · Wine 修復與量測

標準 CrossOver 仍可使用四種組合。若遊戲程序啟動後沒有視窗，請選「建立修復副本」。需要安裝於 /Applications 的 CrossOver 26.3（26.3.0.39832）、macOS 14 以上、Apple 的 Python 3.9 以上及 [DXMT 0.81](https://github.com/3Shain/dxmt/releases/tag/v0.81)。請將原始 dxmt-v0.81.tar.gz 放到下載資料夾，選取原始日服容器與 XXMI，檢查路徑後部署。工具會使用隨附的 Wine 11 修復元件及本機檔案建立獨立的 DXMT 容器，名稱以 -W13 結尾。修復模式僅提供外部 MetalFX 預覽。下方遊戲內 DLSS 的說明僅適用於標準 CrossOver。

已有修復環境時，請選取該容器及「沿用修復容器」。遊戲會存入原有設定及登入資料所在的容器。切回 CrossOver 時請選回原始容器，保留舊副本。建立副本時不移轉登入資料。

啟動前開啟「記錄幀時間與快取變化」，畫面會顯示 Metal HUD。正常結束後請按「檢視紀錄」。frames.csv 僅記錄遊戲程序的 Metal 畫面呈現間隔。result.json 中 game_fps 或 p99_ms 為空時，代表沒有可用資料。preview-*.csv 分開記錄視窗和預覽更新間隔，不代表遊戲幀率。

請以相同版本、畫質和設定正常啟動兩次。previous_exit_to_start 比較上次結束與本次啟動，launch_to_exit 比較啟動前後。Unity .spcb 與共用 DXMT 資料庫及 WAL 分開記錄。檔案保留不代表快取命中或省去編譯。量測只讀取快取，計算檔案指紋時會增加磁碟讀取量。

支援搭載 Apple M 系列晶片的 Mac（ARM64），建議使用 M4 或更新機型。本次獨立繪圖測試使用 M4，遊戲內的實際表現仍待確認。

點右上角的地球圖示，選「繁體中文」即可切換介面。選「使用說明」可以開啟本頁。

### Windows x64

Windows x64 圖形介面正式版。請對照 `SHA256SUMS.txt` 驗證 ZIP，完整解壓縮到新資料夾，執行 `Optimizer.exe`。請保留舊版與還原紀錄。沿用專案原本的自我簽署憑證。Foxo 和 BAT 工具請另行下載。

**Foxo v0.7.2** · 日文翻譯為簡體中文 · [Windows x64 可攜版](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [更新程式](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · **繁體中文** · [简体中文](RELEASE-NOTES.zh-CN.md)

**[加入 Discord 社群](https://discord.gg/vSjsTCJsfH)**

### NVIDIA 顯示卡建議設定

如果您使用 GeForce RTX 顯示卡，建議透過 **NVIDIA App** 提升畫面的流暢度與清晰度。請開啟「圖形 → 程式設定」，選取遊戲，再向下捲動至「驅動程式設定」。

- 想讓畫面更流暢，可在支援的裝置上開啟 **NVIDIA Smooth Motion（AI 補幀）**。
- 如需調整升頻畫質，可在 **DLSS Override** 中選擇合適的 **DLSS 超解析度** 模式。

可用選項依顯示卡型號、驅動程式版本和遊戲支援情況而異。這些設定無須安裝 XXMI。

### 新手教學與遊戲啟動

1. 首次啟動時，請選擇「快速開始」，按兩次「下一步」，再按「完成教學」。教學只會示範操作，不會變更設定。
2. 選取用戶端，按一下「最佳化並啟動遊戲」。日服請透過 Yostar 啟動器進入遊戲，遊玩期間請勿關閉啟動器。
3. 進入遊戲後，建議先將畫質設為「極高」，影格率上限設為 120 FPS，並關閉垂直同步。若影格率不穩定，可將上限降至 60 FPS。

首次使用時，若在完成教學前關閉最佳化工具，下次啟動時會再次顯示教學。完成後仍可從「設定 → 新手教學」重新觀看。

### XXMI 免安裝版

完成新手教學後，請按一下主視窗上方「重新掃描」與「設定」之間的「XXMI」，再按「觀看教學」，即可開啟 [Bilibili 上的 DLSS 5 教學影片](https://www.bilibili.com/video/BV1831JziE5U/)。

請以一般使用者身分執行 `Optimizer.exe`，按一下「部署並開啟 XXMI」。首次使用時，工具會下載 [XXMI Launcher 2.5.0 免安裝版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，驗證 ZIP 後解壓縮。啟動 XXMI 時，Windows 可能會要求系統管理員授權。之後按同一個按鈕即可直接開啟管理器。若 XXMI 已在執行，請切換至原本的視窗。

如需離線安裝，請在連線時按「官方發行頁」下載 `XXMI-Launcher-Portable-v2.5.0.zip`，保留原始檔名，將 ZIP 放在 `Optimizer.exe` 所在的資料夾，無須解壓縮。工具會優先使用這個檔案。

影片中的 Nexus 和 ReShade 需另行下載。僅開啟管理器不會自動啟用 DLSS 5。

### 記憶體磁碟

請先退出遊戲和啟動器。建立、手動啟動或登入重建記憶體磁碟前，工具會檢查已遷移的連結，將可辨識的路徑還原至目前使用者 %TEMP% 下的一般資料夾，停用舊遷移修復工作，保留原磁碟檔案。備份衝突或連結不明時停止。

舊版使用者請先用舊版還原記憶體磁碟，再用新版重新建立，以更新登入重建指令碼。

### 本次測試

已檢查教學入口、線上下載、離線套件和檔案驗證。啟動流程使用模擬程式測試，尚未確認系統管理員授權後的 XXMI 視窗及遊戲實際效果。

| 安裝包 | Windows x64 / Mac ARM64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip) |
| Mac ARM64 · JP | [Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) |
