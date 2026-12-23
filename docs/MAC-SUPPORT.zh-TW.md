# Mac 相容性測試與回報方式

[English](MAC-SUPPORT.md) · [日本語](MAC-SUPPORT.ja.md) · [繁體中文](MAC-SUPPORT.zh-TW.md) · [简体中文](MAC-SUPPORT.zh-CN.md)

Mac 版工具支援 Apple M 系列，建議使用 M4 或更新機型。日服請參閱 [Mac v1.1.0 使用說明](../tools/mac-test-kit/README.zh-TW.md)。M4 的四種組合皆已通過獨立繪圖測試，尚未確認能否登入及實際遊玩。[安裝需求與測試結果](MAC-v1.1.0-mac.zh-TW.md)

## 先前的 Boot Camp 與 CrossOver 測試紀錄

早期預覽版徵求使用 Intel Mac 的玩家，協助確認在 Boot Camp 安裝的 Windows 10 中，各地區的官方啟動器能否進入登入畫面。各機型的相容性仍待實測，最佳化工具請使用 Windows 穩定版。

Apple 晶片機型無法使用 Boot Camp。先前在 ARM 環境測試時出現 ACE 錯誤 `1-1811-0`，使用 Rosetta 2 測試也未能啟動遊戲。

2026-12-05 補測了第三方補丁版 CrossOver：ACE 架構檢查確實通過（沒有 `1-1811-0`），遊戲進程啟動、Unity 與 SDK 初始化完成，但畫面持續全黑超過 20 分鐘、進程仍以 30–34 % CPU 空轉、Vulkan 實例被銷毀，始終沒有登入畫面。此配置**不穩定、不建議使用**，詳見[實驗記錄](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0-mac/docs/MAC-WINE-2026-12-05.md)。

## 測試與記錄

1. 在 Boot Camp 的 Windows 10 中，使用對應地區的官方啟動器啟動遊戲。請記下能否進入登入畫面；若出現錯誤，請保留第一則錯誤訊息和發生時間。
2. 解壓縮 ZIP，在[收集指令碼](bootcamp-capture.ps1)所在的資料夾開啟 PowerShell，執行下方指令。程式會每 5 秒記錄一次處理程序，持續 10 分鐘。

   ```powershell
   powershell -File .\bootcamp-capture.ps1 -WatchMinutes 10
   ```

3. 結果會存到桌面的 `promilia-bootcamp-<時間戳記>` 資料夾。如需同時擷取螢幕畫面，請在指令末端加上 `-Screenshot`。

## 回報資料

請在本儲存庫的 Issues 附上遊戲地區、Mac 機型、CPU、GPU、顯示記憶體、記憶體、macOS 版本、Windows 組建編號（`winver`）、顯示卡驅動程式版本及啟動結果。附上同一時段的記錄檔或錯誤畫面前，請先遮蔽使用者名稱、個人路徑及畫面中的私人資訊。
