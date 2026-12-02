> **Windows 預設仍可能顯示發行者不受信任。** 此版本使用自我簽署憑證，不會變更 Windows 信任設定。請先驗證憑證，再自行匯入。 [憑證驗證說明](docs/SIGNING.tw.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 本版變更

- 預設會使用 `-start=azurpromilia_launcher` 直接啟動遊戲，再次按下按鈕時會沿用已在執行的遊戲處理程序。
- 如需更新或登入，請在「設定」開啟「相容模式（使用官方啟動器）」。也可以在 BAT 模式選單輸入 **6** 切換同一項設定。相容模式會保留日服啟動器。
- 「螢幕翻譯」可單獨啟動 Foxo v0.2.0。首次使用時會引導您安裝，並記住 `Foxo.exe` 所在的資料夾。
- 最佳化及還原時會依執行檔路徑辨識遊戲處理程序，也能辨識台服的 `AzurPromiliaTW.exe`。
- 繁體中文腳本已補齊快取監控的操作說明及取樣摘要。

## 快速開始

將對應語言的 ZIP 或 7z 完整解壓縮至可寫入的資料夾，再開啟 `Optimizer.exe`。如需回報問題，請展開執行記錄右上角的選單並匯出記錄，附上伺服器、重現步驟與錯誤碼。附檔前請先檢查記錄中的個人路徑。

[操作說明 · v2.0.0-beta.1](docs/GUI-v2.0.0-beta.1.zh-TW.md)
