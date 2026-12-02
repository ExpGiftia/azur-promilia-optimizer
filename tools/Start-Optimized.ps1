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
    [0] Exit

  Non-interactive examples:
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 2
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 1 -DryRun
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -DetectOnly

  -Mode        1/2/3/4/0; -1 shows the interactive menu (default)
  -DetectOnly  print detection results (client/cache/power) and exit
  -DryRun      cleaning in modes 1/2 is preview-only
  -WaitSeconds how long to wait for the game process (default 180)
  -Priority    game process priority Normal/AboveNormal/High (default High)
  -KeepLauncher  do not close the launcher after the game starts
  -ShutdownWsl   also shut down WSL2 to free memory (default off)
#>
[CmdletBinding()]
param(
    [ValidateSet(-1, 0, 1, 2, 3, 4)]
    [int]$Mode = -1,
    [switch]$DetectOnly,
    [switch]$DryRun,
    [int]$WaitSeconds = 180,
    [ValidateSet('Normal', 'AboveNormal', 'High')]
    [string]$Priority = 'High',
    [switch]$KeepLauncher,
    [switch]$ShutdownWsl,
    [switch]$ElevatedWorker,
    [ValidateSet('en','ja-JP','zh-TW')][string]$UiLanguage
)

. (Join-Path $PSScriptRoot 'lib\Azur-Language.ps1')

if ($UiLanguage) { $env:AZUR_OPTIMIZER_LANGUAGE = $UiLanguage }
$script:OptimizerEntryPath = $PSCommandPath
$ErrorActionPreference = 'Continue'
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

function Write-Banner {
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host (Get-AzurText '  Azur Promilia (JP / KR / TW) - One-Click Optimizer' '  アズールプロミリア 最適化ツール（日本・韓国・台湾版）' '  藍色星原：旅謠（日／韓／台服）一鍵最佳化') -ForegroundColor Cyan
    Write-Host (Get-AzurText '  Clean cache + Performance tweaks + Launch' '  キャッシュの削除・パフォーマンス設定・ゲームの起動' '  清理快取、效能最佳化及啟動遊戲') -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan
}

# ---------- Detection ----------
if ($DetectOnly) {
    Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force -ErrorAction Stop
    $clients = @(Get-AzurClients)
    Write-Banner
    Write-Host (Get-AzurText "`n[1] Game client detection (international only):" "`n[1] 検出したクライアント（海外版）") -ForegroundColor Cyan
    if ($clients.Count -eq 0) {
        Write-Host (Get-AzurText '  Not found. Make sure the international client is installed.' '  クライアントが見つかりません。インストール先をご確認ください。') -ForegroundColor DarkYellow
        Write-Host (Get-AzurText '  Auto-detection scans: registry uninstall info + <drive>:\YostarGames folders.' '  レジストリのインストール情報と各ドライブの YostarGames フォルダーを検索します。') -ForegroundColor DarkGray
    } else {
        foreach ($c in $clients) {
            Write-Host ("  [{0}] {1}" -f $c.Label, $c.InstallDir)
            if ($c.ExePath)      { Write-Host ((Get-AzurText '       game:    {0}' '       ゲーム：{0}') -f $c.ExePath) }
            if ($c.LauncherPath) { Write-Host ((Get-AzurText '       launcher:{0}' '       ランチャー：{0}') -f $c.LauncherPath) }
        }
    }
    Write-Host (Get-AzurText "`n[2] Cache directory:" "`n[2] キャッシュの保存先") -ForegroundColor Cyan
    foreach ($p in (Get-AzurCachePaths)) {
        if (-not (Test-Path -LiteralPath $p)) { Write-Host ((Get-AzurText '  [missing] {0}' '  [対象なし] {0}') -f $p) -ForegroundColor DarkGray; continue }
        $isLink = Test-IsJunction $p
        $files = @(Get-AzurShaderFiles $p)
        $mb = [math]::Round((($files | Measure-Object Length -Sum).Sum) / 1MB, 1)
        if ($isLink) {
            Write-Host ((Get-AzurText '  [junction] {0} -> {1} ({2} files / {3} MB)' '  [ジャンクション] {0} → {1}（{2} ファイル / {3} MB）') -f $p, (Get-JunctionTarget $p), $files.Count, $mb) -ForegroundColor Green
        } else {
            Write-Host ((Get-AzurText '  [real dir] {0} ({1} files / {2} MB - still on the system drive)' '  [フォルダー] {0}（{1} ファイル / {2} MB）') -f $p, $files.Count, $mb) -ForegroundColor Yellow
        }
    }
    Write-Host (Get-AzurText "`n[3] Active power plan:" "`n[3] 現在の電源プラン") -ForegroundColor Cyan
    $active = Get-AzurActiveScheme
    $label = switch ($active) {
        '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' { (Get-AzurText 'High performance' '高パフォーマンス') }
        '381b4222-f694-41f0-9685-ff5bb260df2e' { (Get-AzurText 'Balanced' 'バランス') }
        'e9a42b02-d5df-448d-aa00-03f14749eb61' { (Get-AzurText 'Ultimate performance (if available)' '究極のパフォーマンス') }
        default { $active }
    }
    Write-Host ("  {0}  ({1})" -f $label, $active)
    Write-Host (Get-AzurText "`n[4] Running game/launcher processes:" "`n[4] 起動中のゲームとランチャー") -ForegroundColor Cyan
    $rp = @(Get-RunningGameProcesses)
    if ($rp.Count -eq 0) { Write-Host (Get-AzurText '  none' '  なし') } else { $rp | Select-Object -First 5 Id, ProcessName | Format-Table -AutoSize | Out-Host }
    return
}

# ---------- Menu ----------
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
    if ($Mode -in 2, 3) {
        $client = @(Get-AzurClients) | Select-Object -First 1
        if (-not $client) { throw (Get-AzurText 'Game client not detected. Please check the installation.' 'クライアントが見つかりません。インストール先をご確認ください。' '找不到遊戲用戶端，請確認安裝位置。') }
        $startPath = if ($client.LauncherPath) { $client.LauncherPath } else { $client.ExePath }
        if (-not $startPath -or -not (Test-Path -LiteralPath $startPath -PathType Leaf)) {
            throw (Get-AzurText 'Launcher or game executable not found. Please check the installation.' '起動ファイルが見つかりません。インストール先をご確認ください。' '找不到啟動程式，請確認安裝位置。')
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            if ($ElevatedWorker) { throw (Get-AzurText 'Administrator privileges were not granted.' '管理者権限を取得できませんでした。' '未取得系統管理員權限。') }
            Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'パフォーマンスを最適化するには、ユーザー アカウント制御（UAC）の画面で「はい」を選択してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請在 Windows 使用者帳戶控制（UAC）視窗選擇「是」，以系統管理員身分執行。' } else { 'Confirm the Windows UAC prompt to run optimization as administrator.' }) }) -ForegroundColor Yellow
            $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $script:OptimizerEntryPath),
                '-ElevatedWorker', '-Mode', $Mode, '-WaitSeconds', $WaitSeconds, '-Priority', $Priority)
            if ($DryRun) { $arguments += '-DryRun' }
            if ($env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') { $arguments += @('-UiLanguage', $env:AZUR_OPTIMIZER_LANGUAGE) }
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
                if ($child.ExitCode -ne 0) { throw (Get-AzurText "PowerShell exit code: $($child.ExitCode)" "PowerShell の終了コード：$($child.ExitCode)") }
            } catch {
                throw ((Get-AzurText 'Elevated launch failed or was cancelled: {0}' '管理者権限での起動に失敗したか、操作が取り消されました。{0}') -f $_.Exception.Message)
            }
            return
        }
    }

    $doClean  = ($Mode -eq 2)
    $doLaunch = ($Mode -eq 2 -or $Mode -eq 3)

    if ($doClean) {
        Write-Host (Get-AzurText "`n[Cache] Checking the cache..." "`n【キャッシュ】削除対象を確認しています。") -ForegroundColor Yellow
        $rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$false)
        foreach ($r in $rows) {
            if ($r.Path -eq '(total)') { continue }
            $mb = [math]::Round($r.Bytes / 1MB, 1)
            if ($r.Exists) { Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "  [{0}] {1} → {2} ファイル / {3} MB" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "  [{0}] {1} → {2} 個檔案／{3} MB" } else { "  [{0}] {1} -> {2} files / {3} MB" }) }) -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor Green }
        }
        $total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1
        Write-Host ((Get-AzurText '  Cache total: {0} files / {1:N1} MB{2}' '  合計 {0} ファイル / {1:N1} MB{2}') -f $total.Files, ($total.Bytes / 1MB), $(if ($DryRun) { (Get-AzurText ' (DryRun preview)' '（プレビュー）') } else { '' })) -ForegroundColor Green
    }

    Write-Host (Get-AzurText "`n[System] Applying performance settings..." "`n【システム】パフォーマンス設定を適用しています。" "`n[系統] 正在套用效能設定……") -ForegroundColor Yellow

    if (Set-AzurHighPerformancePowerPlan -StateFile $StateFile) {
        Write-Host (Get-AzurText '  Performance power plan verified.' '  電源プランの切り替えを確認しました。' '  已確認效能電源計畫生效。') -ForegroundColor Green
    } else {
        Write-Host (Get-AzurText '  Power plan switch failed.' '  電源プランを切り替えられませんでした。' '  無法切換電源計畫。') -ForegroundColor DarkYellow
        Write-Host (Get-AzurText '  Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to ''Best performance'', or run this script once as admin (it will create the plan).' '  Windows 11 のモダン スタンバイ対応 PC では、電源プランが表示されない場合があります。「設定」で電源モードをご確認ください。') -ForegroundColor DarkYellow
    }

    & (Join-Path $PSScriptRoot 'lib\Set-AzurGameCapture.ps1')

    if ($ShutdownWsl) {
        if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
            wsl --shutdown
            if ($LASTEXITCODE -eq 0) { Write-Host (Get-AzurText '  WSL shutdown command succeeded.' '  WSL を終了しました。') } else { Write-Warning ((Get-AzurText 'WSL shutdown failed: {0}' 'WSL を終了できませんでした（終了コード {0}）。') -f $LASTEXITCODE) }
        } else {
            Write-Host (Get-AzurText '  WSL not found, skipped.' '  WSL が見つからないため、この手順をスキップしました。') -ForegroundColor DarkGray
        }
    }

    if ($Mode -eq 4) {
        Write-Host (Get-AzurText "`nPerformance tweaks applied (game not launched). Run .\Restore-Performance.ps1 after gaming." "`nパフォーマンス設定を適用しました。元に戻すには「設定の復元」を選んでください。") -ForegroundColor Cyan
        return
    }

    # ---------- Launch ----------
    if (-not $doLaunch) { return }

    $client = @(Get-AzurClients) | Select-Object -First 1
    if (-not $client) {
        Write-Host (Get-AzurText "`n[3/3] International client not auto-detected." "`n海外版のクライアントが見つかりませんでした。") -ForegroundColor Red
        Write-Host (Get-AzurText '  Launch the game manually, then run .\Optimize-Performance.ps1 to finish the tweaks.' '  ゲームを手動で起動し、ツール一覧から「パフォーマンスの最適化」を選んでください。') -ForegroundColor Yellow
        Write-Host (Get-AzurText '  (Detection scans registry uninstall info and <drive>:\YostarGames folders.)' '  レジストリのインストール情報と各ドライブの YostarGames フォルダーを検索します。') -ForegroundColor Yellow
        return
    }

    Write-Host ((Get-AzurText "`n[Launch] Client: {0} ({1})" "`n【起動】対象のクライアント：{0}（{1}）" "`n[啟動] 目標客戶端：{0}（{1}）") -f $client.Label, $client.InstallDir) -ForegroundColor Yellow

    $startPath = $client.LauncherPath
    if (-not $startPath) { $startPath = $client.ExePath }

    if (-not $startPath -or -not (Test-Path -LiteralPath $startPath)) {
        Write-Host (Get-AzurText '  Cannot find a startable program. Launch the game manually.' '  起動ファイルが見つかりません。ゲームを手動で起動してください。') -ForegroundColor Red
        return
    }
    $launch = @{ FilePath = $startPath; ErrorAction = 'Stop' }
    $programLabel = if ($client.LauncherPath) { (Get-AzurText 'launcher' 'ランチャー') } else { (Get-AzurText 'game executable' 'ゲーム') }
    $startedProcess = Start-Process @launch -PassThru
    Write-Host ((Get-AzurText '  Started {0}: {1}' '  {0}を起動しました：{1}') -f $programLabel, $startPath) -ForegroundColor Green

    $procName = ''
    if ($client.ExePath) { $procName = [System.IO.Path]::GetFileNameWithoutExtension($client.ExePath) }
    if (-not $procName) { $procName = 'AzurPromiliaJP' }

    Write-Host ((Get-AzurText '  Waiting for game process {0} (up to {1} s)...' '  ゲームプロセス {0} の起動を待っています（最大 {1} 秒）。' '  正在等待遊戲處理程序 {0}（最多 {1} 秒）……') -f $procName, $WaitSeconds) -ForegroundColor DarkGray
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    $game = $null
    while ((Get-Date) -lt $deadline) {
        $game = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -ieq $procName })
        if ($game.Count -gt 0) { break }
        Start-Sleep -Seconds 2
    }

    if ($game.Count -eq 0) {
        throw (Get-AzurText 'Timed out waiting for the game process. Check the launcher for updates or login prompts.' 'ゲームの起動待機がタイムアウトしました。ランチャーの更新やログインをご確認ください。' '等待遊戲程序逾時，請確認啟動器是否正在更新或等待登入。')
    }
    Write-Host ((Get-AzurText '  Game process found: {0} (PID {1})' '  ゲームプロセス {0}（PID {1}）を検出しました。' '  已偵測到遊戲處理程序 {0}（PID {1}）。') -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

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
            Write-Warning (Get-AzurText 'The game window is not ready. The launcher will stay open.' 'ゲーム画面の準備ができていないため、ランチャーは起動したままにします。' '遊戲主視窗尚未就緒，會保留啟動器。')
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
                    Write-Host ((Get-AzurText '  Launcher closed: {0} (PID {1})' '  ランチャー {0}（PID {1}）を終了しました。' '  已關閉啟動器 {0}（PID {1}）。') -f $l.ProcessName, $l.Id) -ForegroundColor Green
                } else { Write-Warning ((Get-AzurText 'PID {0}: timeout' 'PID {0} の終了待ちがタイムアウトしました。') -f $l.Id) }
            } catch { Write-Warning $_.Exception.Message }
        }
        if ($launchers.Count -eq 0) { Write-Host (Get-AzurText '  No verified launcher process found. Check whether the launcher is still running.' '  対象のランチャーが見つかりません。起動状態をご確認ください。') -ForegroundColor DarkGray }
    }

    # High priority
    $pc = [System.Diagnostics.ProcessPriorityClass]::High
    try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
    foreach ($p in $game) {
        try { $p.PriorityClass = $pc; Write-Host ((Get-AzurText '  {0} (PID {1}) priority set to {2}' '  {0}（PID {1}）の優先度を {2} に設定しました。') -f $p.ProcessName, $p.Id, $Priority) -ForegroundColor Green } catch { Write-Warning ((Get-AzurText 'Failed to set process priority: {0}' 'プロセスの優先度を設定できませんでした。{0}') -f $_.Exception.Message) }
    }

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host (Get-AzurText ' Launch steps finished. In-game recommendations:' ' 起動処理が完了しました。ゲーム内設定のヒント：' ' 啟動流程結束。遊戲內設定建議：') -ForegroundColor Cyan
    Write-Host (Get-AzurText '   - Turn OFF DLSS (it causes frame drops in this game), use FSR or native+TAA' '   - DLSS で動作が重くなる場合は、FSR またはネイティブ解像度と TAA をお試しください。') -ForegroundColor Yellow
    Write-Host (Get-AzurText '   - Disable dynamic resolution; cap FPS to your refresh rate' '   - 動的解像度をオフにし、フレームレート上限をリフレッシュレートに合わせてください。') -ForegroundColor Yellow
    Write-Host (Get-AzurText '   - Getting worse over time = memory leak; fully restart the game' '   - 長時間のプレイで動作が重くなった場合は、ゲームを再起動してみてください。') -ForegroundColor Yellow
    Write-Host (Get-AzurText '   - Run .\Restore-Performance.ps1 when you finish playing' '   - プレイ後に元の設定に戻すには「設定の復元」を選んでください。') -ForegroundColor Yellow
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
    Write-Host (Get-AzurText '  [2] Clean + optimize + launch game (all-in-one, recommended)' '  [2] キャッシュを削除し、最適化してゲームを起動（おすすめ）' '  [2] 清理快取、最佳化並啟動遊戲')
    Write-Host (Get-AzurText '  [3] Optimize + launch game (no clean)' '  [3] キャッシュを削除せずに最適化してゲームを起動' '  [3] 最佳化並啟動遊戲')
    Write-Host (Get-AzurText '  [4] Optimize only (power plan, no launch)' '  [4] パフォーマンス設定のみ適用' '  [4] 僅套用效能設定')
    Write-Host (Get-AzurText '  [0] Exit' '  [0] ツール一覧に戻る' '  [0] 返回工具選單')
    $pick = Read-AzurMenuNumber $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "番号を入力してください" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "請輸入選項編號" } else { "Enter number" }) })
    if ($null -eq $pick) { return }
    $choice = 0
    if (-not [int]::TryParse([string]$pick, [ref]$choice)) { $choice = -1 }
    if ($choice -lt 0 -or $choice -gt 4) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "選択できる番号を入力してください。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "選項無效，請重新輸入。" } else { "Invalid choice. Please try again." }) }) -ForegroundColor Red; continue }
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
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCDPo7iimGtFJMec
# BSn6Xu65PbTk0hWHNjmq1+trgn6bJqCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDM/lCBSgMu25B4s1lS5yIC
# 0ZXLJGVaUwnjbbEfYDDipzANBgkqhkiG9w0BAQEFAASCAYAqR+gfVdJobakfuJ1o
# qF1VzYA+v/uqb12ZDqT+OaSIJuN2omHpxuNLbahs49ZzKq9DUgeiPMrdJ3J7fdFt
# f6pGzmmdw3oiG3pORUAWJwRXNWahMmHRi0wYrtOFpKz3CNCzwG4tsOfMgWbU/aYU
# /zMY64REtUKNt9J4uGLkm2wswvXbyGByA3rhS6VtGa22MYhksIcwVs0FJM2ZDPRK
# sQ5gB+RQ4tG/KJqJN+o0pAFFliBG4n+1OaynOdTh9+RfOjpQ1uX8MOXhidC581HB
# HIy28yjenXfEe83+G/5+8PcnlYzDdDaePJaZ3qgKJw1l9veMT+dDoHMsY7+nQB+T
# 1nl8YQ2Hwb3oP5QHkAsA7lx7wTP18rMUE017tq9s2BazZEffyNoJQkLNtAX27ob+
# nP53eXv3pjLCr6NstYudJzDko5ksPVJ8B9pIHqZFOew/en57D5ONIxDmcVDHro53
# bWnBYN+7RoFjcNZ48BGiGc47mTTGq8n50FANK+iwljTlTh4=
# SIG # End signature block
