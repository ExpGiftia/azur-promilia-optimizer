# 藍色星原 · 日服 Mac v1.1.0

支援搭載 Apple M 系列晶片的 Mac（ARM64），建議使用 M4 或更新機型。本次獨立繪圖測試使用 M4，遊戲內的實際表現仍待確認。

點右上角的地球圖示，選「繁體中文」即可切換介面。選「使用說明」可以開啟本頁。

## 遊戲內建 DLSS → DXMT → MetalFX

使用 Direct3D 11 的日服請先試 **DXMT 與「遊戲內建 DLSS」**。遊戲送出 DLSS 超解析度請求後，DXMT 會交由 Mac 的 MetalFX 處理。還要在遊戲的畫質設定開啟 DLSS，無須在 XXMI 內設定升頻。

DLSS 5 教學請到 Windows 版最佳化工具，點上方的「XXMI → 觀看教學」。

## 開始使用

1. 請使用搭載 Apple 晶片的 Mac、macOS 13 以上版本、Rosetta 與可信任的 CrossOver。本次使用 CrossOver 26.3。外部預覽需要 macOS 15.2 以上版本。請先核對 ZIP 的 SHA-256，解壓縮後開啟 Azur Promilia JP.app。本機建置僅採用臨時簽署，未經 Apple 公證。也可以檢閱原始碼後自行建置。
2. 請先確認帳號可以復原。訪客帳號尚未綁定前請勿登出。先正常結束遊戲與啟動器並暫停更新。
3. 開啟「日服聯動」，選擇 CrossOver.app 與含 cxbottle.conf 的原始日服容器。drive_c/YostarGames 或 drive_c 下應同時有 AZUPRO_JP/AzurPromiliaJP.exe 和 AZUPRO_JP_Gamelauncher/AZUPRO_JP_Gamelauncher.exe。
4. 在遊戲容器外解壓縮 [XXMI Launcher 2.5.0 免安裝版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0)，選取 Resources/Bin/XXMI Launcher.exe。有尚未完成的自動啟動工作時會停止聯動。套件未包含遊戲、啟動器、CrossOver 或 XXMI。
5. 「繪圖後端」選 DXMT，「升頻方式」選「遊戲內建 DLSS」。如需 Direct3D 12，改選 D3DMetal。按「檢查路徑」，接著按「啟動日服和 XXMI」。若只想準備副本，請按「一鍵部署」。
6. 在 Yostar 官方啟動器開始遊戲，進入畫質設定選取 DLSS 並套用。XXMI 管理器會獨立開啟。沒有 DLSS 選項時，可選用其他遊戲內建升頻方式，或試用外部預覽。

## 外部預覽與驗證

切換前請先結束遊戲和啟動器。「XXMI 聯動 · 外部 MetalFX」會關閉遊戲內 DLSS 轉接。進入遊戲後，按「選擇日服視窗」選取遊戲畫面。獨立預覽會將整個視窗連同介面放大 1.5 倍，請在原視窗操作。若畫面全黑或內容受保護，請關閉預覽。工具不儲存或上傳畫面。

「GPU 自我測試」使用合成圖。「驗證結果」為 M4 獨立測試紀錄，尚未確認遊戲內的 DLSS 選單、登入、進入世界、真實畫面與幀率。預覽幀率只能反映預覽視窗的呈現頻率。

## 容器與更新

首次使用 Win11 64 位元範本，在同一個 APFS 磁碟區建立 PromiliaJP-FX-* 副本。預設開啟 MSync 與高解析度模式（192 DPI）。四種組合共用副本，變更 MSync 或 DPI 會另建一份。副本與原容器各自更新，請預留磁碟空間。

移除應用程式後會保留容器。清理前請先備份登入資料，按「顯示部署位置」確認副本所在位置，並保留原始容器。

## 原版工具

舊版 beta.7 的獨立功能沿用原本的容器。可選用現有安裝位置，或在同一個 APFS 磁碟區準備兩個日服資料夾。新建容器須保留至少 12 GiB 及後續更新空間。依序按「檢查」、「部署容器」、「開啟啟動器」。若已有容器可略過部署。

舊版 DXMT 備份僅供舊版使用，Unity 快取仍可寫入。舊版移除功能只處理 beta.7 專用容器，包含登入資料及著色器快照。分享診斷紀錄前請移除個人路徑和帳號資料。
