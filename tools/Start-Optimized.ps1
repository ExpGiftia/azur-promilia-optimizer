<#
.SYNOPSIS
  Azur Promilia (international servers: JP / KR / TW) one-click optimizer:
  choose cache cleanup, performance tuning, or an optimized game launch.

.DESCRIPTION
  System-level and reversible only (safe with the ACE anti-cheat, see README.md):
    1) Clean  : remove the ~450 MB shader cache the game re-writes to %TEMP%\YostarJP on every launch;
    2) Optimize: High performance power plan, Game DVR off, close the background launcher, high game priority;
    3) Launch  : auto-detect the international client (registry + disk scan, no hardcoded paths) and start it.

  Interactive menu:
    [1] Clean cache only (no optimize, no launch)
    [3] Optimize + launch game (no clean)
    [4] Optimize only (power plan, no launch)
    [5] Optimize and start JP with Foxo
    [0] Exit

  Non-interactive examples:
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 3
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 1 -DryRun
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -DetectOnly

  -Mode        1/3/4/5/0; -1 shows the interactive menu (default)
  -DetectOnly  print detection results (client/cache/power) and exit
  -DryRun      cleaning in mode 1 is preview-only
  -WaitSeconds how long to wait for the game process (default 180)
  -Priority    game process priority Normal/AboveNormal/High (default High)
  -CompatibilityMode  use the official launcher for this run
  -KeepLauncher  do not close the launcher after the game starts
  -ShutdownWsl   also shut down WSL2 to free memory (default off)
#>
[CmdletBinding()]
param(
    [ValidateSet(-1, 0, 1, 3, 4, 5)]
    [int]$Mode = -1,
    [switch]$DetectOnly,
    [switch]$DryRun,
    [int]$WaitSeconds = 180,
    [ValidateSet('Normal', 'AboveNormal', 'High')]
    [string]$Priority = 'High',
    [switch]$CompatibilityMode,
    [switch]$KeepLauncher,
    [switch]$ShutdownWsl,
    [ValidateSet('JP','TW','KR')][string]$ServerKey,
    [string]$SelectedClientPath,
    [switch]$ElevatedWorker,
    [ValidateSet('en','ja-JP','zh-TW')][string]$UiLanguage
)

. (Join-Path $PSScriptRoot 'lib\Azur-Language.ps1')

if ($UiLanguage) { $env:AZUR_OPTIMIZER_LANGUAGE = $UiLanguage }
. (Join-Path $PSScriptRoot 'lib\Azur-Launch.ps1')
if (!$ElevatedWorker -and !$PSBoundParameters.ContainsKey('CompatibilityMode')) {
    $CompatibilityMode = Get-AzurLauncherCompatibility
}
$script:OptimizerEntryPath = $PSCommandPath
$ErrorActionPreference = 'Continue'
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

function Write-Banner {
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host (Get-AzurText '  Azur Promilia (JP / KR / TW) - One-Click Optimizer' '  アズールプロミリア 最適化ツール（日本・韓国・台湾版）' '  藍色星原：旅謠（日／韓／台服）一鍵最佳化') -ForegroundColor Cyan
    Write-Host (Get-AzurText '  Cache management and performance settings' '  キャッシュの削除・パフォーマンス設定・ゲームの起動' '  清理快取、效能最佳化及啟動遊戲') -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan
}

# ---------- Detection ----------
if ($DetectOnly) {
    Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force -ErrorAction Stop
    $clients = @(Get-AzurClients)
    Write-Banner
    Write-Host (Get-AzurText "`n[1] Game client detection (international only):" "`n[1] 検出したクライアント（海外版）" "`n[1] 偵測國際服遊戲用戶端：") -ForegroundColor Cyan
    if ($clients.Count -eq 0) {
        Write-Host (Get-AzurText '  Not found. Make sure the international client is installed.' '  クライアントが見つかりません。インストール先をご確認ください。' '  找不到用戶端，請確認已安裝國際服遊戲。') -ForegroundColor DarkYellow
        Write-Host (Get-AzurText '  Auto-detection scans: registry uninstall info + <drive>:\YostarGames folders.' '  レジストリのインストール情報と各ドライブの YostarGames フォルダーを検索します。' '  偵測範圍包括登錄檔的解除安裝資訊，以及各磁碟機的常見遊戲資料夾。') -ForegroundColor DarkGray
    } else {
        foreach ($c in $clients) {
            Write-Host ("  [{0}] {1}" -f $c.Label, $c.InstallDir)
            if ($c.ExePath)      { Write-Host ((Get-AzurText '       game:    {0}' '       ゲーム：{0}' '       遊戲：{0}') -f $c.ExePath) }
            if ($c.LauncherPath) { Write-Host ((Get-AzurText '       launcher:{0}' '       ランチャー：{0}' '       啟動器：{0}') -f $c.LauncherPath) }
        }
    }
    Write-Host (Get-AzurText "`n[2] Cache directory:" "`n[2] キャッシュの保存先" "`n[2] 快取資料夾：") -ForegroundColor Cyan
    foreach ($p in (Get-AzurCachePaths)) {
        if (-not (Test-Path -LiteralPath $p)) { Write-Host ((Get-AzurText '  [missing] {0}' '  [対象なし] {0}' '  [找不到] {0}') -f $p) -ForegroundColor DarkGray; continue }
        $isLink = Test-IsJunction $p
        $files = @(Get-AzurShaderFiles $p)
        $mb = [math]::Round((($files | Measure-Object Length -Sum).Sum) / 1MB, 1)
        if ($isLink) {
            Write-Host ((Get-AzurText '  [junction] {0} -> {1} ({2} files / {3} MB)' '  [ジャンクション] {0} → {1}（{2} ファイル / {3} MB）' '  [目錄連接點] {0} → {1}（{2} 個檔案／{3} MB）') -f $p, (Get-JunctionTarget $p), $files.Count, $mb) -ForegroundColor Green
        } else {
            Write-Host ((Get-AzurText '  [real dir] {0} ({1} files / {2} MB - still on the system drive)' '  [フォルダー] {0}（{1} ファイル / {2} MB）' '  [一般資料夾] {0}（{1} 個檔案／{2} MB，仍存放在系統磁碟機）') -f $p, $files.Count, $mb) -ForegroundColor Yellow
        }
    }
    Write-Host (Get-AzurText "`n[3] Active power plan:" "`n[3] 現在の電源プラン" "`n[3] 目前使用的電源計畫：") -ForegroundColor Cyan
    $active = Get-AzurActiveScheme
    $label = switch ($active) {
        '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' { (Get-AzurText 'High performance' '高パフォーマンス' '高效能') }
        '381b4222-f694-41f0-9685-ff5bb260df2e' { (Get-AzurText 'Balanced' 'バランス' '平衡') }
        'e9a42b02-d5df-448d-aa00-03f14749eb61' { (Get-AzurText 'Ultimate performance (if available)' '究極のパフォーマンス' '終極效能（若可用）') }
        default { $active }
    }
    Write-Host ("  {0}  ({1})" -f $label, $active)
    Write-Host (Get-AzurText "`n[4] Running game/launcher processes:" "`n[4] 起動中のゲームとランチャー" "`n[4] 執行中的遊戲與啟動器處理程序：") -ForegroundColor Cyan
    $rp = @(Get-RunningGameProcesses)
    if ($rp.Count -eq 0) { Write-Host (Get-AzurText '  none' '  なし' '  無') } else { $rp | Select-Object -First 5 Id, ProcessName | Format-Table -AutoSize | Out-Host }
    return
}

# ---------- Menu ----------
function Get-JapaneseFoxoRoot {
    $root = $env:AZUR_FOXO_HOME
    if (-not $root) {
        $root = [IO.Path]::Combine((Split-Path (Split-Path $PSScriptRoot)), 'work', 'Foxo')
    }
    if ($root -notmatch '^(?:[a-zA-Z]:[\\/]|\\\\[^\\]+\\[^\\]+)') {
        Write-Warning (Get-AzurText 'Set AZUR_FOXO_HOME to the full path of the Foxo folder.' 'AZUR_FOXO_HOME には Foxo のフォルダーを絶対パスで指定してください。' '請將 AZUR_FOXO_HOME 設為 Foxo 資料夾的完整路徑。')
        return
    }
    foreach ($file in 'foxo\__main__.py', 'requirements.txt', '.venv312\pyvenv.cfg', '.venv312\Scripts\python.exe', '.venv312\Scripts\pythonw.exe') {
        if (-not (Test-Path -LiteralPath ([IO.Path]::Combine($root, $file)) -PathType Leaf -ErrorAction SilentlyContinue)) {
            Write-Warning ((Get-AzurText 'Missing file in the Foxo installation: {0} / {1}' 'Foxo のフォルダーに必要なファイルがありません。{0} / {1}' 'Foxo 資料夾缺少必要檔案。{0} / {1}') -f $root, $file)
            Write-Host 'https://github.com/miaoyu2233/Foxo#readme'
            Write-Host (Get-AzurText 'Follow the README to create the .venv312 Python 3.12 environment and install the dependencies in the Foxo source folder.' 'Foxo のルートフォルダーで、README に従って Python 3.12 の仮想環境 .venv312 と依存パッケージを準備してください。' '請依照 README，在 Foxo 根目錄建立 Python 3.12 虛擬環境 .venv312 並安裝相依套件。')
            Write-Host (Get-AzurText 'For another installation location, set AZUR_FOXO_HOME to that folder.' '別の場所にインストールした場合は、AZUR_FOXO_HOME にそのフォルダーを指定してください。' '若安裝於其他位置，請將 AZUR_FOXO_HOME 指向該資料夾。')
            return
        }
    }
    $root = (Resolve-Path -LiteralPath $root -ErrorAction Stop).Path
    $python = Join-Path $root '.venv312\Scripts\python.exe'
    $check = 'import sys; from PySide6 import QtWidgets; import requests, mss, numpy, PIL; sys.exit(0 if sys.version_info[:2] == (3, 12) else 1)'
    try {
        Push-Location -LiteralPath $root -ErrorAction Stop
        try {
            $output = & $python -I -c $check 2>&1
            if ($LASTEXITCODE -ne 0) {
                Write-Warning (Get-AzurText 'Check Python 3.12 and the packages listed in requirements.txt.' 'Python 3.12 と requirements.txt の依存パッケージをご確認ください。' '請確認 Python 3.12 與 requirements.txt 列出的相依套件皆已安裝。')
                if ($output) { Write-Host ($output | Out-String) }
                return
            }
        } finally {
            Pop-Location
        }
    } catch {
        Write-Warning ((Get-AzurText 'Could not check the Foxo environment: {0}' 'Foxo の環境を確認できませんでした。{0}' '無法檢查 Foxo 環境。{0}') -f $_.Exception.Message)
        return
    }
    return $root
}

function Start-JapaneseFoxo {
    param([string]$Root)
    try {
        $python = Join-Path $Root '.venv312\Scripts\pythonw.exe'
        $interpreters = @($python, (Join-Path $Root '.venv312\Scripts\python.exe'))
        $session = (Get-Process -Id $PID).SessionId
        function Get-FoxoProcess {
            Get-CimInstance Win32_Process -Filter "Name='pythonw.exe' OR Name='python.exe'" -ErrorAction Stop |
            Where-Object {
                $_.SessionId -eq $session -and $_.ExecutablePath -in $interpreters -and
                $_.CommandLine -cmatch '^\s*(?:"[^"]+"|\S+)\s+(?:"-m"|-m)\s+(?:"foxo"|foxo)(?:\s|$)'
            }
        }
        $running = Get-FoxoProcess
        if ($running) {
            Write-Host (Get-AzurText 'Foxo is already running. Check that its translation window is bound to AzurPromiliaJP.' 'Foxo はすでに起動しています。翻訳対象のウィンドウが AzurPromiliaJP になっているかご確認ください。' 'Foxo 已在執行，請確認翻譯目標視窗為 AzurPromiliaJP。')
            return
        }
        Start-Process -FilePath $python -ArgumentList '-m foxo' -WorkingDirectory $Root -ErrorAction Stop
        $deadline = (Get-Date).AddSeconds(6)
        do {
            Start-Sleep -Milliseconds 750
            $running = Get-FoxoProcess
        } until ($running -or (Get-Date) -ge $deadline)
        if ($running) {
            Write-Host (Get-AzurText 'Foxo detected. In Foxo, select application-window translation and choose AzurPromiliaJP.' 'Foxo を検出しました。Foxo のアプリウィンドウ翻訳で AzurPromiliaJP を選択してください。' '已偵測到 Foxo。請在應用程式視窗翻譯中選擇 AzurPromiliaJP。')
        } else {
            Write-Warning ((Get-AzurText 'Foxo was not detected. Run run_foxo.bat in {0} to check the installation.' 'Foxo を検出できませんでした。{0} で run_foxo.bat を実行して環境をご確認ください。' '未偵測到 Foxo，請在 {0} 執行 run_foxo.bat 檢查環境。') -f $Root)
        }
    } catch {
        Write-Warning ((Get-AzurText 'Could not verify Foxo startup: {0}' 'Foxo の起動を確認できませんでした。{0}' '無法確認 Foxo 是否已啟動。{0}') -f $_.Exception.Message)
    }
}

function Invoke-SelectedMode {
    param([int]$Mode)
    Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force -ErrorAction Stop

    # ---------- Mode 1: clean only ----------
    if ($Mode -eq 1) {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "`nキャッシュの削除" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "`n僅清理快取" } else { "`nMode 1: clean cache only" }) }) -ForegroundColor Yellow
        $rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$false)
        foreach ($r in $rows) {
            if ($r.Path -eq '(total)') { continue }
            $mb = [math]::Round($r.Bytes / 1MB, 1)
            if (-not $r.Exists) { Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "  [対象なし] {0}" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  [略過] {0}（不存在）" } else { "  [skip] {0} (missing)" }) }) -f $r.Path) -ForegroundColor DarkGray }
            else { Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "  [{0}] {1} → {2} ファイル / {3} MB" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  [{0}] {1} → {2} 個檔案／{3} MB" } else { "  [{0}] {1} -> {2} files / {3} MB" }) }) -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor Green }
        }
        $total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1
        Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "  合計 {0} ファイル / {1:N1} MB{2}" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  總計：{0} 個檔案／{1:N1} MB{2}" } else { "  Total: {0} files / {1:N1} MB{2}" }) }) -f $total.Files, ($total.Bytes / 1MB), $(if ($DryRun) { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '（プレビュー。ファイルは削除されません）' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { ' （僅預覽，未刪除檔案）' } else { ' (preview, nothing deleted)' }) }) } else { '' })) -ForegroundColor Yellow
        return
    }

    # ---------- Modes 3/4 ----------
    if ($Mode -in 3,5) {
        $clients = @(Get-AzurClients)
        if ($SelectedClientPath) {
            $clients = @($clients | Where-Object {
                $(if ($_.ExePath) { $_.ExePath } else { $_.LauncherPath }) -ieq $SelectedClientPath
            })
        }
        $key = $ServerKey
        if ($Mode -eq 5) {
            if ($key -and $key -ne 'JP') { throw (Get-AzurText 'Foxo mode requires the JP client.' 'Foxo を使用できるのは日本版のみです。' 'Foxo 選項僅適用於日服。') }
            $key = 'JP'
        }
        $client = Select-AzurLaunchClient $clients $key $CompatibilityMode
        if (-not $client) { throw (Get-AzurText 'Game client not detected. Please check the installation.' 'クライアントが見つかりません。インストール先をご確認ください。' '找不到遊戲用戶端，請確認安裝位置。') }
        $launch = Get-AzurGameStartInfo $client $CompatibilityMode
        $startPath = $launch.FileName
        if ((!$startPath -or !(Test-Path -LiteralPath $startPath -PathType Leaf)) -and !(Get-AzurProcessAtPath -Path $client.ExePath)) {
            if (!$CompatibilityMode) { throw (Get-AzurText 'Game executable not found. Check the selected installation folder.' 'ゲームの実行ファイルが見つかりません。選択したインストール先をご確認ください。' '找不到遊戲主程式，請確認所選的安裝資料夾。') }
            throw (Get-AzurText 'Official launcher not found. Check the selected installation folder.' '公式ランチャーが見つかりません。選択したインストール先をご確認ください。' '找不到官方啟動器，請確認所選的安裝資料夾。')
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        if ($Mode -eq 5) {
            if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
                throw (Get-AzurText 'Reopen the BAT launcher as a standard user. Optimization requests elevation separately.' '通常の権限で BAT ファイルを開き直してください。最適化に必要な管理者権限は別途要求されます。' '請以一般使用者身分重新開啟 BAT。最佳化步驟會另外要求系統管理員權限。')
            }
            $foxoRoot = Get-JapaneseFoxoRoot
            if (!$foxoRoot) { throw (Get-AzurText 'Game launch cancelled because the Foxo environment is not ready.' 'Foxo の環境を確認できなかったため、ゲームの起動を中止しました。' 'Foxo 環境未就緒，已取消啟動遊戲。') }
        }
        if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            if ($ElevatedWorker) { throw (Get-AzurText 'Administrator privileges were not granted.' '管理者権限を取得できませんでした。' '未取得系統管理員權限。') }
            Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'パフォーマンスを最適化するには、ユーザー アカウント制御（UAC）の画面で「はい」を選択してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請在 Windows 使用者帳戶控制（UAC）視窗選擇「是」，以系統管理員身分執行。' } else { 'Confirm the Windows UAC prompt to run optimization as administrator.' }) }) -ForegroundColor Yellow
            $workerMode = if ($Mode -eq 5) { 3 } else { $Mode }
            $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $script:OptimizerEntryPath),
                '-ElevatedWorker', '-Mode', $workerMode, '-WaitSeconds', $WaitSeconds, '-Priority', $Priority)
            $arguments += @('-ServerKey', $client.Key)
            $selectedPath = if ($client.ExePath) { $client.ExePath } else { $client.LauncherPath }
            $arguments += @('-SelectedClientPath', ('"{0}"' -f $selectedPath))
            if ($DryRun) { $arguments += '-DryRun' }
            if ($env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') { $arguments += @('-UiLanguage', $env:AZUR_OPTIMIZER_LANGUAGE) }
            if ($CompatibilityMode) { $arguments += '-CompatibilityMode' }
            if ($KeepLauncher) { $arguments += '-KeepLauncher' }
            if ($ShutdownWsl) { $arguments += '-ShutdownWsl' }
            $processOptions = @{
                FilePath = Join-Path $PSHOME 'powershell.exe'
                Verb = 'RunAs'
                ArgumentList = $arguments
                PassThru = $true
                ErrorAction = 'Stop'
            }
            try {
                $child = Start-Process @processOptions
                $child.WaitForExit()
                if ($child.ExitCode -ne 0) { throw (Get-AzurText "PowerShell exit code: $($child.ExitCode)" "PowerShell の終了コード：$($child.ExitCode)" "PowerShell 結束代碼：$($child.ExitCode)") }
            } catch {
                throw ((Get-AzurText 'Elevated launch failed or was cancelled: {0}' '管理者権限での起動に失敗したか、操作が取り消されました。{0}' '無法以系統管理員身分啟動，或操作已取消：{0}') -f $_.Exception.Message)
            }
            if ($Mode -eq 5) { Start-JapaneseFoxo -Root $foxoRoot }
            return
        }
    }

    $doLaunch = $Mode -in 3,5

    Write-Host (Get-AzurText "`n[System] Applying performance settings..." "`n【システム】パフォーマンス設定を適用しています。" "`n[系統] 正在套用效能設定……") -ForegroundColor Yellow

    if (Set-AzurHighPerformancePowerPlan -StateFile $StateFile) {
        Write-Host (Get-AzurText '  Performance power plan verified.' '  電源プランの切り替えを確認しました。' '  已確認效能電源計畫生效。') -ForegroundColor Green
    } else {
        Write-Host (Get-AzurText '  Power plan switch failed.' '  電源プランを切り替えられませんでした。' '  無法切換電源計畫。') -ForegroundColor DarkYellow
        Write-Host (Get-AzurText '  Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to ''Best performance'', or run this script once as admin (it will create the plan).' '  Windows 11 のモダン スタンバイ対応 PC では、電源プランが表示されない場合があります。「設定」で電源モードをご確認ください。' '  支援新式待命（S0）的 Windows 11 筆電可能沒有此電源計畫。可在「設定」的「系統」中將電源模式設為「最佳效能」，或以系統管理員身分執行一次此指令碼來建立計畫。') -ForegroundColor DarkYellow
    }

    & (Join-Path $PSScriptRoot 'lib\Set-AzurGameCapture.ps1')

    if ($ShutdownWsl) {
        if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
            wsl --shutdown
            if ($LASTEXITCODE -eq 0) { Write-Host (Get-AzurText '  WSL shutdown command succeeded.' '  WSL を終了しました。' '  已成功關閉 WSL。') } else { Write-Warning ((Get-AzurText 'WSL shutdown failed: {0}' 'WSL を終了できませんでした（終了コード {0}）。' '無法關閉 WSL，結束代碼：{0}') -f $LASTEXITCODE) }
        } else {
            Write-Host (Get-AzurText '  WSL not found, skipped.' '  WSL が見つからないため、この手順をスキップしました。' '  找不到 WSL，已略過。') -ForegroundColor DarkGray
        }
    }

    if ($Mode -eq 4) {
        Write-Host (Get-AzurText "`nPerformance tweaks applied (game not launched). Run .\Restore-Performance.ps1 after gaming." "`nパフォーマンス設定を適用しました。元に戻すには「設定の復元」を選んでください。" "`n已套用效能設定。遊戲結束後可執行 .\Restore-Performance.ps1 還原。") -ForegroundColor Cyan
        return
    }

    # ---------- Launch ----------
    if (-not $doLaunch) { return }

    Write-Host ((Get-AzurText "`n[Launch] Client: {0} ({1})" "`n【起動】対象のクライアント：{0}（{1}）" "`n[啟動] 目標客戶端：{0}（{1}）") -f $client.Label, $client.InstallDir) -ForegroundColor Yellow

    $programLabel = if ($CompatibilityMode) { Get-AzurText 'official launcher' '公式ランチャー' '官方啟動器' } else { Get-AzurText 'game' 'ゲーム' '遊戲' }
    if (@(Get-AzurProcessAtPath -Path $client.ExePath).Count) {
        Write-Host (Get-AzurText 'The game is already running.' 'ゲームはすでに起動しています。' '遊戲已在執行中。') -ForegroundColor DarkGray
    } elseif ($CompatibilityMode -and @(Get-AzurProcessAtPath -Path $startPath).Count) {
        Write-Host (Get-AzurText 'The official launcher is already running.' '公式ランチャーはすでに起動しています。' '官方啟動器已在執行中。') -ForegroundColor DarkGray
    } else {
        $started = [System.Diagnostics.Process]::Start($launch)
        if ($started) { $started.Dispose() }
        Write-Host ((Get-AzurText '  Started {0}: {1}' '  {0}を起動しました：{1}' '  已啟動{0}：{1}') -f $programLabel, $startPath) -ForegroundColor Green
    }

    if (!$client.ExePath) {
        Write-Warning (Get-AzurText 'Game executable not detected. The launcher will stay open.' 'ゲームの実行ファイルが見つからないため、ランチャーは起動したままにします。' '找不到遊戲主程式，將保留啟動器。')
        return
    }
    $procName = [IO.Path]::GetFileNameWithoutExtension($client.ExePath)

    Write-Host ((Get-AzurText '  Waiting for game process {0} (up to {1} s)...' '  ゲームプロセス {0} の起動を待っています（最大 {1} 秒）。' '  正在等待遊戲處理程序 {0}（最多 {1} 秒）……') -f $procName, $WaitSeconds) -ForegroundColor DarkGray
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    $game = $null
    while ((Get-Date) -lt $deadline) {
        $game = @(Get-AzurProcessAtPath -Path $client.ExePath)
        if ($game.Count -gt 0) { break }
        Start-Sleep -Seconds 2
    }

    if ($game.Count -eq 0) {
        throw (Get-AzurText 'Timed out waiting for the game process. Check the launcher for updates or login prompts.' 'ゲームの起動待機がタイムアウトしました。ランチャーの更新やログインをご確認ください。' '等待遊戲程序逾時，請確認啟動器是否正在更新或等待登入。')
    }
    Write-Host ((Get-AzurText '  Game process found: {0} (PID {1})' '  ゲームプロセス {0}（PID {1}）を検出しました。' '  已偵測到遊戲處理程序 {0}（PID {1}）。') -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

    # Close launcher (core tweak: the launcher steals CPU/RAM)
    if ($CompatibilityMode -and $client.Key -eq 'JP') {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームも終了する場合があるため、日本版のランチャーは起動したままにします。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '關閉日服啟動器可能連同遊戲一起結束，因此會保留日服啟動器。' } else { 'The JP launcher will stay open because closing it can also exit the game.' }) }) -ForegroundColor DarkYellow
    } elseif ($CompatibilityMode -and -not $KeepLauncher -and $client.LauncherPath) {
        if (!(Wait-AzurGameWindow -Processes $game -Deadline $deadline)) {
            Write-Warning (Get-AzurText 'The game window is not ready. The launcher will stay open.' 'ゲーム画面の準備ができていないため、ランチャーは起動したままにします。' '遊戲主視窗尚未就緒，會保留啟動器。')
            return
        }

        $launchers = @(Get-AzurProcessAtPath -Path $client.LauncherPath)
        foreach ($l in $launchers) {
            try {
                Stop-Process -InputObject $l -Force -ErrorAction Stop
                if ($l.WaitForExit(5000)) {
                    Write-Host ((Get-AzurText '  Launcher closed: {0} (PID {1})' '  ランチャー {0}（PID {1}）を終了しました。' '  已關閉啟動器 {0}（PID {1}）。') -f $l.ProcessName, $l.Id) -ForegroundColor Green
                } else { Write-Warning ((Get-AzurText 'PID {0}: timeout' 'PID {0} の終了待ちがタイムアウトしました。' '等候 PID {0} 結束時逾時。') -f $l.Id) }
            } catch { Write-Warning $_.Exception.Message }
        }
        if ($launchers.Count -eq 0) { Write-Host (Get-AzurText '  No verified launcher process found. Check whether the launcher is still running.' '  対象のランチャーが見つかりません。起動状態をご確認ください。' '  找不到可確認身分的啟動器處理程序，請查看啟動器是否仍在執行。') -ForegroundColor DarkGray }
    }

    # High priority
    $pc = [System.Diagnostics.ProcessPriorityClass]::High
    try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
    foreach ($p in $game) {
        try { $p.PriorityClass = $pc; Write-Host ((Get-AzurText '  {0} (PID {1}) priority set to {2}' '  {0}（PID {1}）の優先度を {2} に設定しました。' '  已將 {0}（PID {1}）的優先順序設為 {2}。') -f $p.ProcessName, $p.Id, $Priority) -ForegroundColor Green } catch { Write-Warning ((Get-AzurText 'Failed to set process priority: {0}' 'プロセスの優先度を設定できませんでした。{0}' '無法設定處理程序的優先順序：{0}') -f $_.Exception.Message) }
    }

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host (Get-AzurText ' Launch steps finished. In-game recommendations:' ' 起動処理が完了しました。ゲーム内設定のヒント：' ' 啟動流程結束。遊戲內設定建議：') -ForegroundColor Cyan
    Write-Host (Get-AzurText '   - Turn OFF DLSS (it causes frame drops in this game), use FSR or native+TAA' '   - DLSS で動作が重くなる場合は、FSR またはネイティブ解像度と TAA をお試しください。' '   - 若開啟 DLSS 後掉幀，可改用 FSR，或使用原生解析度搭配 TAA') -ForegroundColor Yellow
    Write-Host (Get-AzurText '   - Disable dynamic resolution; cap FPS to your refresh rate' '   - 動的解像度をオフにし、フレームレート上限をリフレッシュレートに合わせてください。' '   - 關閉動態解析度，並將幀率上限設為螢幕更新率') -ForegroundColor Yellow
    Write-Host (Get-AzurText '   - Getting worse over time = memory leak; fully restart the game' '   - 長時間のプレイで動作が重くなった場合は、ゲームを再起動してみてください。' '   - 若越玩越卡頓，可能是記憶體流失，可嘗試完全關閉遊戲後再啟動') -ForegroundColor Yellow
    Write-Host (Get-AzurText '   - Run .\Restore-Performance.ps1 when you finish playing' '   - プレイ後に元の設定に戻すには「設定の復元」を選んでください。' '   - 遊戲結束後可執行 .\Restore-Performance.ps1 還原設定') -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Cyan
}

Write-Banner
if ($Mode -ne -1) {
    if ($Mode -eq 0) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "モード選択を終了しました。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "已離開模式選單。" } else { "Exited." }) }) -ForegroundColor DarkGray; return }
    try {
        Invoke-SelectedMode -Mode $Mode
        return
    } catch {
        if ($global:AzurGuiWorker) { throw }
        Write-Warning $_.Exception.Message
        if ($ElevatedWorker) {
            $prompt = Get-AzurText 'Press Enter to return to the previous window.' 'Enter キーを押すと元の画面に戻ります。' '按 Enter 返回原視窗。'
            Read-Host $prompt | Out-Null
            exit 2
        }
    }
}

while ($true) {
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "`n操作を選択してください。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "`n請選擇操作模式" } else { "`nChoose a mode:" }) }) -ForegroundColor Yellow
    Write-Host (Get-AzurText '  [1] Clean cache only (no optimize, no launch)' '  [1] キャッシュの削除のみ' '  [1] 僅清理快取')
    Write-Host (Get-AzurText '  [3] Optimize + launch game (no clean)' '  [3] キャッシュを削除せずに最適化してゲームを起動' '  [3] 最佳化並啟動遊戲')
    Write-Host (Get-AzurText '  [4] Optimize only (power plan, no launch)' '  [4] パフォーマンス設定のみ適用' '  [4] 僅套用效能設定')
    Write-Host (Get-AzurText '[5] Optimize and launch JP with Foxo screen translation' '[5] 日本版を最適化して Foxo と一緒に起動' '[5] 最佳化日服並啟動 Foxo 螢幕翻譯')
    $stateLabel = if ($CompatibilityMode) { (Get-AzurText 'On' 'オン' '開啟') } else { (Get-AzurText 'Off' 'オフ' '關閉') }
    Write-Host ((Get-AzurText '  [6] Compatibility mode (official launcher): {0}' '  [6] 互換モード（公式ランチャーを使用）：{0}' '  [6] 相容模式（使用官方啟動器）：{0}') -f $stateLabel)
    Write-Host (Get-AzurText '  [0] Exit' '  [0] ツール一覧に戻る' '  [0] 返回工具選單')
    $pick = Read-AzurMenuNumber $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "番号を入力してください" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "請輸入選項編號" } else { "Enter number" }) })
    if ($null -eq $pick) { return }
    $choice = 0
    if (-not [int]::TryParse([string]$pick, [ref]$choice)) { $choice = -1 }
    if ($choice -eq 6) {
        try {
            Set-AzurLauncherCompatibility (!$CompatibilityMode)
            $CompatibilityMode = !$CompatibilityMode
        } catch { Write-Warning $_.Exception.Message }
        continue
    }
    if ($choice -notin 0, 1, 3, 4, 5) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "選択できる番号を入力してください。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "選項無效，請重新輸入。" } else { "Invalid choice. Please try again." }) }) -ForegroundColor Red; continue }
    if ($choice -eq 0) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "モード選択を終了しました。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "已離開模式選單。" } else { "Exited." }) }) -ForegroundColor DarkGray; return }
    try {
        Invoke-SelectedMode -Mode $choice
    } catch {
        Write-Warning $_.Exception.Message
    }
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAK/rnD6HUMMc6n
# Wkxevyn3Ztk5U/bV+204KtGQ+BOcZaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
# uEf6P6t3S1+IMA0GCSqGSIb3DQEBCwUAMDkxNzA1BgNVBAMMLkV4cEdpZnRpYSBB
# enVyIFByb21pbGlhIE9wdGltaXplciBDb2RlIFNpZ25pbmcwHhcNMjYxMTMwMjMz
# ODEzWhcNMjkxMTMwMjM0ODEzWjA5MTcwNQYDVQQDDC5FeHBHaWZ0aWEgQXp1ciBQ
# cm9taWxpYSBPcHRpbWl6ZXIgQ29kZSBTaWduaW5nMIIBojANBgkqhkiG9w0BAQEF
# AAOCAY8AMIIBigKCAYEA8KT4NVMMBUB4gkhxtI8ANkk+rB+Mqce56xdTORHpXMp8
# W5rybaCwA3BFHfd1WIDEQ46jEO8bcMM2hgF8uZEl0+VZ7+VN0SqVHstR7aXvv6s5
# EfUO8yWiQloyCHKHhJtimB2liB+3IysWu16K8pF+Ohz8kN3ZuiVNjQkX2myeTHgN
# ZmuMNNV+68B5hojJsoHNP9bVBq1u4+QPzjFAwLySgPMXPJwmntRCnwrmts48/rJA
# vSKbrtHeASYCGlyUv9WyoJRHH66LDOelkTmIZaMDaKKbCyaEMIQd/y4C5GlDMTbW
# QqRhtTrNLYmeW2iIh1/LZWsOLW45XOsiFVtUet7jdhXXdXP6wYu2FxAsgPZW7xqi
# tLz2kRgDnv+PE+xxAwVl4IUWr3NBZ04Xg3PQFSud9V3dpz50poDgePi900gqw7XV
# W290/5MU2QVoOdFPHrdtL2fIHYOzDb3KvaJOWvyNiXRCqKG2jbVAbu/n+pbHRJYk
# b6xj6msie+4fFfOFsaOdAgMBAAGjRjBEMA4GA1UdDwEB/wQEAwIHgDATBgNVHSUE
# DDAKBggrBgEFBQcDAzAdBgNVHQ4EFgQUJoTZ/dN4TbIHYBhPpxJNQPWFEi0wDQYJ
# KoZIhvcNAQELBQADggGBAHm8UJcyZYj0+El8ZYFsgXQAAMJa/UBXPmoV54AzYZ49
# i6KqfzcJ7lv/VnLgBK2QI1V+6d1MG/dF/Aopx3m4VSl7HObPToko9GXstu/4vTe7
# v2NB+LoteijYUqZ4QpnZaFwt7XOsCTHacXkv1VV2mjhO1IIbMq4W5i2gO3I4PRDb
# aSj04B4dgbVtwoQ/XCU4KEO+L9L/wbzReg5I3XhBU10ZKt+/zStQK78Fb+7nkQxk
# Cp1Zpmr+g19qAeEX3kuHwdRib0MJ7cgfzTMn3WV+ebW0tV4sVJCljA5uy674rVUj
# SkGJDrwSl/rmiGjRzhmABkL4L6xDIJAgixMk0+t/tb8EddjmN3xBCy2LV7XdugDm
# OIL+Yzmq+KaWIxq2gxgjBhkhMHe0j0KMTKOOywtcXPZ0y4XYNicKbqoxouLFuiX0
# 7qsJ30BmyfidG2uhhFb7Chn7mMWkq7Iel96b1fo2PTO7Asei9sqqb787QJzqkL7l
# MwhWJMCeOup41EXo1TV7eDGCAn8wggJ7AgEBME0wOTE3MDUGA1UEAwwuRXhwR2lm
# dGlhIEF6dXIgUHJvbWlsaWEgT3B0aW1pemVyIENvZGUgU2lnbmluZwIQJK6WGtDK
# x7hH+j+rd0tfiDANBglghkgBZQMEAgEFAKCBhDAYBgorBgEEAYI3AgEMMQowCKAC
# gAChAoAAMBkGCSqGSIb3DQEJAzEMBgorBgEEAYI3AgEEMBwGCisGAQQBgjcCAQsx
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCChG50CsRX18a/j3hosD7jX
# RUgs+iwu2G1QAJ1mn0Ax/TANBgkqhkiG9w0BAQEFAASCAYCAhBPGbnniBPUWLghJ
# 3GUal3yh5IdPiK/7y3hS6vcFEhV/0seOZfzoAL2TMlPvZ7qURzUiLIPTpjHX1wS9
# OQcT7jafCOkqggKNNTHuUseuLmbK5W7Aw5e3PmFktJTBq5+IoQ7hJgx6GEzbaYZ+
# YicM5QlAU9KL5wZ6wtR/AD2tBhFLtYX0jBjL/12iyrNgm24Kd7nAYw5lpJjjuEak
# ADcrlScX8u7zbt9Hg7mxuysz/nM56MvK2U4M2+ogcgsOoExCcxMHcE4F1ZS6Ii8I
# 9J6uwpXEgm9aJRr0z2prdFjQm7+YaT9ZwwD5hm3NtWWSsPL6c9NXEv5A59YzPalT
# YO9v9Lh3mq4D0aEF4i85BocYuyPCiafBS13hCC7goJQMejIYm20Z0IKUi5dlXsT7
# JfuZMXAAbfIFtCDnYocMgiSWOq/LSH8Yh0XMFZ5N7xUOyio3l0xS6Pnm6XdS89PH
# Fx+fo8NepRHBDhqA6NOsF4VQkiGZGpBn+gkiQ9UiwnOKTyg=
# SIG # End signature block
