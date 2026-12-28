import Foundation

enum UILanguage {
    static let supported = ["zh-Hans", "zh-Hant", "ja", "en"]
    static let preference = "JP.ui.language"
    static func resolve(_ requested: String, preferred: [String] = Locale.preferredLanguages) -> String {
        if supported.contains(requested) { return requested }
        for value in preferred {
            let parts=value.lowercased().replacingOccurrences(of:"_",with:"-").split(separator:"-")
            switch parts.first {
            case "zh":
                if parts.contains("hans") { return "zh-Hans" }
                return parts.contains(where:{["hant","hk","tw","mo"].contains(String($0))}) ? "zh-Hant" : "zh-Hans"
            case "ja": return "ja"
            case "en": return "en"
            default: continue
            }
        }
        return "en"
    }
    static var current: String {
        resolve(UserDefaults.standard.string(forKey:preference) ?? "auto")
    }
    static var guide: String {
        switch current {
        case "zh-Hans": return "README.zh-CN"
        case "zh-Hant": return "README.zh-TW"
        case "ja": return "README.ja"
        default: return "README.en"
        }
    }
}

func L(_ key: Message, _ values: Any...) -> String {
    let language=UILanguage.current
    let index=UILanguage.supported.firstIndex(of:language) ?? 3
    var text=key.strings[index]
    for (i,value) in values.enumerated() {
        text=text.replacingOccurrences(of:"{\(i)}",with:String(describing:value))
    }
    return text
}

// Each row follows UILanguage.supported. Technical log lines remain verbatim.
enum Message: CaseIterable {
    case cacheDelta
    case noFrames
    case fixSR
    case wineReuse
    case wineClone
    case wineNote
    case wineKeep
    case wineOKHint
    case wineOK
    case wineError
    case measure
    case reports
    case measureHint
    case measureError
    case badRelease
    case chooseRuntime
    case chooseBottle
    case chooseManager
    case managerOutside
    case managerPending
    case creating
    case managerCreate
    case processCheck
    case pathsOK
    case jpOpen
    case jpIdle
    case managerOpen
    case managerIdle
    case quitJP
    case quitOther
    case linkedManager
    case managerIncomplete
    case missingManagerProcess
    case missingJPProcess
    case jpReused
    case jpStarted
    case managerReused
    case managerStarted
    case startGame
    case independent
    case captureOS
    case checking
    case unselected
    case browse
    case jpTitle
    case hardware
    case missingRuntime
    case jpBottle
    case manager
    case backend
    case scaling
    case internalSR
    case externalSR
    case highDPI
    case deploy
    case pair
    case paths
    case cloneHint
    case pickWindow
    case gpuTest
    case showCopy
    case pipeline
    case flow
    case selectDXMT
    case choosePath
    case fromYostar
    case pairHint
    case enableDLSS
    case menuHint
    case missingDLSS
    case alternatives
    case windowsGuide
    case jpOnly
    case cxGuide
    case goSetup
    case compat
    case independentTest
    case readback
    case pass
    case srTest
    case externalTest
    case device
    case unavailable
    case available
    case limits
    case testHow
    case checkSR
    case checkExternal
    case cxDocs
    case bridge
    case external
    case timeout
    case exitError
    case syncFail
    case dpiFail
    case dpiMismatch
    case original
    case parent
    case locked
    case foreign
    case reused
    case quitFirst
    case space
    case newBottle
    case noConfig
    case dpiConfig
    case unsupportedLink
    case cloneError
    case verifyJP
    case deployed
    case windowSize
    case scaler
    case texture
    case buffer
    case setupGPU
    case encoder
    case sample
    case command
    case probe
    case pixels
    case game
    case launcher
    case black
    case closed
    case cancelled
    case wrongWindow
    case gone
    case frameCache
    case waiting
    case defaultDXMT
    case compare
    case chooseTrusted
    case pickCX
    case pickSource
    case changed
    case deployOK
    case ended
    case trashed
    case readyReport
    case verifiedSetup
    case starting
    case checkFiles
    case active
    case done
    case failed
    case chooseLocation
    case browseLegacy
    case brand
    case jpClient
    case beta
    case installation
    case bottle
    case createBeta
    case refresh
    case source
    case reuse
    case parentFolder
    case sessionGraphics
    case writable
    case details
    case tools
    case report
    case finder
    case feedback
    case trashBeta
    case check
    case openLauncher
    case deployLegacy
    case localDetails
    case privacy
    case trashQuestion
    case cancel
    case trash
    case trashDetail
    case mode
    case intro
    case setup
    case results
    case legacy
    case on
    case off
    case metrics
    case bridgeHint
    case externalHint
    case language
    case jpTag
    case guide
    case originalLog
    case auto
    case guideMissing
    var strings: [String] {
        switch self {
        case .cacheDelta:
            return ["{0} 跨启动 · 保留 {1} · 元数据变化 {2} · 内容变化 {3} · 消失 {4} · 新增 {5}","{0} 跨啟動 · 保留 {1} · 中繼資料變更 {2} · 內容變更 {3} · 消失 {4} · 新增 {5}","{0} 前回終了時との比較 · 同一 {1} · 属性のみ {2} · 内容変更 {3} · 消失 {4} · 新規 {5}","{0} since last exit · unchanged {1} · metadata {2} · changed {3} · missing {4} · new {5}"]
        case .noFrames:
            return ["最近一次记录暂无可用的游戏帧时间。","最近一次紀錄尚無可用的遊戲幀時間。","直近の記録にはまだゲームのフレーム時間がありません。","No game frame times available for the latest session."]
        case .fixSR:
            return ["Wine 修复模式仅提供 DXMT 和外部 MetalFX 预览。","Wine 修復模式僅提供 DXMT 和外部 MetalFX 預覽。","Wine 修正モードでは DXMT と外部 MetalFX プレビューのみご利用いただけます。","Wine repair mode offers DXMT with external MetalFX preview only."]
        case .wineReuse:
            return ["沿用修复容器","沿用修復容器","修正済みを使用","Use fixed bottle"]
        case .wineClone:
            return ["新建修复副本","建立修復副本","修正を適用して複製","Clone with fix"]
        case .wineNote:
            return ["新建副本需将 dxmt-v0.81.tar.gz 放入下载文件夹。沿用模式请选择已修复的日服容器。需 CrossOver 26.3 和 Python 3.9+。","建立副本前請將 dxmt-v0.81.tar.gz 放入下載資料夾。沿用時請選擇已修復的容器。需 CrossOver 26.3 與 Python 3.9 以上。","新規作成には dxmt-v0.81.tar.gz を「ダウンロード」に保存してください。既存の修正済みボトルも選べます。CrossOver 26.3 と Python 3.9 以降が必要です。","For a new copy, save dxmt-v0.81.tar.gz in Downloads. To reuse a fix, select its bottle. Requires CrossOver 26.3 and Python 3.9+."]
        case .wineKeep:
            return ["沿用容器中的同步、分辨率和限帧设置。XXMI 仍在独立容器中打开。","沿用容器的同步、解析度與幀率上限設定。XXMI 仍會在獨立容器中開啟。","同期、解像度、フレームレートの上限は現在の設定を引き継ぎます。XXMI は別のボトルで開きます。","Keeps sync, DPI and frame cap settings. XXMI still opens in its own bottle."]
        case .wineOKHint:
            return ["游戏会在选中的容器里保存数据。启动后请在 Yostar 中手动开始。","遊戲會將資料存入選取的容器。請在 Yostar 中手動開始。","ゲームのデータは選択したボトルに保存されます。Yostar で「スタート」を押してください。","The game saves in the selected bottle. Press Start in Yostar."]
        case .wineOK:
            return ["本机 Wine 修复检查通过 · DXMT 0.81","本機 Wine 修復檢查通過 · DXMT 0.81","修正済みの Wine を確認しました · DXMT 0.81","Local Wine fix verified · DXMT 0.81"]
        case .wineError:
            return ["未能验证 Wine 修复。请检查修复容器、运行时版本和 Python。","無法驗證 Wine 修復。請檢查修復容器、執行環境版本及 Python。","修正済みの Wine を確認できません。ボトルと実行環境のバージョン、Python をご確認ください。","Could not verify the Wine fix. Check the repaired bottle, runtime versions and Python."]
        case .measure:
            return ["记录帧时间和缓存变化","記錄幀時間與快取變化","フレーム時間とキャッシュの変化を記録","Record frame times and cache changes"]
        case .reports:
            return ["查看记录","檢視紀錄","記録を開く","Open reports"]
        case .measureHint:
            return ["启动时开启 Metal HUD。退出后查看帧时间和缓存对照。需要 Python 3.9+。","啟動時開啟 Metal HUD。結束後可查看幀時間與快取比對結果。需要 Python 3.9 以上。","起動時に Metal HUD が有効になります。終了後に記録をご確認ください。Python 3.9 以降が必要です。","Enables Metal HUD at launch. Check timing and cache reports after quitting. Requires Python 3.9+."]
        case .badRelease:
            return ["应用完整性检查失败。请重新解压官方安装包，使用完整的应用。","App 完整性檢查失敗。請重新解壓縮官方安裝包，使用完整的 App。","アプリの検証に失敗しました。公式の ZIP ファイルをもう一度展開し、アプリを丸ごと入れ直してください。","App verification failed. Extract a fresh copy of the entire app from the official ZIP."]
        case .measureError:
            return ["准备采集失败，请检查 Python 和容器路径。","無法準備擷取，請檢查 Python 與容器路徑。","記録の準備ができません。Python とボトルの場所をご確認ください。","Could not prepare recording. Check Python and the bottle path."]
        case .guideMissing:
            return ["未找到使用说明，请重新解压完整安装包。", "找不到使用說明，請重新解壓縮完整套件。", "ガイドが見つかりません。ZIP ファイル全体をもう一度展開してください。", "The guide is missing. Extract the full ZIP again."]
        case .chooseRuntime:
            return ["请先选择有效的 CrossOver.app", "請選擇有效的 CrossOver.app。", "有効な CrossOver.app を選択してください。", "Choose a valid CrossOver.app."]
        case .chooseBottle:
            return ["请选择包含日服游戏和 Yostar 官方启动器的 CrossOver 容器", "請選擇含日服遊戲和 Yostar 官方啟動器的 CrossOver 容器。", "日本版のゲームと Yostar 公式ランチャーが入った CrossOver ボトルを選択してください。", "Choose the CrossOver bottle containing the JP game and the official Yostar launcher."]
        case .chooseManager:
            return ["请选择便携版 Resources/Bin/XXMI Launcher.exe", "請選擇免安裝版的 Resources/Bin/XXMI Launcher.exe。", "ポータブル版の Resources/Bin/XXMI Launcher.exe を選択してください。", "Select Resources/Bin/XXMI Launcher.exe in the portable package."]
        case .managerOutside:
            return ["请将 XXMI 放在日服容器外", "請將 XXMI 放在日服容器外。", "XXMI は日本版のボトルとは別の場所に置いてください。", "Keep XXMI outside the JP bottle."]
        case .managerPending:
            return ["XXMI 有未完成的自动启动任务。请另选干净的便携包。", "XXMI 有未完成的自動啟動工作。請選擇重新解壓縮的免安裝版。", "XXMI の自動起動が完了していません。新しく展開したポータブル版を選択してください。", "XXMI has a pending task. Select a fresh portable copy."]
        case .creating:
            return ["容器创建尚未完成，请稍后检查", "正在建立容器，請稍後再確認。", "ボトルを作成しています。しばらくしてからご確認ください。", "The bottle is still being created. Check again shortly."]
        case .managerCreate:
            return ["无法创建独立的 XXMI 容器", "無法建立 XXMI 專用容器。", "XXMI 専用ボトルを作成できませんでした。", "Could not create the XXMI bottle."]
        case .processCheck:
            return ["无法核对已运行的进程", "無法確認執行中的程序。", "実行中のプロセスを確認できませんでした。", "Could not check running processes."]
        case .pathsOK:
            return ["日服和 XXMI 路径已验证", "已確認日服和 XXMI 的路徑。", "日本版と XXMI のパスを確認しました。", "JP and XXMI paths verified."]
        case .jpOpen:
            return ["日服进程已开", "日服已啟動", "日本版のプロセスを検出", "JP is running"]
        case .jpIdle:
            return ["日服待启动", "日服尚未啟動", "日本版は未起動", "JP is idle"]
        case .managerOpen:
            return ["XXMI 已开", "XXMI 已啟動", "XXMI は起動済み", "XXMI is running"]
        case .managerIdle:
            return ["XXMI 待启动", "XXMI 尚未啟動", "XXMI は未起動", "XXMI is idle"]
        case .quitJP:
            return ["日服已运行。要切换超分或后端，请先正常退出游戏及启动器。", "切換前請先正常結束日服遊戲與啟動器。", "日本版が起動しています。設定を切り替える前にゲームとランチャーを終了してください。", "Quit the JP game and launcher before switching graphics settings."]
        case .quitOther:
            return ["请正常退出其他日服启动器，再启动隔离副本。", "請先結束其他日服啟動器，再啟動獨立副本。", "別の日本版ランチャーを終了してから、専用ボトルで起動してください。", "Close the other JP launcher before starting the isolated copy."]
        case .linkedManager:
            return ["不能使用链接作为 XXMI 容器", "XXMI 容器不能使用符號連結。", "XXMI のボトルにはシンボリックリンクを使用できません。", "The XXMI bottle cannot be a symbolic link."]
        case .managerIncomplete:
            return ["XXMI 独立容器不完整", "XXMI 專用容器不完整。", "XXMI 専用ボトルの作成が完了していません。", "The XXMI bottle is incomplete."]
        case .missingManagerProcess:
            return ["未检测到 XXMI 进程，请检查便携包和 CrossOver", "未偵測到 XXMI，請檢查免安裝版與 CrossOver。", "XXMI が見つかりません。ポータブル版と CrossOver をご確認ください。", "XXMI was not detected. Check the portable package and CrossOver."]
        case .missingJPProcess:
            return ["未检测到日服启动器，请检查容器", "未偵測到日服啟動器，請檢查容器。", "日本版のランチャーが見つかりません。ボトルをご確認ください。", "The JP launcher was not detected. Check the bottle."]
        case .jpReused:
            return ["已复用日服进程", "沿用已啟動的日服", "起動中の日本版を使用します", "Using the running JP client"]
        case .jpStarted:
            return ["已启动日服启动器", "已開啟日服啟動器", "日本版ランチャーを起動しました", "JP launcher started"]
        case .managerReused:
            return ["已复用 XXMI 进程", "沿用已啟動的 XXMI", "起動中の XXMI を使用します", "Using the running XXMI manager"]
        case .managerStarted:
            return ["已启动 XXMI 进程", "已啟動 XXMI", "XXMI を起動しました", "XXMI started"]
        case .startGame:
            return ["。请在官方窗口选择开始游戏。", "。請在官方啟動器開始遊戲。", "。公式ランチャーからゲームを開始してください。", ". Start the game in the official launcher."]
        case .independent:
            return ["仅打开两个独立程序。请在 Yostar 官方窗口内开始游戏。", "兩個程式會分別開啟。請從 Yostar 開始遊戲。", "二つのアプリを別々に開きます。ゲームは Yostar から開始してください。", "Both apps open separately. Start the game in Yostar."]
        case .captureOS:
            return ["选择单个日服窗口需要 macOS 15.2 或更高版本", "選擇單一視窗需要 macOS 15.2 或以上版本。", "ウィンドウの選択には macOS 15.2 以降が必要です。", "Selecting one window requires macOS 15.2 or later."]
        case .checking:
            return ["正在检查…", "正在檢查…", "確認中です…", "Checking…"]
        case .unselected:
            return ["尚未选择", "尚未選擇", "未選択", "Not selected"]
        case .browse:
            return ["选择…", "選擇…", "選択…", "Choose…"]
        case .hardware:
            return ["Apple M 系列 Mac · 推荐 M4 及以上", "Apple M 系列 Mac · 建議使用 M4 或更新機型", "Apple M シリーズ搭載の Mac 向け（M4 以降を推奨）", "Apple M-series Mac · M4 or newer recommended"]
        case .jpTitle:
            return ["蓝色星原 · 日服", "藍色星原 · 日服", "アズールプロミリア · 日本版", "Azur Promilia · JP"]
        case .missingRuntime:
            return ["未找到 CrossOver.app", "找不到 CrossOver.app", "CrossOver.app が見つかりません", "CrossOver.app not found"]
        case .jpBottle:
            return ["日服容器", "日服容器", "日本版のボトル", "JP bottle"]
        case .manager:
            return ["XXMI 管理器", "XXMI 管理器", "XXMI 本体", "XXMI manager"]
        case .backend:
            return ["图形后端", "繪圖後端", "描画方式", "Graphics backend"]
        case .scaling:
            return ["超分路线", "升頻方式", "拡大方式", "Upscaling"]
        case .internalSR:
            return ["游戏内 DLSS 超分", "遊戲內建 DLSS", "ゲーム内 DLSS", "In-game DLSS SR"]
        case .externalSR:
            return ["XXMI 联动 · 外部 MetalFX", "XXMI 聯動 · 外部 MetalFX", "XXMI 連携 · 外部 MetalFX", "XXMI · External MetalFX"]
        case .highDPI:
            return ["高分辨率模式 · 192 DPI", "高解析度模式 · 192 DPI", "高解像度モード · 192 DPI", "High resolution · 192 DPI"]
        case .deploy:
            return ["一键部署", "一鍵部署", "セットアップ", "Set up"]
        case .pair:
            return ["启动日服和 XXMI", "啟動日服和 XXMI", "日本版と XXMI を起動", "Open JP and XXMI"]
        case .paths:
            return ["检查路径", "檢查路徑", "パスを確認", "Check paths"]
        case .cloneHint:
            return ["首次部署在原容器旁建 APFS 副本。更改 MSync 或 DPI 会建另一份副本。切换路线请先退出日服和启动器。", "首次會在原容器旁建立 APFS 副本。變更 MSync 或 DPI 會另外建立副本。切換前請先結束遊戲和啟動器。", "初回は元のボトルと同じ場所に APFS のクローンを作成します。MSync または DPI を変更すると、別のクローンが作成されます。切り替える前にゲームとランチャーを終了してください。", "Setup creates an APFS copy next to the original. Changing MSync or DPI creates another copy. Quit the game and launcher before switching."]
        case .pickWindow:
            return ["选择日服窗口 · 1.5×", "選擇日服視窗 · 1.5 倍", "ウィンドウを選択 · 1.5 倍", "Pick JP window · 1.5×"]
        case .gpuTest:
            return ["GPU 自检", "GPU 自我測試", "GPU テスト", "Test GPU"]
        case .showCopy:
            return ["查看部署目录", "顯示部署位置", "保存先を表示", "Show copy"]
        case .pipeline:
            return ["游戏内 DLSS 超分 → DXMT → MetalFX", "遊戲內建 DLSS → DXMT → MetalFX", "ゲーム内 DLSS → DXMT → MetalFX", "In-game DLSS SR → DXMT → MetalFX"]
        case .flow:
            return ["日服使用 Direct3D 11 时，先选 DXMT。游戏发出 DLSS 超分请求后，DXMT 会把请求交给 Mac 的 MetalFX 处理。", "日服使用 Direct3D 11 時，請先試 DXMT。遊戲送出 DLSS 超解析度請求後，DXMT 會交由 Mac 的 MetalFX 處理。", "日本版を Direct3D 11 で起動する場合は、まず DXMT をお試しください。ゲーム内で DLSS を有効にすると、DXMT を介して Mac の MetalFX が映像を高解像度に変換します。", "For Direct3D 11, try DXMT first. It sends the game’s DLSS super resolution requests to MetalFX on your Mac."]
        case .selectDXMT:
            return ["在「日服联动」里选 DXMT", "在「日服聯動」選擇 DXMT", "「日本版の設定」で DXMT を選ぶ", "Choose DXMT in JP setup"]
        case .choosePath:
            return ["选好日服容器和 XXMI 管理器，把「图形后端」设为 DXMT，「超分路线」选「游戏内 DLSS 超分」。", "選好日服容器與 XXMI 管理器後，將「繪圖後端」設為 DXMT，「升頻方式」選「遊戲內建 DLSS」。", "日本版のボトルと XXMI の場所を指定し、「描画方式」で DXMT、「拡大方式」で「ゲーム内 DLSS」を選択してください。", "Choose the JP bottle and XXMI manager. Set Graphics backend to DXMT and Upscaling to In-game DLSS SR."]
        case .fromYostar:
            return ["从 Yostar 进入游戏", "從 Yostar 進入遊戲", "Yostar からゲームを起動する", "Start the game in Yostar"]
        case .pairHint:
            return ["点「启动日服和 XXMI」，再到 Yostar 点开始游戏。XXMI 只打开管理界面，超分不需要在里面设置。", "按「啟動日服和 XXMI」，再從 Yostar 開始遊戲。XXMI 只開啟管理介面，無須在裡面設定升頻。", "「日本版と XXMI を起動」を押し、Yostar からゲームを開始してください。XXMI 側で超解像の設定を変更する必要はありません。", "Click Open JP and XXMI, then start the game in Yostar. XXMI opens separately. There’s no scaling setting to change in XXMI."]
        case .enableDLSS:
            return ["在游戏画质设置里打开 DLSS", "在遊戲畫質設定開啟 DLSS", "ゲーム内の画質設定で DLSS を有効にする", "Enable DLSS in the game"]
        case .menuHint:
            return ["如果能看到 DLSS，选中并应用。只在工具里选好路线，游戏不会自动打开 DLSS。", "若有 DLSS 選項，請選取並套用。只在工具中選好升頻方式，遊戲不會自動開啟 DLSS。", "画質設定に DLSS が表示されたら、選択して適用してください。このツールで拡大方式を選んだだけでは、ゲーム側の設定は変わりません。", "Select DLSS in Graphics if available and apply the change. Choosing a route here leaves the game settings unchanged."]
        case .missingDLSS:
            return ["游戏里找不到 DLSS？", "找不到 DLSS？", "DLSS が見つからない場合", "Can’t find DLSS?"]
        case .alternatives:
            return ["可以用游戏自带的其他超分，或退出游戏和启动器后切到外部 MetalFX 预览。需要 Direct3D 12 时，图形后端改选 D3DMetal。", "可選遊戲內建的其他升頻方式，或結束遊戲和啟動器，再切換至外部 MetalFX 預覽。需要 Direct3D 12 時請改選 D3DMetal。", "ゲーム内の別の方式をお試しください。ゲームとランチャーを終了してから、外部 MetalFX にも切り替えられます。Direct3D 12 には D3DMetal をお選びください。", "Try another in-game option, or quit the game and launcher and switch to external MetalFX. For Direct3D 12, choose D3DMetal."]
        case .windowsGuide:
            return ["DLSS 5 说明请到 Windows 版优化器，点顶部的「XXMI」查看教程。", "DLSS 5 說明請到 Windows 版最佳化工具，點上方的「XXMI」查看教學。", "DLSS 5 の解説は、Windows 版最適化ツールの「XXMI」からご覧ください。", "For the DLSS 5 tutorial, select XXMI in the Windows optimizer toolbar."]
        case .jpOnly:
            return ["日服专用 · Mac 2.3.2", "日服專用 · Mac 2.3.2", "日本版専用 · Mac 2.3.2", "JP only · Mac 2.3.2"]
        case .cxGuide:
            return ["CrossOver 设置说明", "CrossOver 設定說明", "CrossOver の設定", "CrossOver settings"]
        case .goSetup:
            return ["进入日服联动", "前往日服聯動", "日本版の設定へ", "Go to JP setup"]
        case .compat:
            return ["兼容性记录", "相容性測試結果", "動作確認の結果", "Compatibility results"]
        case .independentTest:
            return ["独立测试", "獨立測試", "単体テスト", "Standalone test"]
        case .readback:
            return ["D3D11 纹理读回", "D3D11 紋理讀回", "D3D11 テクスチャ読み戻し", "D3D11 texture readback"]
        case .pass:
            return ["通过", "通過", "成功", "Passed"]
        case .srTest:
            return ["DLSS 超分 · 720p → 1080p", "DLSS 超解析度 · 720p → 1080p", "DLSS 超解像 · 720p → 1080p", "DLSS SR · 720p → 1080p"]
        case .externalTest:
            return ["外部 MetalFX · 合成图", "外部 MetalFX · 測試圖", "外部 MetalFX · テスト画像", "External MetalFX · Test image"]
        case .device:
            return ["D3D12 设备", "D3D12 裝置", "D3D12 デバイス", "D3D12 device"]
        case .unavailable:
            return ["不可用", "無法使用", "利用不可", "Unavailable"]
        case .available:
            return ["可创建", "可建立", "作成可能", "Available"]
        case .limits:
            return ["这些结果来自独立图形程序。未确认日服游戏内的 DLSS 菜单、登录、进服、帧率或真实游戏预览。", "以上為獨立圖形測試結果。尚未確認日服的 DLSS 選單、登入、進入遊戲、幀率與實際遊戲預覽。", "単体テストの結果です。日本版での DLSS の表示、ログイン、ゲーム内の操作、フレームレート、実際のゲーム画面のプレビューは未確認です。", "These are independent tests. The JP client’s DLSS menu, sign-in, gameplay, frame rate and live preview are unverified."]
        case .testHow:
            return ["如何验证自己的画面", "如何自行確認", "ご利用の環境で確認するには", "Check your setup"]
        case .checkSR:
            return ["选择游戏内路线后，在游戏画质设置中选择 DLSS。若没有此选项，先使用游戏自带的抗锯齿或超分，或改用外部预览。", "請在遊戲畫質設定中選擇 DLSS。若無此選項，可試其他反鋸齒或升頻方式，也可切換至外部預覽。", "ゲーム内の画質設定で DLSS を選択してください。表示されない場合は、別のアンチエイリアスや超解像方式、または外部プレビューをお試しください。", "Choose DLSS in the game if available. Otherwise, try another upscaler, antialiasing or the external preview."]
        case .checkExternal:
            return ["外部路线请先打开游戏，再选择日服游戏窗口。预览帧率只统计窗口呈现，不能代表游戏引擎帧率。", "外部預覽請先啟動遊戲，再選日服視窗。預覽幀率只計算預覽視窗呈現的畫面，無法代表遊戲引擎幀率。", "外部プレビューを使う場合は、ゲームを起動してから日本版のウィンドウを選択してください。表示される FPS はプレビューの表示頻度で、ゲーム自体の FPS とは異なります。", "For external preview, start the game and select the JP window. Preview FPS counts displayed preview frames only. Game FPS is measured separately."]
        case .cxDocs:
            return ["查看 CrossOver 官方说明", "查看 CrossOver 官方說明", "CrossOver 公式ガイド", "CrossOver documentation"]
        case .bridge:
            return ["游戏内 DLSS → MetalFX", "遊戲內建 DLSS → MetalFX", "ゲーム内 DLSS → MetalFX", "In-game DLSS → MetalFX"]
        case .external:
            return ["外部 MetalFX", "外部 MetalFX", "外部 MetalFX", "External MetalFX"]
        case .timeout:
            return ["{0}超时，请检查隔离容器。", "{0}逾時，請檢查獨立容器。", "{0}がタイムアウトしました。専用ボトルをご確認ください。", "{0} timed out. Check the isolated bottle."]
        case .exitError:
            return ["{0}失败，退出码 {1}。", "{0}失敗，結束代碼為 {1}。", "{0}に失敗しました。終了コードは {1} です。", "{0} failed with exit code {1}."]
        case .syncFail:
            return ["MSync 设置校验失败", "無法確認 MSync 設定。", "MSync の設定を確認できませんでした。", "Could not verify MSync."]
        case .dpiFail:
            return ["未确认 RetinaMode 和 192 DPI", "無法確認 Retina 模式與 192 DPI 設定。", "Retina モードと 192 DPI の設定を確認できませんでした。", "Could not verify Retina mode and 192 DPI."]
        case .dpiMismatch:
            return ["容器的 RetinaMode 与配置不符", "容器的 Retina 模式與選擇的設定不符。", "ボトルの Retina モードが選択した設定と一致しません。", "Retina mode differs from the selected setting."]
        case .original:
            return ["请选原始日服容器，不要选择联动副本或链接", "請選擇日服原始容器，請勿選擇聯動副本或連結。", "複製やリンクではなく、元の日本版ボトルを選択してください。", "Select the original JP bottle. Copies and links cannot be used."]
        case .parent:
            return ["无法打开日服容器所在目录", "無法開啟日服容器的上層資料夾。", "日本版ボトルの親フォルダーを開けませんでした。", "Could not open the JP bottle’s parent folder."]
        case .locked:
            return ["另一个部署任务正在进行", "另一項部署正在進行。", "別のセットアップが進行中です。", "Another setup is running."]
        case .foreign:
            return ["发现不完整或不属于本工具的同名目录，已停止，未覆盖。", "同名資料夾未通過驗證，已停止部署並保留原檔。", "同名のフォルダーがこのツールで作成されたものか確認できなかったため、処理を中止しました。", "An unverified folder has the same name. Setup stopped without overwriting it."]
        case .reused:
            return ["已复用隔离容器。", "已沿用獨立容器。", "既存の専用ボトルを使用します。", "Using the existing isolated bottle. "]
        case .quitFirst:
            return ["首次部署前请正常退出日服游戏，并暂停启动器更新", "首次部署前請結束日服遊戲並暫停啟動器更新。", "初回は日本版を終了し、ランチャーの更新を一時停止してください。", "Before the first setup, quit the game and pause launcher updates."]
        case .space:
            return ["容器所在卷的剩余空间不足 2 GiB", "容器所在磁碟區的可用空間不足 2 GiB。", "ボトルがあるボリュームの空き容量が 2 GiB 未満です。", "Less than 2 GiB is free on the bottle volume."]
        case .newBottle:
            return ["创建独立容器", "建立獨立容器", "専用ボトルの作成", "Bottle creation"]
        case .noConfig:
            return ["未找到新容器配置", "找不到新容器設定。", "新しいボトルの設定が見つかりません。", "New bottle settings were not found."]
        case .dpiConfig:
            return ["高分辨率配置", "高解析度設定", "高解像度モードの設定", "High resolution setup"]
        case .unsupportedLink:
            return ["不支持链接目录", "不支援連結資料夾。", "リンク先のフォルダーは使用できません。", "Linked folders are unsupported."]
        case .cloneError:
            return ["APFS 克隆失败（{0}），未执行完整复制。请检查存储卷和容器。", "APFS 複製失敗（{0}），未執行完整複製。請檢查磁碟區與容器。", "APFS のクローンに失敗しました（{0}）。フルコピーは行っていません。ボリュームとボトルをご確認ください。", "APFS clone failed ({0}). No full copy was made. Check the volume and bottle."]
        case .verifyJP:
            return ["日服文件校验失败，请暂停更新后重试", "日服檔案驗證失敗，請暫停更新後重試。", "日本版のファイルを検証できませんでした。更新を一時停止してから、もう一度お試しください。", "JP file verification failed. Pause updates and try again."]
        case .deployed:
            return ["部署完成，四种组合共用一份日服副本。", "部署完成，四種組合共用同一份日服副本。", "セットアップが完了しました。4 通りの組み合わせで同じ複製を使用します。", "Setup complete. All four combinations share the same copy. "]
        case .windowSize:
            return ["MetalFX 不可用或窗口尺寸超限", "MetalFX 無法使用或視窗尺寸超過上限。", "MetalFX が利用できないか、ウィンドウのサイズが上限を超えています。", "MetalFX is unavailable or the window is too large."]
        case .scaler:
            return ["不能创建 MetalFX 空间超分器", "無法建立 MetalFX 空間升頻器。", "MetalFX の空間アップスケーラーを作成できませんでした。", "Could not create the MetalFX spatial scaler."]
        case .texture:
            return ["GPU 纹理分配失败", "GPU 紋理配置失敗。", "GPU テクスチャを割り当てられませんでした。", "Could not allocate a GPU texture."]
        case .buffer:
            return ["无法分配读回缓冲区。", "無法配置讀回緩衝區。", "読み戻し用バッファを確保できませんでした。", "Could not allocate the readback buffer."]
        case .setupGPU:
            return ["GPU 初始化失败。", "GPU 初始化失敗。", "GPU を初期化できませんでした。", "GPU setup failed."]
        case .encoder:
            return ["无法创建读回编码器。", "無法建立讀回編碼器。", "読み戻し用エンコーダーを作成できませんでした。", "Could not create the readback encoder."]
        case .sample:
            return ["无法对输出画面采样。", "無法對輸出畫面取樣。", "出力画像をサンプリングできませんでした。", "Could not sample the output."]
        case .command:
            return ["GPU 指令执行失败。", "GPU 指令執行失敗。", "GPU コマンドの実行に失敗しました。", "GPU command failed."]
        case .probe:
            return ["输出画面检查失败。", "輸出畫面檢查失敗。", "出力画像の確認に失敗しました。", "Output check failed."]
        case .pixels:
            return ["像素值与预期不符。{0}", "像素值與預期不符。{0}", "画素の値が想定と異なります。{0}", "Unexpected pixel values {0}"]
        case .game:
            return ["游戏", "遊戲", "ゲーム", "Game"]
        case .launcher:
            return ["启动器", "啟動器", "ランチャー", "Launcher"]
        case .black:
            return [" · 采样点全黑", " · 所有取樣點均為黑色", " · すべての測定点が黒です", " · All samples are black"]
        case .closed:
            return ["预览已关闭", "已關閉預覽。", "プレビューを閉じました。", "Preview closed."]
        case .cancelled:
            return ["已取消选择", "已取消選擇。", "選択をキャンセルしました。", "Selection cancelled."]
        case .wrongWindow:
            return ["请选择 Yostar 日服启动器或 AzurPromiliaJP 游戏窗口", "請選擇日服 Yostar 啟動器或 AzurPromiliaJP 遊戲視窗。", "日本版の Yostar ランチャーまたは AzurPromiliaJP のウィンドウを選択してください。", "Select the JP Yostar launcher or AzurPromiliaJP window."]
        case .gone:
            return ["日服窗口已退出", "日服視窗已關閉。", "日本版のウィンドウが閉じられました。", "The JP window has closed."]
        case .frameCache:
            return ["无法创建帧缓存", "無法建立影格快取。", "フレームキャッシュを作成できませんでした。", "Could not create the frame cache."]
        case .waiting:
            return ["正在等待日服窗口画面…", "正在等候日服視窗畫面…", "日本版の画面を待っています…", "Waiting for the JP window…"]
        case .defaultDXMT:
            return ["默认 · DX11 转 Metal", "預設 · DX11 轉 Metal", "標準 · DX11 から Metal へ", "Default · DX11 to Metal"]
        case .compare:
            return ["对照 · 网页登录", "對照 · 網頁登入", "比較用 · Web ログイン", "Compare · Web login test"]
        case .chooseTrusted:
            return ["请选择可信的安装位置，再检查设置。", "請選擇可信任的安裝位置，再檢查設定。", "信頼できるインストール先を選び、設定をご確認ください。", "Choose a trusted installation, then check setup."]
        case .pickCX:
            return ["选择 CrossOver", "選擇 CrossOver", "CrossOver を選択", "Select CrossOver"]
        case .pickSource:
            return ["选择日服文件夹", "選擇日服資料夾", "日本版フォルダーを選択", "Choose JP folder"]
        case .changed:
            return ["设置已变更，请点「检查」确认。", "已變更設定，請按「檢查」確認。", "設定を変更しました。「確認」を押して、設定に問題がないかお確かめください。", "Settings changed. Click Check to verify them."]
        case .deployOK:
            return ["部署已验证，可以打开官方启动器。", "部署已驗證，可以開啟官方啟動器。", "セットアップを確認しました。公式ランチャーを開けます。", "Setup verified. You can open the official launcher."]
        case .ended:
            return ["会话已结束，可以切换图形后端。", "工作階段已結束，可切換繪圖後端。", "セッションが終了しました。描画方式を切り替えられます。", "Session ended. You can switch backends."]
        case .trashed:
            return ["已将测试容器移到废纸篓。", "已將測試容器移至垃圾桶。", "テスト用ボトルをゴミ箱に移動しました。", "Test bottle moved to Trash."]
        case .readyReport:
            return ["本地报告已生成，未上传任何内容。", "本機報告已建立，未上傳任何資料。", "ローカルレポートを作成しました。外部には送信していません。", "Local report ready. Nothing was uploaded."]
        case .verifiedSetup:
            return ["设置检查通过，尚未验证游戏登录。", "已確認設定，尚未測試遊戲登入。", "設定を確認しました。ゲームへのログインは未確認です。", "Setup verified. Game login is untested."]
        case .starting:
            return ["正在启动官方启动器 · ", "正在啟動官方啟動器 · ", "公式ランチャーを起動しています · ", "Starting the official launcher with "]
        case .checkFiles:
            return ["正在检查 CrossOver 和游戏文件…", "正在檢查 CrossOver 與遊戲檔案…", "CrossOver とゲームファイルを確認しています…", "Checking CrossOver and game files…"]
        case .active:
            return ["请在官方启动器开始游戏。", "請在官方啟動器開始遊戲。", "公式ランチャーからゲームを開始してください。", "Start the game in the official launcher."]
        case .done:
            return ["完成", "完成", "完了", "Done"]
        case .failed:
            return ["任务失败，请打开「详情」查看日志。", "工作失敗，請開啟「詳細資料」檢查紀錄。", "処理に失敗しました。「詳細」でログをご確認ください。", "Task failed. Open Details for the log."]
        case .chooseLocation:
            return ["选择位置", "選擇位置", "場所を選択", "Choose a location"]
        case .browseLegacy:
            return ["浏览…", "瀏覽…", "参照…", "Browse…"]
        case .brand:
            return ["蓝色星原", "藍色星原", "アズールプロミリア", "Azur Promilia"]
        case .jpClient:
            return ["日服 · Apple 芯片版 CrossOver", "日服 · Apple 晶片版 CrossOver", "日本版 · Apple シリコン向け CrossOver", "JP client · CrossOver for Apple silicon"]
        case .beta:
            return ["旧版 β7", "舊版 β7", "旧版 β7", "Legacy β7"]
        case .installation:
            return ["安装位置", "安裝位置", "インストール先", "Installation"]
        case .bottle:
            return ["容器", "容器", "ボトル", "Bottle"]
        case .createBeta:
            return ["创建 beta.7 容器", "建立 beta.7 容器", "ベータ 7 用ボトルを作成", "Create a beta.7 bottle"]
        case .refresh:
            return ["刷新容器列表", "重新整理容器清單", "ボトル一覧を更新", "Refresh CrossOver bottles"]
        case .source:
            return ["日服来源", "日服來源", "日本版フォルダー", "JP source"]
        case .reuse:
            return ["使用所选游戏和现有登录数据，不再创建副本。", "使用選取的遊戲與現有登入資料，不另建副本。", "選択したゲームと既存のログイン情報を使用します。新しい複製は作成しません。", "Use the selected game and its sign-in data without making another copy."]
        case .parentFolder:
            return ["请选择本机 APFS 上包含 AZUPRO_JP 和 AZUPRO_JP_Gamelauncher 的文件夹。", "請選擇本機 APFS 上含有 AZUPRO_JP 與 AZUPRO_JP_Gamelauncher 的資料夾。", "ローカルの APFS 上で AZUPRO_JP と AZUPRO_JP_Gamelauncher の親フォルダーを選択してください。", "Choose the local APFS folder containing AZUPRO_JP and AZUPRO_JP_Gamelauncher."]
        case .sessionGraphics:
            return ["本次图形后端", "本次繪圖後端", "今回の描画方式", "Graphics for this launch"]
        case .writable:
            return ["Unity 缓存保持可写。图形后端仅对本次启动生效。", "Unity 快取可繼續寫入。此繪圖後端僅套用於本次啟動。", "Unity キャッシュへの書き込みは有効です。描画方式の選択は今回のみ適用されます。", "Unity cache stays writable. This backend applies to this session only."]
        case .details:
            return ["详情", "詳細資料", "詳細", "Details"]
        case .tools:
            return ["工具", "工具", "ツール", "Tools"]
        case .report:
            return ["本地报告", "本機報告", "ローカルレポート", "Local report"]
        case .finder:
            return ["在 Finder 中显示容器", "在 Finder 顯示容器", "Finder でボトルを表示", "Show bottles in Finder"]
        case .feedback:
            return ["前往 GitHub 反馈", "前往 GitHub 回報問題", "GitHub で問題を報告", "Feedback on GitHub"]
        case .trashBeta:
            return ["将 beta.7 容器移到废纸篓…", "將 beta.7 容器移至垃圾桶…", "ベータ 7 用ボトルをゴミ箱に移動…", "Move beta.7 bottle to Trash…"]
        case .check:
            return ["检查", "檢查", "確認", "Check"]
        case .openLauncher:
            return ["打开启动器", "開啟啟動器", "ランチャーを開く", "Open launcher"]
        case .deployLegacy:
            return ["部署容器", "部署容器", "ボトルを作成", "Deploy bottle"]
        case .localDetails:
            return ["本地详情", "本機詳細資料", "処理の詳細", "Local details"]
        case .privacy:
            return ["分享前请检查个人路径，不会自动发送信息。", "分享前請確認個人路徑。工具不會自動傳送資料。", "共有する前に個人用のパスをご確認ください。情報は自動送信されません。", "Check personal paths before sharing. Nothing is sent automatically."]
        case .trashQuestion:
            return ["要将 beta.7 容器移到废纸篓吗？", "要將 beta.7 容器移至垃圾桶嗎？", "ベータ 7 用ボトルをゴミ箱に移動しますか？", "Move the beta.7 bottle to Trash?"]
        case .cancel:
            return ["取消", "取消", "キャンセル", "Cancel"]
        case .trash:
            return ["移到废纸篓", "移至垃圾桶", "ゴミ箱に移動", "Move to Trash"]
        case .trashDetail:
            return ["这会一并移动游戏副本、登录资料和着色器快照。请保留原始游戏文件夹。", "會一併移動遊戲副本、登入資料與著色器快照。請保留原始遊戲資料夾。", "ゲームの複製、ログイン情報、シェーダーのスナップショットも移動します。元のゲームフォルダーは残してください。", "This moves the game copy, sign-in data and shader snapshots. Keep the original game folder."]
        case .mode:
            return ["模式", "模式", "表示", "View"]
        case .intro:
            return ["启动介绍", "啟動介紹", "はじめに", "Start here"]
        case .setup:
            return ["日服联动", "日服聯動", "日本版の設定", "JP setup"]
        case .results:
            return ["验证结果", "驗證結果", "検証結果", "Results"]
        case .legacy:
            return ["原版工具", "原版工具", "旧版ツール", "Legacy tools"]
        case .on:
            return ["开", "開啟", "オン", "On"]
        case .off:
            return ["关", "關閉", "オフ", "Off"]
        case .metrics:
            return ["{0} · 捕获 {1} · 处理 {2} · 预览呈现 {3} FPS", "{0} · 擷取 {1} · 處理 {2} · 顯示 {3} FPS", "{0} · 取得 {1} · 処理 {2} · 表示 {3} FPS", "{0} · Captured {1} · Processed {2} · Presented {3} FPS"]
        case .bridgeHint:
            return ["游戏内 DLSS 超分 → {0} → MetalFX。请在游戏画质设置里启用 DLSS。XXMI 仅打开管理界面。", "遊戲內建 DLSS → {0} → MetalFX。請在遊戲畫質設定中啟用 DLSS。XXMI 只開啟管理介面。", "ゲーム内 DLSS → {0} → MetalFX。ゲーム内で DLSS を有効にしてください。XXMI は管理画面のみが開きます。", "In-game DLSS SR → {0} → MetalFX. Enable DLSS in the game. XXMI opens separately."]
        case .externalHint:
            return ["此路线关闭游戏内 DLSS 转接。进入日服后点击「选择日服窗口」，即可放大 1.5 倍。", "此模式會關閉遊戲內 DLSS 轉接。進入遊戲後點「選擇日服視窗」，即可放大 1.5 倍。", "ゲーム内 DLSS の変換をオフにします。起動後に「ウィンドウを選択」で日本版を選ぶと、画面を 1.5 倍に拡大します。", "The in-game bridge is off. After launch, click Pick JP window to preview it at 1.5×."]
        case .language:
            return ["语言", "語言", "言語", "Language"]
        case .jpTag:
            return ["日服专用", "日服專用", "日本版専用", "JP ONLY"]
        case .guide:
            return ["使用说明", "使用說明", "使い方", "User guide"]
        case .originalLog:
            return ["诊断日志保留原始消息。", "診斷紀錄會保留原始訊息。", "診断ログには元のメッセージが表示されます。", "Diagnostic logs retain the original messages."]
        case .auto:
            return ["跟随系统", "跟隨系統", "システム設定", "System"]
        }
    }
}
