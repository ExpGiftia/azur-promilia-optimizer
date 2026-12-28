<div align="center">

<img src="docs/assets/project-logo.png" width="144" height="144" alt="Azur Promilia Optimizer" />

<a href="https://discord.gg/vSjsTCJsfH"><img src="https://img.shields.io/badge/%E5%8A%A0%E5%85%A5%20Discord-5865F2?style=for-the-badge&amp;logo=discord&amp;logoColor=white" alt="加入 Discord" /></a>

# Azur Promilia PC 最佳化工具（國際服：日服 / 韓服 / 台服）

在 Windows 上調整遊戲啟動設定、管理著色器快取，並記錄 CPU、記憶體與 GPU 使用量，協助排查遊戲卡頓。

<a href="https://github.com/ExpGiftia/azur-promilia-optimizer/releases/latest">下載 Windows v2.3.2</a> · <a href="docs/MAC-v2.3.2.zh-TW.md">Mac v2.3.2 指南</a> · <a href="#快速開始">快速開始</a> · <a href="#版本記錄">版本記錄</a>

<a href="./README.zh-CN.md" lang="zh-CN">简体中文</a> · <strong>繁體中文</strong> · <a href="./README.md" lang="en">English</a> · <a href="./README.ja.md" lang="ja">日本語</a>

<a href="./LICENSE-PolyForm-Noncommercial-1.0.0.md">程式碼 · PolyForm Noncommercial 1.0.0</a> &nbsp;|&nbsp; <a href="./LICENSE">文件 · CC BY-SA 4.0</a>

</div>

## [Windows x64 v2.3.2 · 正式版](./RELEASE-NOTES.zh-TW.md) · [GitHub](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt)

[English ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) · [日本語 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) · [繁體中文 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip)

單獨下載 Foxo v0.7.2 · [完整可攜版](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [更新程式](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

請將 ZIP 完整解壓縮到可寫入的資料夾，再執行 `Optimizer.exe`。Windows 壓縮檔僅包含 Windows 圖形介面，Foxo 和 BAT 工具需另行下載。

### NVIDIA 顯示卡建議設定

如果您使用 GeForce RTX 顯示卡，建議透過 **NVIDIA App** 提升畫面的流暢度與清晰度。請開啟「圖形 → 程式設定」，選取遊戲，再向下捲動至「驅動程式設定」。

- 想讓畫面更流暢，可在支援的裝置上開啟 **NVIDIA Smooth Motion（AI 補幀）**。
- 如需調整升頻畫質，可在 **DLSS Override** 中選擇合適的 **DLSS 超解析度** 模式。

可用選項依顯示卡型號、驅動程式版本和遊戲支援情況而異。這些設定無須安裝 XXMI。

## 快速開始

1. 首次啟動時，請選擇「快速開始」，按兩次「下一步」，再按「完成教學」。教學只會示範操作，不會變更設定。
2. 選取用戶端，按一下「最佳化並啟動遊戲」。日服請透過 Yostar 啟動器進入遊戲，遊玩期間請勿關閉啟動器。
3. 進入遊戲後，建議先將畫質設為「極高」，影格率上限設為 120 FPS，並關閉垂直同步。若影格率不穩定，可將上限降至 60 FPS。

首次使用時，若在完成教學前關閉最佳化工具，下次啟動時會再次顯示教學。完成後仍可從「設定 → 新手教學」重新觀看。

**進階教學（選用）**

如需瞭解畫質調整、快取移轉、記憶體磁碟設定、效能記錄及還原步驟，請在教學首頁選擇「進階設定」。確認畫面預設選取「返回」。按一下「繼續」，等候 3 秒後按「確定嗎？」，再等候 3 秒，按「真的確定嗎？」即可進入教學。

### XXMI 免安裝版

完成新手教學後，請按一下主視窗上方「重新掃描」與「設定」之間的「XXMI」，再按「觀看教學」，即可開啟 [Bilibili 上的 DLSS 5 教學影片](https://www.bilibili.com/video/BV1831JziE5U/)。

請以一般使用者身分執行 `Optimizer.exe`，按一下「部署並開啟 XXMI」。首次使用時，工具會下載 [XXMI Launcher 2.5.0 免安裝版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，驗證 ZIP 後解壓縮。啟動 XXMI 時，Windows 可能會要求系統管理員授權。之後按同一個按鈕即可直接開啟管理器。若 XXMI 已在執行，請切換至原本的視窗。

如需離線安裝，請在連線時按「官方發行頁」下載 `XXMI-Launcher-Portable-v2.5.0.zip`，保留原始檔名，將 ZIP 放在 `Optimizer.exe` 所在的資料夾，無須解壓縮。工具會優先使用這個檔案。

影片中的 Nexus 和 ReShade 需另行下載。僅開啟管理器不會自動啟用 DLSS 5。

### 遊戲設定

建議將材質設為「極高」，模型設為「高」以上，並關閉體積霧。若遊戲內未限制影格率，可在顯示卡驅動程式中依螢幕更新率設定上限，例如 144 Hz 對應 144 FPS。FSR 可將 1280 × 720 的畫面重建為 1920 × 1080，實際算繪解析度依所選模式而異。

### 記憶體磁碟

請先退出遊戲和啟動器。建立、手動啟動或登入重建記憶體磁碟前，工具會檢查已遷移的連結，將可辨識的路徑還原至目前使用者 %TEMP% 下的一般資料夾，停用舊遷移修復工作，保留原磁碟檔案。備份衝突或連結不明時停止。

舊版使用者請先用舊版還原記憶體磁碟，再用新版重新建立，以更新登入重建指令碼。

## [Mac 版 v2.3.2 · 日服專用](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2)

Mac 日服可建立 Wine 修復副本或沿用現有修復容器，另可記錄幀時間與快取變化。標準 CrossOver 已通過四組獨立測試。Wine 修復模式只提供外部 MetalFX 預覽。登入、進入地圖及實際幀率仍待確認。


[ARM64 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt) · [安裝需求與測試結果](docs/MAC-v2.3.2.zh-TW.md) · [使用說明](tools/mac-test-kit/README.zh-TW.md) · [原始碼與測試](tools/mac-test-kit/) · [歷次測試記錄](docs/MAC-SUPPORT.zh-TW.md)

這款獨立工具可在搭載 Apple M 系列晶片的 Mac 上，透過 CrossOver 建立日服遊戲環境的副本。您可以選用 DXMT 或 D3DMetal，也可以開啟 MetalFX 外部預覽。請先準備 macOS 13 以上版本、Rosetta 2、CrossOver 及日服用戶端。外部預覽需要 macOS 15.2 以上版本。

M4 已通過四組獨立繪圖測試。遊戲登入、實際遊玩及遊戲內影格率仍待驗證。

<details>
<summary>舊版 · Windows x64 v2.2.7 · 單獨版與 Foxo 整合包</summary>

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| 介面語言 | 僅最佳化工具 | 完整包 · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

選一個 ZIP 解壓縮到新資料夾，執行 `Optimizer.exe`。完整包內含 Foxo v0.6.2，可將日文翻譯為簡體中文。點選「螢幕翻譯」或開啟 `Foxo/Foxo.exe` 即可使用。兩種版本均不含 BAT 指令碼。

單獨下載 Foxo v0.6.2 · [完整可攜版](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [更新程式](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)

</details>

## Windows 圖形介面使用說明

請依需求下載英文、日文或繁體中文 ZIP。簡體中文僅提供說明文件。更新請使用 GitHub Releases。

**專案介紹影片 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows 預設仍可能顯示發行者不受信任。** 這是自我簽署憑證的信任限制。工具不會變更 Windows 憑證的信任設定。
>
> 若要讓目前的 Windows 使用者信任此簽章，請先核對憑證的 SHA-256，再視需要手動匯入。 [驗證及信任自我簽署憑證](docs/SIGNING.tw.md)

點選用戶端卡片可切換安裝位置，「設定」可調整語言和記錄時間。清理快取時只會刪除目前快取目錄下的 `.spcb` 檔案，並保留 RAM 快取備份。

在「設定 → 軟體更新」可檢查最新版本，或選擇 GitHub Releases 開啟下載頁面。

如需從原始碼建置 C 語言版圖形介面，請先安裝 Visual Studio 2022 的「使用 C++ 的桌面開發」工作負載及 Windows SDK，再執行 `.\gui\Build.ps1 -Language zh-TW`。

主畫面、選單、對話方塊與記錄均使用內嵌的思源黑體。內文字重為 400，強調文字為 600，標題為 700。字型可免費商用，無須另外安裝。 [字型授權條款](LICENSE-Source-Han-Sans.txt)

此分支的圖形介面將「最佳化並啟動遊戲」獨立放在左側。選好遊戲用戶端後，按一下即可啟動，右側則可預覽或清理快取。在相容模式下選擇日服時，會固定保留啟動器。介面優先使用 GPU 繪製，若 GPU 無法使用或繪製中斷，會自動切換為軟體繪製。您可以在執行記錄中查看使用的顯示卡或切換時的錯誤碼。

按一下「執行記錄」右上角的小箭頭，再選「匯出記錄」，檔案總管就會開啟記錄所在的資料夾。操作失敗時也會自動儲存記錄。到 GitHub 回報問題時，請註明伺服器、重現步驟、預期與實際結果，並先檢查記錄中是否含有私人路徑，再附上檔案。

相容模式預設為開啟。點選「最佳化並啟動遊戲」會開啟官方啟動器。關閉相容模式後，最佳化工具會將 `-start=azurpromilia_launcher` 傳給所選伺服器的遊戲主程式，直接啟動遊戲。 直接啟動時無法操作「保留啟動器」開關。如果需要更新、登入，或無法直接啟動遊戲，請重新開啟相容模式。 相容模式下，台服與韓服可個別切換「保留啟動器」，設定會保留到這次程式關閉為止。日服固定保留啟動器，開關會維持開啟且鎖定，避免遊戲一併結束。

關閉相容模式時會顯示確認視窗。等待 15 秒後，即可確認或取消。

## 版本記錄

<details>
<summary>Windows 版本（由新到舊） · v2.3.2</summary>

| 版本 | 類型 | 更新重點 |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Windows x64 | Windows 與 Mac 同版發佈，保留現有功能 |
| [v2.3.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.1) | GUI 正式版 | 新增 XXMI 教學和管理器入口，補充 GeForce RTX 顯示卡的 NVIDIA App 設定建議 |
| [v2.3.0 LTSC](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0) | GUI 正式版 | 修正台服啟動器偵測與記憶體磁碟背景作業的視窗閃現問題 |
| [v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) | GUI 正式版 | 最佳化失敗時還原設定，另提供 Foxo 整合包 |
| [v2.2.7-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7-beta.1) | GUI 測試版 | 測試最佳化失敗後的還原與啟動確認 |
| [v2.2.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.6) | GUI 正式版 | 新增記憶體磁碟操作，整合快取管理功能 |
| [v2.2.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.5) | GUI 正式版 | 調整介面語言選項與日服啟動器偵測 |
| [v2.2.3](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.3) | GUI 正式版 | 修正日服啟動器的偵測與啟動問題 |
| [v2.2.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.2) | GUI 正式版 | 可選擇直接啟動或透過官方啟動器啟動 |
| [v2.2.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.1) | GUI 正式版 | 兩種模式都透過官方啟動器啟動 |
| [v2.2.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.0) | GUI 正式版 | 可手動檢查 GitHub 上的更新 |
| [v2.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.1.0) | GUI 正式版 | 系統設定變更失敗時仍可繼續啟動 |
| [v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0) | GUI 正式版 | 效能 CSV 新增處理程序與磁碟資料 · [操作說明 · v2.0.0](docs/GUI-v2.0.0.zh-TW.md) |
| [v2.0.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0-beta.1) | GUI 測試版 | 直接啟動與相容模式 |
| [v1.3.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.3.0-beta.1) | GUI 測試版 | 獨立啟動按鈕，日服啟動器固定保持開啟 |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI 測試版 | 統一執行檔與記錄中的版本號碼 |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI 測試版 | 統一對話方塊樣式，可直接開啟記錄資料夾 |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI 測試版 | 原生 Windows 介面與記錄匯出 |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | 指令碼正式版 | 啟動日服時可搭配 Foxo 翻譯 |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | 指令碼正式版 | 啟動前檢查與 Game DVR 設定驗證 |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | 指令碼正式版 | 日文選單與獨立效能監控工具 |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | 指令碼正式版 | 清理與移轉快取、調整效能 |

</details>

<details>
<summary>Mac 版本與歷次測試（由新到舊） · v2.3.2</summary>

| 版本 | 類型 | 更新重點 |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Mac ARM64 | 日服 Wine 修復、幀時間與快取比對 |
| [v1.1.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) | Apple 晶片 Mac 日服工具 | [支援四語介面、DXMT 與 D3DMetal 切換，以及 MetalFX 外部預覽](docs/MAC-v1.1.0-mac.zh-TW.md) |
| [v1.0.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0-mac) | 日服測試工具 | 日服測試工具與四語安裝指南 |
| [v2.3.0-mac-beta.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.7) | Mac 測試版 | 以 SwiftUI 整合部署、報告與移除功能 |
| [v2.3.0-mac-beta.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.6) | Mac 測試版 | DXMT 快取備份與容量報告 |
| [v2.3.0-mac-beta.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.5) | Mac 測試版 | 在 Apple 晶片 Mac 上測試日服登入畫面 |
| [v2.3.0-mac-beta.4](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.4) | Mac 測試版 | Intel Mac 的 Boot Camp 唯讀診斷工具 |
| [v2.3.0-mac-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.2) | Mac 測試版 | 測試 Apple 晶片的處理器相容性 |
| [v2.3.0-mac-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.1) | Mac 測試版 | Intel Mac 的 Boot Camp 測試計畫 |

</details>

**[穩定版腳本 v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0)** · 請先解壓縮整個資料夾，再按兩下 `Start-Optimized.bat`。在工具清單輸入 **1** 即可選擇模式。清理或最佳化完成後會回到模式選單，輸入 **0** 可返回工具清單。

## 快取占用空間與遊戲卡頓

這個工具可協助處理《藍色星原：旅謠》PC 版常見的兩個問題。

1. **著色器快取占用空間**　遊戲啟動時可能會將約 **450 MB** 的 `ShaderProgramCodeCache` 寫入 `%TEMP%`。遊戲會依快取容量清理，舊檔案仍可能留在磁碟上。你可以用工具檢查、清理或移轉快取。
   - 參考影片：[你的C盘正在被蓝色星原无限塞屎（Bilibili）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **卡頓**可能與處理器、顯示卡、記憶體或背景程式有關。建議一次只調整一項設定，在相同場景比較執行記錄。
   - 參考影片：[技術分析：效能問題究竟因何而起？](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[為什麼關掉遊戲啟動器，遊戲能夠變流暢？](https://www.bilibili.com/video/BV1js11zXEBd)

繁中壓縮檔內的入口為 `Start-Optimized.bat`、`Restore-Performance.bat` 和 `Performance-Monitor.bat`。從原始碼目錄執行時，請使用名稱以 `-zh-TW.bat` 結尾的對應檔案。選單接受半形和全形數字。部分詳細工具輸出與 Windows 系統訊息會以英文或系統顯示語言呈現。

## 使用 Foxo 翻譯遊戲畫面

點選「螢幕翻譯」即可開啟 Foxo，將遊戲畫面中的日文翻譯成簡體中文。

1. 下載 [Foxo v0.7.2 可攜版](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip)，解壓縮到可寫入的資料夾。已安裝 Foxo 可略過這一步。
2. 可攜版已包含日中詞庫與兩款日文 OCR 模型。
3. 點選「螢幕翻譯」。若顯示安裝說明，請點選「選擇資料夾並啟動」，選取存放 `Foxo.exe` 的資料夾。之後即可直接啟動。若移動程式，可到設定裡的「Foxo 安裝與位置」重新選取。

在 Foxo 中選擇應用程式視窗翻譯，再選取要翻譯的遊戲視窗。預設會將詞庫未收錄的辨識文字傳送至 MyMemory。

BAT 選項 5 使用 Foxo 的原始碼版本，安裝步驟請參考 [v1.1.0 說明](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0/README.zh-TW.md)。請以一般使用者身分開啟 BAT，最佳化步驟會另外要求系統管理員權限。

### Foxo 常見問題

**該下載哪個 ZIP？**

請選擇所需語言的 v2.3.2 ZIP。如需翻譯，請另外下載 Foxo。舊版 v2.2.7 的完整包（Full）內含 Foxo v0.6.2。

**點選「螢幕翻譯」沒有反應，或開啟舊版怎麼辦？**

請先執行 Foxo 資料夾中的 `Foxo.exe`。若能啟動，請在「設定 → Foxo 安裝與位置」重新選取該資料夾。若缺少檔案，請核對 ZIP 的 SHA-256，再完整解壓縮到新資料夾。

**如何單獨更新 Foxo？**

可在 Foxo 設定中檢查軟體更新。手動更新時，請先關閉 Foxo，再用 [v0.7.2 更新程式](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe) 取代 `Foxo.exe`，保留設定、詞庫與模型。

**模型載入失敗或無法辨識文字怎麼辦？**

檢查 `Foxo.exe` 同層的 `models/ocr/` 內是否有模型檔案。若缺少檔案，請重新解壓縮 Foxo 可攜版。若已載入模型，請重新選取遊戲視窗，用清晰的日文選單測試，並在 Foxo 效能設定中切換兩款日文模型比較結果。

**為什麼國際服沒有簡中包？**

國際服僅提供英文、日文和繁中介面。簡中只用於文件。介面語言不會改變 Foxo 的日文轉簡體中文功能。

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
- 相容模式下，遊戲主視窗就緒後會關閉已確認的啟動器，日服啟動器保持運作
- 調整遊戲處理程序優先權（Windows 標準 API）
- 將目前使用者的 Game DVR 擷取設定設為關閉，並在寫入後讀回確認
- 加入 Windows Defender 排除項目（避免即時掃描拖慢每次 450 MB 的快取重寫）
- 刪除 / 搬移著色器快取目錄（遊戲會自行重建）

**不注入、不改遊戲檔案/記憶體/封包/存檔**，與 ACE 的偵測範圍無關，不會被判定作弊。請**不要**在這台機器上使用 OptiScaler、ReShade 等注入類工具。

## 目錄結構 · BAT

```text
Start-Optimized.bat
Restore-Performance.bat
Performance-Monitor.bat
tools/
docs/
```

## BAT 工具快速開始

**首次使用（建議順序）：**

```powershell
# 1) 把快取目錄搬到其他硬碟（建議；提示時直接按 Enter 用建議的磁碟）
.\Start-Optimized.bat Move-Cache-to-Other-Drive

# 2) 安裝「登入自動修復」：清理軟體誤刪聯結後，下次登入自動恢復
.\Start-Optimized.bat Login-Healer -Install

# 3) 一次性系統設定（會跳出 UAC）
.\Start-Optimized.bat System-Setup

# 4) 以後每次玩遊戲：
.\Start-Optimized.bat
```

## Start-Optimized 選單

```
[1] 僅清理快取（不最佳化、不啟動遊戲）
[3] 最佳化 + 啟動遊戲（不清理）
[4] 僅套用最佳化（切電源計畫，不啟動遊戲）
[5] 啟動日服與 Foxo（使用原始碼安裝）
[6] 切換相容模式
[0] 離開
```

模式 3 會套用效能設定並啟動遊戲，遊戲處理程序的預設優先順序為「高」。

若偵測到多個用戶端，工具會啟動偵測結果中的第一個。也可用參數直接執行：

```powershell
.\Start-Optimized.bat -Mode 1 -DryRun  # 只預覽清理量
.\Start-Optimized.bat -DetectOnly      # 只列印偵測結果
```

| 參數 | 說明 |
|---|---|
| `-Mode 1/3/4/5/0` | 跳過選單直接執行對應模式 |
| `-DryRun` | 清理只預覽、不刪除 |
| `-WaitSeconds N` | 等待遊戲程序出現的最長秒數（預設 180） |
| `-Priority High/AboveNormal/Normal` | 遊戲處理程序優先權（預設 High） |
| `-ServerKey` | 指定 JP、TW 或 KR |
| `-CompatibilityMode` | 僅在這次執行時使用官方啟動器 |
| `-KeepLauncher` | 在相容模式下保留啟動器 |
| `-ShutdownWsl` | 順便關閉 WSL2 釋放記憶體 |

相容模式下，一鍵啟動與獨立效能最佳化都會保留日服啟動器。實測關閉啟動器時，遊戲也會一併結束。其他伺服器若也要保留啟動器，可指定 `-KeepLauncher`。

啟動前會檢查偵測到的用戶端與啟動檔案。在相容模式下，會分別顯示啟動器和遊戲處理程序的狀態。啟動失敗時，請依警告內容處理，再回到模式選單重試。Game DVR 的讀回檢查確認的是目前使用者的登錄值，無法確認正在進行的錄影是否已停止。

## 獨立清理腳本

只想單獨清理快取（不動效能設定、不啟動遊戲）：

```powershell
.\Start-Optimized.bat Clean-Cache          # 清理
.\Start-Optimized.bat Clean-Cache -DryRun  # 預覽
```

它會**自動偵測**：快取目錄（日服 `%TEMP%\YostarJP`、台服 `%TEMP%\manju` / `%TEMP%\manjuu`、韓服 `%TEMP%\nexon\AzurPromilia*`）、遊戲/啟動器是否在執行、以及已安裝用戶端位置（登錄檔 + 磁碟掃描，僅供顯示）。**沒有任何寫死的路徑。** 刪除快取是安全的：遊戲會重新產生，不影響帳號與存檔。若快取已搬到其他硬碟（是目錄聯結），清理只會清空內容、**保留聯結**。

## 各腳本一覽

遊戲執行時按兩下 `Performance-Monitor.bat`，預設取樣 5 分鐘，CSV 儲存在工具所在的資料夾。

| 腳本 | 用途 | 何時執行 |
|---|---|---|
| Start-Optimized | 最佳化並啟動遊戲 | 每次玩遊戲 |
| Clean-Cache | 只清快取 | 需要騰出空間時 |
| Optimize-Performance | 只做最佳化（不啟動遊戲） | 遊戲已在執行 / 已手動啟動時 |
| Restore-Performance | 還原電源計畫與優先權 | 玩完之後 |
| System-Setup | Defender 排除 + 關 Game DVR | 一次性（系統管理員） |
| Performance-Diagnostics | 取樣 CPU/記憶體/GPU | 卡頓排查時 |
| Cache-Monitor | 統計每次啟動的寫入量 | 想量化問題時 |
| Move-Cache-to-Other-Drive | 快取搬到其他硬碟 | 一次性 / 聯結遺失後 |
| Login-Healer | 登入自動重建聯結 | 一次性安裝 |

## 遊戲內設定建議（最重要）

- 若開啟 DLSS 後掉幀，可改試 FSR 或原生解析度搭配 TAA。每次只改一項，方便比較。
- 關閉自適應/動態解析度；
- 幀率上限鎖到螢幕更新率；遊戲內垂直同步關掉、改用驅動/G-Sync；
- 玩越久越卡 = 記憶體洩漏，**整個遊戲重開**最有效。

## 系統需求

- Windows 10 / 11（64 位元）
- Windows PowerShell 5.1（系統內建）
- 腳本為 **UTF-8 with BOM** 編碼，PowerShell 5.1 直接執行不會亂碼
- **Windows 11 說明**：完整支援。Modern Standby（S0）筆電可能沒有「高效能」電源計畫——腳本會自動改用「終極效能」或建立該計畫（需系統管理員）；若仍失敗，請到 設定 > 系統 > 電源 把「電源模式」設為「最佳效能」。
- 模式 3 與等待遊戲的獨立效能最佳化會在需要時要求系統管理員權限。僅清理、檢視偵測結果或切換電源計畫時，不會主動要求提高權限。

## 還原效能設定與快取位置

關閉遊戲與啟動器後，按兩下 `Restore-Performance.bat`。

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

偵測會掃登錄檔卸載資訊，以及各固定磁碟的 `YostarGames`、`AzurPromilia`、`Nexon` 資料夾。特殊安裝位置請先手動啟動遊戲，再執行 `.\Start-Optimized.bat Optimize-Performance` 補做最佳化。

**Q：快取又出現在 C 碟了？**

多半是清理軟體刪掉了目錄聯結。再執行一次 `.\Start-Optimized.bat Move-Cache-to-Other-Drive`，或安裝 `Login-Healer -Install` 讓系統在登入時自動修復。

**Q：如何全部還原？**

若要移除系統設定新增的 Defender 排除項目，請以系統管理員身分執行 `.\Start-Optimized.bat System-Setup -Remove`。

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
