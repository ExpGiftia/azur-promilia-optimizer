<#
.SYNOPSIS
  Azur Promilia (international servers: JP / KR / TW) one-click optimizer:
  clean the repeatedly-written shader cache + apply performance tweaks + launch the game.

.DESCRIPTION
  System-level and reversible only (safe with the ACE anti-cheat, see README.md):
    1) Clean  : remove the ~450 MB shader cache the game re-writes to %TEMP%\YostarJP on every launch;
    2) Optimize: High performance power plan, Game DVR off, close the background launcher, high game priority;
    3) Launch  : auto-detect the international client (registry + disk scan, no hardcoded paths) and start it.

  Interactive menu:
    [1] Clean cache only (no optimize, no launch)
    [2] Clean + optimize + launch game (all-in-one, recommended)
    [3] Optimize + launch game (no clean)
    [4] Optimize only (power plan, no launch)
    [5] Optimize and launch JP with Foxo screen translation
    [0] Exit

  Non-interactive examples:
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 2
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 1 -DryRun
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -DetectOnly

  -Mode        1/2/3/4/5/0; -1 shows the interactive menu (default)
  -ServerKey   optionally select JP, TW or KR; mode 5 always uses JP
  -DetectOnly  print detection results (client/cache/power) and exit
  -DryRun      cleaning in modes 1/2 is preview-only
  -WaitSeconds how long to wait for the game process (default 180)
  -Priority    game process priority Normal/AboveNormal/High (default High)
  -KeepLauncher  do not close the launcher after the game starts
  -ShutdownWsl   also shut down WSL2 to free memory (default off)
#>
[CmdletBinding()]
param(
    [ValidateSet(-1, 0, 1, 2, 3, 4, 5)]
    [int]$Mode = -1,
    [switch]$DetectOnly,
    [switch]$DryRun,
    [int]$WaitSeconds = 180,
    [ValidateSet('Normal', 'AboveNormal', 'High')]
    [string]$Priority = 'High',
    [switch]$KeepLauncher,
    [switch]$ShutdownWsl,
    [switch]$ElevatedWorker,
    [ValidateSet('JP', 'TW', 'KR')]
    [string]$ServerKey,
    [string]$SelectedLaunchPath,
    [string]$SelectedGamePath,
    [ValidateSet('en', 'ja-JP', 'zh-TW')]
    [string]$WorkerLanguage
)

if ($ElevatedWorker -and $WorkerLanguage) { $env:AZUR_OPTIMIZER_LANGUAGE = $WorkerLanguage }
$script:OptimizerEntryPath = $PSCommandPath
$ErrorActionPreference = 'Continue'
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

function Message($Japanese, $TraditionalChinese, $English) {
    switch ($env:AZUR_OPTIMIZER_LANGUAGE) {
        'ja-JP' { return $Japanese }
        'zh-TW' { return $TraditionalChinese }
        default { return $English }
    }
}
function Write-Banner {
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host (Message '  アズールプロミリア PC 最適化ツール（日本・韓国・台湾版）' '  藍色星原：旅謠（日／韓／台服）一鍵最佳化' '  Azur Promilia (JP / KR / TW) - One-Click Optimizer') -ForegroundColor Cyan
    Write-Host (Message '  キャッシュの削除・最適化・ゲームの起動' '  清理快取、效能最佳化及啟動遊戲' '  Clean cache + Performance tweaks + Launch') -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan
}

# ---------- Detection ----------
if ($DetectOnly) {
    Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force -ErrorAction Stop
    $clients = @(Get-AzurClients)
    Write-Banner
    Write-Host "`n[1] Game client detection (international only):" -ForegroundColor Cyan
    if ($clients.Count -eq 0) {
        Write-Host "  Not found. Make sure the international client is installed." -ForegroundColor DarkYellow
        Write-Host "  Auto-detection scans: registry uninstall info + <drive>:\YostarGames folders." -ForegroundColor DarkGray
    } else {
        foreach ($c in $clients) {
            Write-Host ("  [{0}] {1}" -f $c.Label, $c.InstallDir)
            if ($c.ExePath)      { Write-Host ("       game:    {0}" -f $c.ExePath) }
            if ($c.LauncherPath) { Write-Host ("       launcher:{0}" -f $c.LauncherPath) }
        }
    }
    Write-Host "`n[2] Cache directory:" -ForegroundColor Cyan
    foreach ($p in (Get-AzurCachePaths)) {
        if (-not (Test-Path -LiteralPath $p)) { Write-Host ("  [missing] {0}" -f $p) -ForegroundColor DarkGray; continue }
        $isLink = Test-IsJunction $p
        $files = @(Get-ChildItem -LiteralPath $p -File -Recurse -Force -ErrorAction SilentlyContinue)
        $mb = [math]::Round((($files | Measure-Object Length -Sum).Sum) / 1MB, 1)
        if ($isLink) {
            Write-Host ("  [junction] {0} -> {1} ({2} files / {3} MB)" -f $p, (Get-JunctionTarget $p), $files.Count, $mb) -ForegroundColor Green
        } else {
            Write-Host ("  [real dir] {0} ({1} files / {2} MB - still on the system drive)" -f $p, $files.Count, $mb) -ForegroundColor Yellow
        }
    }
    Write-Host "`n[3] Active power plan:" -ForegroundColor Cyan
    $active = Get-AzurActiveScheme
    $label = switch ($active) {
        '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' { 'High performance' }
        '381b4222-f694-41f0-9685-ff5bb260df2e' { 'Balanced' }
        'e9a42b02-d5df-448d-aa00-03f14749eb61' { 'Ultimate performance (if available)' }
        default { $active }
    }
    Write-Host ("  {0}  ({1})" -f $label, $active)
    Write-Host "`n[4] Running game/launcher processes:" -ForegroundColor Cyan
    $rp = @(Get-RunningGameProcesses)
    if ($rp.Count -eq 0) { Write-Host "  none" } else { $rp | Select-Object -First 5 Id, ProcessName | Format-Table -AutoSize | Out-Host }
    return
}

# ---------- Menu ----------
function Select-LaunchClient {
    param($Clients, [string]$Key)
    if (!$Key -and $Clients.Count) { $Key = $Clients[0].Key }
    $candidates = @($Clients | Where-Object Key -eq $Key)
    $gameOnly = $null
    $launcherOnly = $null
    foreach ($client in $candidates) {
        $hasGame = $client.ExePath -and (Test-Path -LiteralPath $client.ExePath -PathType Leaf)
        $hasLauncher = $client.LauncherPath -and (Test-Path -LiteralPath $client.LauncherPath -PathType Leaf)
        if ($hasGame -and $hasLauncher) { return $client }
        if ($hasGame -and !$gameOnly) { $gameOnly = $client }
        if ($hasLauncher -and !$launcherOnly) { $launcherOnly = $client }
    }
    if ($gameOnly) { return $gameOnly }
    return $launcherOnly
}

function Get-JapaneseFoxoRoot {
    $root = $env:AZUR_FOXO_HOME
    if (-not $root) {
        $root = [IO.Path]::Combine((Split-Path (Split-Path $PSScriptRoot)), 'work', 'Foxo')
    }
    if ($root -notmatch '^(?:[a-zA-Z]:[\\/]|\\\\[^\\]+\\[^\\]+)') {
        Write-Warning (Message 'AZUR_FOXO_HOME には Foxo のフォルダーを絶対パスで指定してください。' '請將 AZUR_FOXO_HOME 設為 Foxo 資料夾的完整路徑。' 'Set AZUR_FOXO_HOME to the full path of the Foxo folder.')
        return
    }
    foreach ($file in 'foxo\__main__.py', 'requirements.txt', '.venv312\pyvenv.cfg', '.venv312\Scripts\python.exe', '.venv312\Scripts\pythonw.exe') {
        if (-not (Test-Path -LiteralPath ([IO.Path]::Combine($root, $file)) -PathType Leaf -ErrorAction SilentlyContinue)) {
            Write-Warning ((Message 'Foxo のフォルダーに必要なファイルがありません。{0} / {1}' 'Foxo 資料夾缺少必要檔案。{0} / {1}' 'Missing file in the Foxo installation: {0} / {1}') -f $root, $file)
            Write-Host 'https://github.com/miaoyu2233/Foxo#readme'
            Write-Host (Message 'Foxo のルートフォルダーで、README に従って Python 3.12 の仮想環境 .venv312 と依存パッケージを準備してください。' '請依照 README，在 Foxo 根目錄建立 Python 3.12 虛擬環境 .venv312 並安裝相依套件。' 'Follow the README to create the .venv312 Python 3.12 environment and install the dependencies in the Foxo source folder.')
            Write-Host (Message '別の場所にインストールした場合は、AZUR_FOXO_HOME にそのフォルダーを指定してください。' '若安裝於其他位置，請將 AZUR_FOXO_HOME 指向該資料夾。' 'For another installation location, set AZUR_FOXO_HOME to that folder.')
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
                Write-Warning (Message 'Python 3.12 と requirements.txt の依存パッケージをご確認ください。' '請確認 Python 3.12 與 requirements.txt 列出的相依套件皆已安裝。' 'Check Python 3.12 and the packages listed in requirements.txt.')
                if ($output) { Write-Host ($output | Out-String) }
                return
            }
        } finally {
            Pop-Location
        }
    } catch {
        Write-Warning ((Message 'Foxo の環境を確認できませんでした。{0}' '無法檢查 Foxo 環境。{0}' 'Could not check the Foxo environment: {0}') -f $_.Exception.Message)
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
            Write-Host (Message 'Foxo はすでに起動しています。翻訳対象のウィンドウが AzurPromiliaJP になっているかご確認ください。' 'Foxo 已在執行，請確認翻譯目標視窗為 AzurPromiliaJP。' 'Foxo is already running. Check that its translation window is bound to AzurPromiliaJP.')
            return
        }
        Start-Process -FilePath $python -ArgumentList '-m foxo' -WorkingDirectory $Root -ErrorAction Stop
        $deadline = (Get-Date).AddSeconds(6)
        do {
            Start-Sleep -Milliseconds 750
            $running = Get-FoxoProcess
        } until ($running -or (Get-Date) -ge $deadline)
        if ($running) {
            Write-Host (Message 'Foxo を検出しました。Foxo のアプリウィンドウ翻訳で AzurPromiliaJP を選択してください。' '已偵測到 Foxo。請在應用程式視窗翻譯中選擇 AzurPromiliaJP。' 'Foxo detected. In Foxo, select application-window translation and choose AzurPromiliaJP.')
        } else {
            Write-Warning ((Message 'Foxo を検出できませんでした。{0} で run_foxo.bat を実行して環境をご確認ください。' '未偵測到 Foxo，請在 {0} 執行 run_foxo.bat 檢查環境。' 'Foxo was not detected. Run run_foxo.bat in {0} to check the installation.') -f $Root)
        }
    } catch {
        Write-Warning ((Message 'Foxo の起動を確認できませんでした。{0}' '無法確認 Foxo 是否已啟動。{0}' 'Could not verify Foxo startup: {0}') -f $_.Exception.Message)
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
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "`n削除から起動まで続けて行うには、モード 2 を選択してください。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "`n若要一次完成快取清理、最佳化和啟動，請選擇模式 2。" } else { "`nTip: use mode 2 to clean + optimize + launch in one go." }) }) -ForegroundColor DarkGray
        return
    }

    # ---------- Modes 2/3/4 ----------
    if ($Mode -in 2, 3, 5) {
        $clients = @(Get-AzurClients)
        if ($ElevatedWorker -and $SelectedLaunchPath) {
            $clients = @($clients | Where-Object {
                ($_.LauncherPath -eq $SelectedLaunchPath -or $_.ExePath -eq $SelectedLaunchPath) -and
                (!$SelectedGamePath -or $_.ExePath -eq $SelectedGamePath)
            })
        }
        $key = $ServerKey
        if ($Mode -eq 5) {
            if ($key -and $key -ne 'JP') { throw (Message 'Foxo を使用できるのは日本版のみです。' 'Foxo 選項僅適用於日服。' 'Foxo mode requires the JP client.') }
            $key = 'JP'
        }
        $client = Select-LaunchClient $clients $key
        if (!$client) { throw (Message '対象のクライアントが見つかりません。インストール先をご確認ください。' '找不到指定的遊戲用戶端，請確認安裝位置。' 'The selected game client was not found. Check the installation.') }
        $gamePath = $client.ExePath
        if ($gamePath -and !(Test-Path -LiteralPath $gamePath -PathType Leaf)) { $gamePath = $null }
        $startPath = $client.LauncherPath
        if (!$startPath -or !(Test-Path -LiteralPath $startPath -PathType Leaf)) { $startPath = $gamePath }
        if (-not $startPath -or -not (Test-Path -LiteralPath $startPath -PathType Leaf)) {
            throw (Message '起動ファイルが見つかりません。インストール先をご確認ください。' '找不到啟動程式，請確認安裝位置。' 'Launcher or game executable not found. Please check the installation.')
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        if ($Mode -eq 5) {
            if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
                throw (Message '通常の権限で BAT ファイルを開き直してください。最適化に必要な管理者権限は別途要求されます。' '請以一般使用者身分重新開啟 BAT。最佳化步驟會另外要求系統管理員權限。' 'Reopen the BAT launcher as a standard user. Optimization requests elevation separately.')
            }
            $foxoRoot = Get-JapaneseFoxoRoot
            if (!$foxoRoot) { throw (Message 'Foxo の環境を確認できなかったため、ゲームの起動を中止しました。' 'Foxo 環境未就緒，已取消啟動遊戲。' 'Game launch cancelled because the Foxo environment is not ready.') }
        }
        if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            if ($ElevatedWorker) { throw (Message '管理者権限を取得できませんでした。' '未取得系統管理員權限。' 'Administrator privileges were not granted.') }
            Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'パフォーマンスを最適化するには、ユーザー アカウント制御（UAC）の画面で「はい」を選択してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請在 Windows 使用者帳戶控制（UAC）視窗選擇「是」，以系統管理員身分執行。' } else { 'Confirm the Windows UAC prompt to run optimization as administrator.' }) }) -ForegroundColor Yellow
            $workerMode = if ($Mode -eq 5) { 3 } else { $Mode }
            $lang = if ($env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') { $env:AZUR_OPTIMIZER_LANGUAGE } else { 'en' }
            $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $script:OptimizerEntryPath),
                '-ElevatedWorker', '-WorkerLanguage', $lang, '-Mode', $workerMode, '-WaitSeconds', $WaitSeconds, '-Priority', $Priority)
            $arguments += @('-ServerKey', $client.Key, '-SelectedLaunchPath', ('"{0}"' -f $startPath))
            if ($gamePath) { $arguments += @('-SelectedGamePath', ('"{0}"' -f $gamePath)) }
            if ($DryRun) { $arguments += '-DryRun' }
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
                if ($child.ExitCode -ne 0) { throw "PowerShell exit code: $($child.ExitCode)" }
            } catch {
                throw ((Message '管理者権限での操作が失敗したか、キャンセルされました。{0}' '系統管理員操作失敗或已取消。{0}' 'Elevated launch failed or was cancelled: {0}') -f $_.Exception.Message)
            }
            if ($Mode -eq 5) { Start-JapaneseFoxo -Root $foxoRoot }
            return
        }
    }

    $doClean  = ($Mode -eq 2)
    $doLaunch = ($Mode -eq 2 -or $Mode -eq 3)

    if ($doClean) {
        Write-Host "`n[Cache] Checking the cache..." -ForegroundColor Yellow
        $rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$false)
        foreach ($r in $rows) {
            if ($r.Path -eq '(total)') { continue }
            $mb = [math]::Round($r.Bytes / 1MB, 1)
            if ($r.Exists) { Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "  [{0}] {1} → {2} ファイル / {3} MB" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  [{0}] {1} → {2} 個檔案／{3} MB" } else { "  [{0}] {1} -> {2} files / {3} MB" }) }) -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor Green }
        }
        $total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1
        Write-Host ("  Cache total: {0} files / {1:N1} MB{2}" -f $total.Files, ($total.Bytes / 1MB), $(if ($DryRun) { ' (DryRun preview)' } else { '' })) -ForegroundColor Green
    }

    Write-Host (Message '[システム] パフォーマンス設定を適用しています。' '[系統] 正在套用效能設定……' '[System] Applying performance settings...') -ForegroundColor Yellow

    if (Set-AzurHighPerformancePowerPlan -StateFile $StateFile) {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  已確認效能電源計畫生效。" } else { "  Performance power plan verified." }) -ForegroundColor Green
    } else {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  無法切換電源計畫。" } else { "  Power plan switch failed." }) -ForegroundColor DarkYellow
        Write-Host "  Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to 'Best performance', or run this script once as admin (it will create the plan)." -ForegroundColor DarkYellow
    }

    & (Join-Path $PSScriptRoot 'lib\Set-AzurGameCapture.ps1')

    if ($ShutdownWsl) {
        if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
            wsl --shutdown
            if ($LASTEXITCODE -eq 0) { Write-Host "  WSL shutdown command succeeded." } else { Write-Warning ("WSL shutdown failed: {0}" -f $LASTEXITCODE) }
        } else {
            Write-Host "  WSL not found, skipped." -ForegroundColor DarkGray
        }
    }

    if ($Mode -eq 4) {
        Write-Host "`nPerformance tweaks applied (game not launched). Run .\Restore-Performance.ps1 after gaming." -ForegroundColor Cyan
        return
    }

    # ---------- Launch ----------
    if (-not $doLaunch) { return }

    Write-Host ((Message '[起動] 対象のクライアント：{0}（{1}）' '[啟動] 目標用戶端：{0}（{1}）' '[Launch] Client: {0} ({1})') -f $client.Label, $client.InstallDir) -ForegroundColor Yellow

    $launch = @{ FilePath = $startPath; ErrorAction = 'Stop' }
    $programLabel = if ($startPath -eq $client.LauncherPath) { 'launcher' } else { 'game executable' }
    $startedProcess = Start-Process @launch -PassThru
    Write-Host ("  Started {0}: {1}" -f $programLabel, $startPath) -ForegroundColor Green

    $procName = if ($gamePath) { [IO.Path]::GetFileNameWithoutExtension($gamePath) }
                elseif ($client.Key -eq 'JP') { 'AzurPromiliaJP' }
                else { 'AzurPromilia*' }
    $installPrefix = if ($client.InstallDir) { [IO.Path]::GetFullPath($client.InstallDir).TrimEnd('\') + '\' }
    $sessionId = (Get-Process -Id $PID).SessionId

    Write-Host ((Message '  ゲームの起動を待っています（{0}、最大 {1} 秒）。' '  正在等待遊戲程序 {0}（最多 {1} 秒）……' '  Waiting for game process {0} (up to {1} s)...') -f $procName, $WaitSeconds) -ForegroundColor DarkGray
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    $game = $null
    while ((Get-Date) -lt $deadline) {
        $game = @(Get-Process -Name $procName -ErrorAction SilentlyContinue | Where-Object {
            if ($_.SessionId -ne $sessionId) { return $false }
            if ($gamePath) { return $_.Path -eq $gamePath }
            if ($client.Key -eq 'JP') { return $true }
            return $installPrefix -and $_.Path -and $_.Path.StartsWith($installPrefix, [StringComparison]::OrdinalIgnoreCase) -and
                $_.ProcessName -notmatch 'launcher|crash|anti.?cheat' -and $_.Path -ne $startPath
        })
        if (!$gamePath -and $game.Count -gt 1) { throw (Message '同名のゲームが複数起動しているため、対象を特定できません。' '偵測到多個同名遊戲程序，無法確認目標。' 'Multiple game processes match. The selected installation could not be identified.') }
        if ($game.Count -gt 0) { break }
        Start-Sleep -Seconds 2
    }

    if ($game.Count -eq 0) {
        throw (Message 'ゲームの起動待機がタイムアウトしました。ランチャーの更新やログインをご確認ください。' '等待遊戲程序逾時，請確認啟動器是否正在更新或等待登入。' 'Timed out waiting for the game process. Check the launcher for updates or login prompts.')
    }
    Write-Host ((Message '  ゲームを検出しました：{0}（PID {1}）' '  已偵測到遊戲程序 {0}（PID {1}）。' '  Game process found: {0} (PID {1})') -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

    # Close launcher (core tweak: the launcher steals CPU/RAM)
    if ($client.Key -eq 'JP') {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームも終了する場合があるため、日本版のランチャーは起動したままにします。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '關閉日服啟動器可能連同遊戲一起結束，因此會保留日服啟動器。' } else { 'The JP launcher will stay open because closing it can also exit the game.' }) }) -ForegroundColor DarkYellow
    } elseif (-not $KeepLauncher -and $client.LauncherPath) {
        $readyGame = $null
        do {
            foreach ($process in $game) {
                $process.Refresh()
                if (!$process.HasExited -and $process.MainWindowHandle -ne [IntPtr]::Zero) {
                    $readyGame = $process
                    break
                }
            }
            if ($readyGame -or (Get-Date) -ge $deadline) { break }
            Start-Sleep -Milliseconds 500
        } while ($true)

        if ($readyGame) {
            Start-Sleep -Seconds 5
            $readyGame.Refresh()
        }
        if (!$readyGame -or $readyGame.HasExited -or $readyGame.MainWindowHandle -eq [IntPtr]::Zero) {
            Write-Warning $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '遊戲主視窗尚未就緒，會保留啟動器。' } else { 'The game window is not ready. The launcher will stay open.' })
            return
        }

        $launchers = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
            ($_.Path -and $_.Path -ieq $client.LauncherPath) -or
            ($startPath -ieq $client.LauncherPath -and $_.Id -eq $startedProcess.Id)
        })
        foreach ($l in $launchers) {
            try {
                Stop-Process -InputObject $l -Force -ErrorAction Stop
                if ($l.WaitForExit(5000)) {
                    Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  已關閉啟動器 {0}（PID {1}）。" } else { "  Launcher closed: {0} (PID {1})" }) -f $l.ProcessName, $l.Id) -ForegroundColor Green
                } else { Write-Warning ("PID {0}: timeout" -f $l.Id) }
            } catch { Write-Warning $_.Exception.Message }
        }
        if ($launchers.Count -eq 0) { Write-Host "  No verified launcher process found. Check whether the launcher is still running." -ForegroundColor DarkGray }
    }

    # High priority
    $pc = [System.Diagnostics.ProcessPriorityClass]::High
    try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
    foreach ($p in $game) {
        try { $p.PriorityClass = $pc; Write-Host ("  {0} (PID {1}) priority set to {2}" -f $p.ProcessName, $p.Id, $Priority) -ForegroundColor Green } catch { Write-Warning ("Failed to set process priority: {0}" -f $_.Exception.Message) }
    }

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { " 啟動流程結束。遊戲內設定建議：" } else { " Launch steps finished. In-game recommendations:" }) -ForegroundColor Cyan
    Write-Host "   - Turn OFF DLSS (it causes frame drops in this game), use FSR or native+TAA" -ForegroundColor Yellow
    Write-Host "   - Disable dynamic resolution; cap FPS to your refresh rate" -ForegroundColor Yellow
    Write-Host "   - Getting worse over time = memory leak; fully restart the game" -ForegroundColor Yellow
    Write-Host "   - Run .\Restore-Performance.ps1 when you finish playing" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Cyan
}

Write-Banner
if ($Mode -ne -1) {
    if ($Mode -eq 0) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "モード選択を終了しました。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "已離開模式選單。" } else { "Exited." }) }) -ForegroundColor DarkGray; return }
    try {
        Invoke-SelectedMode -Mode $Mode
        return
    } catch {
        Write-Warning $_.Exception.Message
        if ($ElevatedWorker) {
            $prompt = Message 'Enter キーを押すと元の画面に戻ります。' '按 Enter 返回原視窗。' 'Press Enter to return to the previous window.'
            Read-Host $prompt | Out-Null
            exit 2
        }
    }
}

while ($true) {
    Write-Host (Message '操作を選択してください。' '請選擇操作模式' 'Choose a mode:') -ForegroundColor Yellow
    Write-Host (Message '[1] キャッシュのみ削除' '[1] 僅清理快取' '[1] Clean cache only')
    Write-Host (Message '[2] キャッシュを削除して最適化・起動' '[2] 清理快取、最佳化並啟動遊戲' '[2] Clean, optimize and launch')
    Write-Host (Message '[3] 最適化して起動' '[3] 最佳化並啟動遊戲' '[3] Optimize and launch')
    Write-Host (Message '[4] 最適化のみ' '[4] 僅套用效能設定' '[4] Optimize only')
    Write-Host (Message '[5] 日本版を最適化して Foxo と一緒に起動' '[5] 最佳化日服並啟動 Foxo 螢幕翻譯' '[5] Optimize and launch JP with Foxo screen translation')
    Write-Host (Message '[0] 戻る' '[0] 返回' '[0] Back')
    $pick = Read-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "番号を入力してください" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "請輸入選項編號" } else { "Enter number" }) })
    if ($null -ne $pick -and $env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') { $pick = $pick.Trim().Normalize([Text.NormalizationForm]::FormKC) }
    if ($null -eq $pick) { return }
    $choice = 0
    if (-not [int]::TryParse([string]$pick, [ref]$choice)) { $choice = -1 }
    if ($choice -lt 0 -or $choice -gt 5) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "選択できる番号を入力してください。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "選項無效，請重新輸入。" } else { "Invalid choice. Please try again." }) }) -ForegroundColor Red; continue }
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
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCDQ7lQ9eGu7PDzK
# 4ItYcR+rp2wHuYpLNEIysomiAjRPhKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCB3z4Re+qyb8w2STXKfnURA
# R0d5F3JomzxvxmMzwYHkOjANBgkqhkiG9w0BAQEFAASCAYC3qnvmD/Ixzhtc8Sfb
# X8etkGqxvUCBjxzCv3Og54y1WviDSPGzsQx2wPPQgZzDYtANzflOOcA/ja4eDp27
# 5EqzdLR/zDUQ5QRQQUfv9igSG1P1qUgBb3EoFpZFKioDT/zJd6Ows40Yvv7e/qAV
# AYiGyPoRlrnhW/A3ypShtr93pQupV0aBW9TK0muCx4gyponKdy3O+xNqWcxidKf3
# hDs92uy8K8WU9Ob44FeHa4IeEaDN6UyyRtruvlj05kJAQnkdT5JBgKlHHGCxVNrH
# Q3uLjlKkOEb9FsmmVaaGzc10UIuqF8ZuXObiquc2Vy3/42eDuEv+oQT7LuIGc0gO
# f1//xJvq3Kx+TAGfuFIn6G4SLVHgvUf69xbHSCXB9+hFoL2vtIgl33tEycsursbf
# z38xZ9yp69F/CQCV3mmkfYzXmy27pZLKv+8xLtsnBqNAJ3fK1js1lImUoJwrKOnN
# aLLJtpHI+wb/Md8RMRFAfEGkmfxHIlF4+Lck3LW83GMY87w=
# SIG # End signature block
