# 藍色星原 PC 最佳化工具（國際服）

> **Windows 預設仍可能顯示發行者不受信任。** 這是自我簽署憑證的信任限制。工具不會變更 Windows 憑證的信任設定。
>
> 若要讓目前的 Windows 使用者信任此簽章，請先核對憑證的 SHA-256，再視需要手動匯入。 [驗證及信任自我簽署憑證](docs/SIGNING.tw.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

一鍵啟動與獨立效能最佳化都會保留日服啟動器。實測關閉啟動器時，遊戲也會一併結束。

## 這個版本的變更

- 按兩下 `Start-Optimized.bat` 開啟工具清單，輸入 **1** 進入模式選單。
- 清理或最佳化完成後會回到模式選單，輸入 **0** 可返回上一層。
- 使用 `Restore-Performance.bat` 可還原電源計畫、遊戲處理程序的優先順序和快取位置。

## 快速開始

完整解壓縮 ZIP 後執行 `Start-Optimized.bat`。在模式選單輸入 **1** 僅清理快取，輸入 **2** 則依序清理、最佳化並啟動遊戲。

## 支援伺服器

- **日服（Yostar）** 已在實機驗證
- **台服（JIMI）** 支援社群回報的兩種快取資料夾
- **韓服（Nexon）** 支援自動偵測快取資料夾，尚未經實機驗證

需要 Windows 10 或 11，以及 Windows PowerShell 5.1。詳細操作請見 [繁體中文 README](README.zh-TW.md)。

- 授權：程式碼採用 [PolyForm Noncommercial 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md)，文件採用 [CC BY-SA 4.0](LICENSE)。

v1.0.1 提供英文、日文與繁體中文獨立套件，每種語言皆可選擇 ZIP 或 7z 格式。 [v1.0.1 Release](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1)
