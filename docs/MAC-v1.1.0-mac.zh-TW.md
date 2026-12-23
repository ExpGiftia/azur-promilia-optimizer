# 藍色星原 · 日服 Mac v1.1.0

[日本語](MAC-v1.1.0-mac.ja.md) · [简体中文](MAC-v1.1.0-mac.zh-CN.md) · [繁體中文](MAC-v1.1.0-mac.zh-TW.md) · [English](MAC-v1.1.0-mac.md)

**Mac 版 · Build 12**

支援搭載 Apple M 系列晶片的 Mac（ARM64），建議使用 M4 或更新機型。本次獨立繪圖測試使用 M4，遊戲內的實際表現仍待確認。

## 本版更新

- 從右上角的「語言」選擇繁體中文、簡体中文、日本語或 English。「使用說明」也會切換為您選擇的語言。您可以直接閱讀[繁體中文說明](../tools/mac-test-kit/README.zh-TW.md)。
- 在「日服聯動」分別選擇「繪圖後端」和「升頻方式」。使用 Direct3D 11 時，建議先試 **DXMT 搭配「遊戲內建 DLSS」**。如需 Direct3D 12，請改用 D3DMetal。
- 按「啟動日服和 XXMI」後，Yostar 官方啟動器與 XXMI 管理器會分別開啟。請從 Yostar 手動開始遊戲。XXMI 使用獨立容器，這一版也調整了啟動時的字型初始化流程。

## 安裝與設定

請準備 macOS 13 或以上版本、Rosetta、CrossOver，以及已安裝日服遊戲和官方啟動器的容器。外部預覽需要 macOS 15.2 或以上版本。套件未包含遊戲、官方啟動器、CrossOver 或 XXMI。

1. 核對 `Azur-Promilia-JP-v1.1.0-mac-arm64.zip` 的 SHA-256 後解壓縮。應用程式僅採用本機臨時簽署，未經 Apple 公證。
2. 暫停更新，正常結束遊戲與啟動器。在日服容器外解壓縮 [XXMI Launcher 2.5.0 免安裝版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，在「XXMI 管理器」選取 `Resources/Bin/XXMI Launcher.exe`。
3. 初次設定會在相同的 APFS 磁碟區建立副本，預設開啟 MSync 與高解析度模式（192 DPI）。四種組合共用副本。變更 MSync 或 DPI 會另建一份。原始容器與副本各自更新。
4. 如果遊戲的畫質設定提供 DLSS，請選取並套用。DXMT 會將支援的升頻要求交由 MetalFX 處理。若想使用外部預覽，請先結束遊戲與啟動器，改選「XXMI 聯動 · 外部 MetalFX」。進入遊戲後選取視窗，預覽會將整個畫面連同介面放大 1.5 倍。請在原視窗操作。

DLSS 5 教學請至 Windows 版最佳化工具上方的「XXMI」查看。

## M4 驗證結果

Apple M4 · macOS 27.2.1（26B131）· CrossOver 26.3

| 繪圖後端 | 升頻方式 | 獨立測試結果 |
| --- | --- | --- |
| DXMT | 遊戲內建 DLSS 介面 | 720p → 1080p，成功讀回紅、綠像素值 |
| DXMT | 外部 MetalFX | 已關閉遊戲內轉接，測試影像放大成功 |
| D3DMetal | 遊戲內建 DLSS 介面 | 720p → 1080p，成功讀回紅、綠像素值 |
| D3DMetal | 外部 MetalFX | 已關閉遊戲內轉接，測試影像放大成功 |

四組皆已檢查 MSync、192 DPI 與 Direct3D 11 像素讀回。DLSS 介面測試採用合成影像。實機已確認 Yostar 啟動器與 XXMI 程序，遊戲內的 DLSS 選項、登入、實際遊玩、幀率、實際遊戲畫面預覽及快取能否重複使用仍待確認。

移除應用程式後會保留容器。清理前請先確認帳號可以復原，按「顯示部署位置」核對副本所在位置。[重現測試的步驟（英文）](../tools/mac-test-kit/PROBES.md)
