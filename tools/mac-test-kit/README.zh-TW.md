# 藍色星原 · 日服 Mac v2.3.2

啟動時會核對簽章清單和 App 內的資源。若檢查失敗，請重新解壓縮官方檔案並替換整個 App。自我檢查不會檢查遊戲或 XXMI。這次也修正了啟用幀時間記錄後，Yostar 啟動器可能無法啟動的問題。 如果 macOS 記錄隱藏了逐幀間隔，對應的統計欄位會留空。

## 2.3.2 · Wine 修復與量測

標準 CrossOver 仍可使用四種組合。若遊戲程序啟動後沒有視窗，請選「建立修復副本」。需要安裝於 /Applications 的 CrossOver 26.3（26.3.0.39832）、macOS 14 以上、Apple 的 Python 3.9 以上及 [DXMT 0.81](https://github.com/3Shain/dxmt/releases/tag/v0.81)。請將原始 dxmt-v0.81.tar.gz 放到下載資料夾，選取原始日服容器與 XXMI，檢查路徑後部署。工具會使用隨附的 Wine 11 修復元件及本機檔案建立獨立的 DXMT 容器，名稱以 -W13 結尾。修復模式僅提供外部 MetalFX 預覽。下方遊戲內 DLSS 的說明僅適用於標準 CrossOver。

已有修復環境時，請選取該容器及「沿用修復容器」。遊戲會存入原有設定及登入資料所在的容器。切回 CrossOver 時請選回原始容器，保留舊副本。建立副本時不移轉登入資料。

啟動前開啟「記錄幀時間與快取變化」，畫面會顯示 Metal HUD。正常結束後請按「檢視紀錄」。frames.csv 僅記錄遊戲程序的 Metal 畫面呈現間隔。result.json 中 game_fps 或 p99_ms 為空時，代表沒有可用資料。preview-*.csv 分開記錄視窗和預覽更新間隔，不代表遊戲幀率。

請以相同版本、畫質和設定正常啟動兩次。previous_exit_to_start 比較上次結束與本次啟動，launch_to_exit 比較啟動前後。Unity .spcb 與共用 DXMT 資料庫及 WAL 分開記錄。檔案保留不代表快取命中或省去編譯。量測只讀取快取，計算檔案指紋時會增加磁碟讀取量。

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
