## 藍色星原 · 日服 · Mac v1.1.0

[藍色星原 · 日服 · Mac v1.1.0](docs/MAC-v1.1.0-mac.zh-TW.md) · [下載 Mac 版](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) · [Windows 版請至主分支](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/main/RELEASE-NOTES.zh-TW.md)

> Mac 版工具支援 Apple M 系列，建議使用 M4 或更新機型。日服請參閱 [Mac v1.1.0 使用說明](tools/mac-test-kit/README.zh-TW.md)。M4 的四種組合皆已通過獨立繪圖測試，尚未確認能否登入及實際遊玩。[安裝需求與測試結果](docs/MAC-v1.1.0-mac.zh-TW.md)

<details><summary>歷史文件 · Windows v2.2.3</summary>

## v2.2.3

修正了已找到日服遊戲，卻找不到或無法啟動官方啟動器的問題。

> **Windows 預設仍可能顯示發行者不受信任。** 此版本使用自我簽署憑證，不會變更 Windows 信任設定。請先驗證憑證，再自行匯入。 [憑證驗證說明](docs/SIGNING.tw.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 本版變更

- 日服遊戲和啟動器分別安裝在同一層的兩個資料夾時，現在可以找到對應的啟動器。若 Windows 未記錄安裝路徑，也會透過已登錄的啟動器位置尋找遊戲。
- 官方啟動器需要系統管理員權限時，Windows 會顯示確認視窗。取消後會回到最佳化工具。若只安裝了日服遊戲本體，也能在直接啟動模式下偵測到遊戲。
- 韓服啟動指令碼也會在所選遊戲執行檔的資料夾內尋找 NexonLauncher.exe。

## 快速開始

將對應語言的 ZIP 完整解壓縮至可寫入的資料夾，再開啟 `Optimizer.exe`。如需回報問題，請展開執行記錄右上角的選單並匯出記錄，附上伺服器、重現步驟與錯誤碼。附檔前請先檢查記錄中的個人路徑。

[操作說明 · v2.0.0](docs/GUI-v2.0.0.zh-TW.md)

</details>
