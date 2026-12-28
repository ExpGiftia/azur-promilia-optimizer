# Azur Promilia JP · Mac v2.3.2 · Build 14

啟動時會核對簽章清單和 App 內的資源。若檢查失敗，請重新解壓縮官方檔案並替換整個 App。自我檢查不會檢查遊戲或 XXMI。這次也修正了啟用幀時間記錄後，Yostar 啟動器可能無法啟動的問題。 如果 macOS 記錄隱藏了逐幀間隔，對應的統計欄位會留空。

Mac 日服可建立 Wine 修復副本或沿用現有修復容器，另可記錄幀時間與快取變化。標準 CrossOver 已通過四組獨立測試。Wine 修復模式只提供外部 MetalFX 預覽。登入、進入地圖及實際幀率仍待確認。

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [使用說明](../tools/mac-test-kit/README.zh-TW.md)

## 2.3.2 · Wine 修復與量測

標準 CrossOver 仍可使用四種組合。若遊戲程序啟動後沒有視窗，請選「建立修復副本」。需要安裝於 /Applications 的 CrossOver 26.3（26.3.0.39832）、macOS 14 以上、Apple 的 Python 3.9 以上及 [DXMT 0.81](https://github.com/3Shain/dxmt/releases/tag/v0.81)。請將原始 dxmt-v0.81.tar.gz 放到下載資料夾，選取原始日服容器與 XXMI，檢查路徑後部署。工具會使用隨附的 Wine 11 修復元件及本機檔案建立獨立的 DXMT 容器，名稱以 -W13 結尾。修復模式僅提供外部 MetalFX 預覽。下方遊戲內 DLSS 的說明僅適用於標準 CrossOver。

已有修復環境時，請選取該容器及「沿用修復容器」。遊戲會存入原有設定及登入資料所在的容器。切回 CrossOver 時請選回原始容器，保留舊副本。建立副本時不移轉登入資料。

啟動前開啟「記錄幀時間與快取變化」，畫面會顯示 Metal HUD。正常結束後請按「檢視紀錄」。frames.csv 僅記錄遊戲程序的 Metal 畫面呈現間隔。result.json 中 game_fps 或 p99_ms 為空時，代表沒有可用資料。preview-*.csv 分開記錄視窗和預覽更新間隔，不代表遊戲幀率。

請以相同版本、畫質和設定正常啟動兩次。previous_exit_to_start 比較上次結束與本次啟動，launch_to_exit 比較啟動前後。Unity .spcb 與共用 DXMT 資料庫及 WAL 分開記錄。檔案保留不代表快取命中或省去編譯。量測只讀取快取，計算檔案指紋時會增加磁碟讀取量。

支援搭載 Apple M 系列晶片的 Mac（ARM64），建議使用 M4 或更新機型。本次獨立繪圖測試使用 M4，遊戲內的實際表現仍待確認。

點右上角的地球圖示，選「繁體中文」即可切換介面。選「使用說明」可以開啟本頁。
