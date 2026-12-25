## v2.3.1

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

| 安裝包 | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip) |
