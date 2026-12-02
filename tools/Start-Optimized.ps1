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
    [0] Exit

  Non-interactive examples:
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 3
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -Mode 1 -DryRun
    powershell -ExecutionPolicy Bypass -File .\Start-Optimized.ps1 -DetectOnly

  -Mode        1/3/4/0; -1 shows the interactive menu (default)
  -DetectOnly  print detection results (client/cache/power) and exit
  -DryRun      cleaning in mode 1 is preview-only
  -WaitSeconds how long to wait for the game process (default 180)
  -Priority    game process priority Normal/AboveNormal/High (default High)
  -KeepLauncher  do not close the launcher after the game starts
  -ShutdownWsl   also shut down WSL2 to free memory (default off)
#>
[CmdletBinding()]
param(
    [ValidateSet(-1, 0, 1, 3, 4)]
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
    Write-Host (Get-AzurText '  Cache management and performance settings' '  キャッシュの削除・パフォーマンス設定・ゲームの起動' '  清理快取、效能最佳化及啟動遊戲') -ForegroundColor Cyan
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
        return
    }

    # ---------- Modes 3/4 ----------
    if ($Mode -eq 3) {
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

    $doLaunch = $Mode -eq 3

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
        Write-Host (Get-AzurText "`nInternational client not auto-detected." "`n海外版のクライアントが見つかりませんでした。") -ForegroundColor Red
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
    Write-Host (Get-AzurText '  [3] Optimize + launch game (no clean)' '  [3] キャッシュを削除せずに最適化してゲームを起動' '  [3] 最佳化並啟動遊戲')
    Write-Host (Get-AzurText '  [4] Optimize only (power plan, no launch)' '  [4] パフォーマンス設定のみ適用' '  [4] 僅套用效能設定')
    Write-Host (Get-AzurText '  [0] Exit' '  [0] ツール一覧に戻る' '  [0] 返回工具選單')
    $pick = Read-AzurMenuNumber $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "番号を入力してください" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "請輸入選項編號" } else { "Enter number" }) })
    if ($null -eq $pick) { return }
    $choice = 0
    if (-not [int]::TryParse([string]$pick, [ref]$choice)) { $choice = -1 }
    if ($choice -notin 0, 1, 3, 4) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "選択できる番号を入力してください。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "選項無效，請重新輸入。" } else { "Invalid choice. Please try again." }) }) -ForegroundColor Red; continue }
    if ($choice -eq 0) { Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "モード選択を終了しました。" } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "已離開模式選單。" } else { "Exited." }) }) -ForegroundColor DarkGray; return }
    try {
        Invoke-SelectedMode -Mode $choice
    } catch {
        Write-Warning $_.Exception.Message
    }
}

# SIG # Begin signature block
# MIId0wYJKoZIhvcNAQcCoIIdxDCCHcACAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAnPAK00dUUM8g7
# isVHZQup0hcJcXpI2p80ywu0Qaz9BaCCF4AwggRCMIICqqADAgECAhAkrpYa0MrH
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
# MwhWJMCeOup41EXo1TV7eDCCBY0wggR1oAMCAQICEA6bGI750C3n79tQ4ghAGFow
# DQYJKoZIhvcNAQEMBQAwZTELMAkGA1UEBhMCVVMxFTATBgNVBAoTDERpZ2lDZXJ0
# IEluYzEZMBcGA1UECxMQd3d3LmRpZ2ljZXJ0LmNvbTEkMCIGA1UEAxMbRGlnaUNl
# cnQgQXNzdXJlZCBJRCBSb290IENBMB4XDTIyMDgwMTAwMDAwMFoXDTMxMTEwOTIz
# NTk1OVowYjELMAkGA1UEBhMCVVMxFTATBgNVBAoTDERpZ2lDZXJ0IEluYzEZMBcG
# A1UECxMQd3d3LmRpZ2ljZXJ0LmNvbTEhMB8GA1UEAxMYRGlnaUNlcnQgVHJ1c3Rl
# ZCBSb290IEc0MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAv+aQc2je
# u+RdSjwwIjBpM+zCpyUuySE98orYWcLhKac9WKt2ms2uexuEDcQwH/MbpDgW61bG
# l20dq7J58soR0uRf1gU8Ug9SH8aeFaV+vp+pVxZZVXKvaJNwwrK6dZlqczKU0RBE
# EC7fgvMHhOZ0O21x4i0MG+4g1ckgHWMpLc7sXk7Ik/ghYZs06wXGXuxbGrzryc/N
# rDRAX7F6Zu53yEioZldXn1RYjgwrt0+nMNlW7sp7XeOtyU9e5TXnMcvak17cjo+A
# 2raRmECQecN4x7axxLVqGDgDEI3Y1DekLgV9iPWCPhCRcKtVgkEy19sEcypukQF8
# IUzUvK4bA3VdeGbZOjFEmjNAvwjXWkmkwuapoGfdpCe8oU85tRFYF/ckXEaPZPfB
# aYh2mHY9WV1CdoeJl2l6SPDgohIbZpp0yt5LHucOY67m1O+SkjqePdwA5EUlibaa
# RBkrfsCUtNJhbesz2cXfSwQAzH0clcOP9yGyshG3u3/y1YxwLEFgqrFjGESVGnZi
# fvaAsPvoZKYz0YkH4b235kOkGLimdwHhD5QMIR2yVCkliWzlDlJRR3S+Jqy2QXXe
# eqxfjT/JvNNBERJb5RBQ6zHFynIWIgnffEx1P2PsIV/EIFFrb7GrhotPwtZFX50g
# /KEexcCPorF+CiaZ9eRpL5gdLfXZqbId5RsCAwEAAaOCATowggE2MA8GA1UdEwEB
# /wQFMAMBAf8wHQYDVR0OBBYEFOzX44LScV1kTN8uZz/nupiuHA9PMB8GA1UdIwQY
# MBaAFEXroq/0ksuCMS1Ri6enIZ3zbcgPMA4GA1UdDwEB/wQEAwIBhjB5BggrBgEF
# BQcBAQRtMGswJAYIKwYBBQUHMAGGGGh0dHA6Ly9vY3NwLmRpZ2ljZXJ0LmNvbTBD
# BggrBgEFBQcwAoY3aHR0cDovL2NhY2VydHMuZGlnaWNlcnQuY29tL0RpZ2lDZXJ0
# QXNzdXJlZElEUm9vdENBLmNydDBFBgNVHR8EPjA8MDqgOKA2hjRodHRwOi8vY3Js
# My5kaWdpY2VydC5jb20vRGlnaUNlcnRBc3N1cmVkSURSb290Q0EuY3JsMBEGA1Ud
# IAQKMAgwBgYEVR0gADANBgkqhkiG9w0BAQwFAAOCAQEAcKC/Q1xV5zhfoKN0Gz22
# Ftf3v1cHvZqsoYcs7IVeqRq7IviHGmlUIu2kiHdtvRoU9BNKei8ttzjv9P+Aufih
# 9/Jy3iS8UgPITtAq3votVs/59PesMHqai7Je1M/RQ0SbQyHrlnKhSLSZy51PpwYD
# E3cnRNTnf+hZqPC/Lwum6fI0POz3A8eHqNJMQBk1RmppVLC4oVaO7KTVPeix3P0c
# 2PR3WlxUjG/voVA9/HYJaISfb8rbII01YBwCA8sgsKxYoA5AY8WYIsGyWfVVa88n
# q2x2zm8jLfR+cWojayL/ErhULSd+2DrZ8LaHlv1b0VysGMNNn3O3AamfV6peKOK5
# lDCCBrQwggScoAMCAQICEA3HrFcF/yGZLkBDIgw6SYYwDQYJKoZIhvcNAQELBQAw
# YjELMAkGA1UEBhMCVVMxFTATBgNVBAoTDERpZ2lDZXJ0IEluYzEZMBcGA1UECxMQ
# d3d3LmRpZ2ljZXJ0LmNvbTEhMB8GA1UEAxMYRGlnaUNlcnQgVHJ1c3RlZCBSb290
# IEc0MB4XDTI1MDUwNzAwMDAwMFoXDTM4MDExNDIzNTk1OVowaTELMAkGA1UEBhMC
# VVMxFzAVBgNVBAoTDkRpZ2lDZXJ0LCBJbmMuMUEwPwYDVQQDEzhEaWdpQ2VydCBU
# cnVzdGVkIEc0IFRpbWVTdGFtcGluZyBSU0E0MDk2IFNIQTI1NiAyMDI1IENBMTCC
# AiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoCggIBALR4MdMKmEFyvjxGwBysdduj
# Rmh0tFEXnU2tjQ2UtZmWgyxU7UNqEY81FzJsQqr5G7A6c+Gh/qm8Xi4aPCOo2N8S
# 9SLrC6Kbltqn7SWCWgzbNfiR+2fkHUiljNOqnIVD/gG3SYDEAd4dg2dDGpeZGKe+
# 42DFUF0mR/vtLa4+gKPsYfwEu7EEbkC9+0F2w4QJLVSTEG8yAR2CQWIM1iI5PHg6
# 2IVwxKSpO0XaF9DPfNBKS7Zazch8NF5vp7eaZ2CVNxpqumzTCNSOxm+SAWSuIr21
# Qomb+zzQWKhxKTVVgtmUPAW35xUUFREmDrMxSNlr/NsJyUXzdtFUUt4aS4CEeIY8
# y9IaaGBpPNXKFifinT7zL2gdFpBP9qh8SdLnEut/GcalNeJQ55IuwnKCgs+nrpuQ
# NfVmUB5KlCX3ZA4x5HHKS+rqBvKWxdCyQEEGcbLe1b8Aw4wJkhU1JrPsFfxW1gao
# u30yZ46t4Y9F20HHfIY4/6vHespYMQmUiote8ladjS/nJ0+k6MvqzfpzPDOy5y6g
# qztiT96Fv/9bH7mQyogxG9QEPHrPV6/7umw052AkyiLA6tQbZl1KhBtTasySkuJD
# psZGKdlsjg4u70EwgWbVRSX1Wd4+zoFpp4Ra+MlKM2baoD6x0VR4RjSpWM8o5a6D
# 8bpfm4CLKczsG7ZrIGNTAgMBAAGjggFdMIIBWTASBgNVHRMBAf8ECDAGAQH/AgEA
# MB0GA1UdDgQWBBTvb1NK6eQGfHrK4pBW9i/USezLTjAfBgNVHSMEGDAWgBTs1+OC
# 0nFdZEzfLmc/57qYrhwPTzAOBgNVHQ8BAf8EBAMCAYYwEwYDVR0lBAwwCgYIKwYB
# BQUHAwgwdwYIKwYBBQUHAQEEazBpMCQGCCsGAQUFBzABhhhodHRwOi8vb2NzcC5k
# aWdpY2VydC5jb20wQQYIKwYBBQUHMAKGNWh0dHA6Ly9jYWNlcnRzLmRpZ2ljZXJ0
# LmNvbS9EaWdpQ2VydFRydXN0ZWRSb290RzQuY3J0MEMGA1UdHwQ8MDowOKA2oDSG
# Mmh0dHA6Ly9jcmwzLmRpZ2ljZXJ0LmNvbS9EaWdpQ2VydFRydXN0ZWRSb290RzQu
# Y3JsMCAGA1UdIAQZMBcwCAYGZ4EMAQQCMAsGCWCGSAGG/WwHATANBgkqhkiG9w0B
# AQsFAAOCAgEAF877FoAc/gc9EXZxML2+C8i1NKZ/zdCHxYgaMH9Pw5tcBnPw6O6F
# TGNpoV2V4wzSUGvI9NAzaoQk97frPBtIj+ZLzdp+yXdhOP4hCFATuNT+ReOPK0mC
# efSG+tXqGpYZ3essBS3q8nL2UwM+NMvEuBd/2vmdYxDCvwzJv2sRUoKEfJ+nN57m
# QfQXwcAEGCvRR2qKtntujB71WPYAgwPyWLKu6RnaID/B0ba2H3LUiwDRAXx1Neq9
# ydOal95CHfmTnM4I+ZI2rVQfjXQA1WSjjf4J2a7jLzWGNqNX+DF0SQzHU0pTi4dB
# wp9nEC8EAqoxW6q17r0z0noDjs6+BFo+z7bKSBwZXTRNivYuve3L2oiKNqetRHdq
# fMTCW/NmKLJ9M+MtucVGyOxiDf06VXxyKkOirv6o02OoXN4bFzK0vlNMsvhlqgF2
# puE6FndlENSmE+9JGYxOGLS/D284NHNboDGcmWXfwXRy4kbu4QFhOm0xJuF2EZAO
# k5eCkhSxZON3rGlHqhpB/8MluDezooIs8CVnrpHMiD2wL40mm53+/j7tFaxYKIqL
# 0Q4ssd8xHZnIn/7GELH3IdvG2XlM9q7WP/UwgOkw/HQtyRN62JK4S1C8uw3PdBun
# vAZapsiI5YKdvlarEvf8EA+8hcpSM9LHJmyrxaFtoza2zNaQ9k+5t1wwggbtMIIE
# 1aADAgECAhAIT9wzT35FTtvDD4/5khg1MA0GCSqGSIb3DQEBCwUAMGkxCzAJBgNV
# BAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwgSW5jLjFBMD8GA1UEAxM4RGlnaUNl
# cnQgVHJ1c3RlZCBHNCBUaW1lU3RhbXBpbmcgUlNBNDA5NiBTSEEyNTYgMjAyNSBD
# QTEwHhcNMjYwODA1MDAwMDAwWhcNMzcxMTA0MjM1OTU5WjBjMQswCQYDVQQGEwJV
# UzEXMBUGA1UEChMORGlnaUNlcnQsIEluYy4xOzA5BgNVBAMTMkRpZ2lDZXJ0IFNI
# QTI1NiBSU0E0MDk2IFRpbWVzdGFtcCBSZXNwb25kZXIgMjAyNiAxMIICIjANBgkq
# hkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAtnum8sn+zUr41JtMZbP9OMYw+HwJDpG5
# xkIu/lqcfNYmMX81YmsUiHLbh9ykpeWBGKTLhYBrAN9Tdg/QEzG32XcObmgIblnr
# 0CoQ3WSAeDZ6nH6X6VkFyYkJw3QBJREwvm4UhLzSxmwPA7cFKRTEOMsmEEj6qJk/
# dqLEAL+oQYuOwE2UuiX1Vnul8YReIyWd4kgLn9gq6LNXM0UplkR6jL/QHxmb6fMo
# GBJYbnaUI7XD6cKDpekK2SVMld4iDbzeHDtOaaxldH5IxuNusQ69nd8/ZXEiB5Hb
# xj3RlK13cX1W4DlFXKdv/CEhM8Cj1vvlmvhNroyPdRGbbpBlgyf8Wdu5N6ByhFwU
# Rn0U6ozlPoxN22v+fviUhP+6DR547OZnpBMWDfei1f5sVGwiiW/KQTWOK97g+4RJ
# pPzPNV4VYMAwO2jM2Aty2QYPVmOQTJm0msuXnJrSbl2gf9JylpkJlWXqk1Q4LJsx
# z+TELoQCZIljbgvTJgoPU2R12ydv8i1UqL/adelA0y7U9Pmmtbze9Xx3rtajC5Sz
# Qd1jgfwAwsa90v9YcSPdmeoyoBBA/27cCL237l5DTYYPDLQ4ON3OLTGWnvRb6jDr
# f/T75gMRfUzSLCBQfBusm9+mSWRlC/Df6S/e9Q8i13CuhzOT2Jx+V/nlbXM4QoBw
# lUAhelwwJT0CAwEAAaOCAZUwggGRMAwGA1UdEwEB/wQCMAAwHQYDVR0OBBYEFBTJ
# Y4owLtRK+26U8+bjQH717M3iMB8GA1UdIwQYMBaAFO9vU0rp5AZ8esrikFb2L9RJ
# 7MtOMA4GA1UdDwEB/wQEAwIHgDAWBgNVHSUBAf8EDDAKBggrBgEFBQcDCDCBlQYI
# KwYBBQUHAQEEgYgwgYUwJAYIKwYBBQUHMAGGGGh0dHA6Ly9vY3NwLmRpZ2ljZXJ0
# LmNvbTBdBggrBgEFBQcwAoZRaHR0cDovL2NhY2VydHMuZGlnaWNlcnQuY29tL0Rp
# Z2lDZXJ0VHJ1c3RlZEc0VGltZVN0YW1waW5nUlNBNDA5NlNIQTI1NjIwMjVDQTEu
# Y3J0MF8GA1UdHwRYMFYwVKBSoFCGTmh0dHA6Ly9jcmwzLmRpZ2ljZXJ0LmNvbS9E
# aWdpQ2VydFRydXN0ZWRHNFRpbWVTdGFtcGluZ1JTQTQwOTZTSEEyNTYyMDI1Q0Ex
# LmNybDAgBgNVHSAEGTAXMAgGBmeBDAEEAjALBglghkgBhv1sBwEwDQYJKoZIhvcN
# AQELBQADggIBAI3FOmEenVIK35msCYB+fShAsWvSYvLBItoNdAgQ2jIqrGsVsluX
# MJU/+mRebBc52s6lbKAvOVPXaizmKkMLLflEEKDZQx4CkS2t8aHPjkXha3hYZ010
# htFa3dhNgmalH5vuWvh3tTCf4frTS7gPtGc4Z/xaPhQ2AB1mR8eEe/WbH0RWHvVI
# l6VwQ3+g5FKNfN2N/DWJkf13w2H+2GfqEfbd35Ww8CvoYBjLNIDTadcPWdgsjsiO
# aK/7EsKJgLjUNIVgvcaFOLLQ/GlrA+0ZHJoFUbOr5SJN8zykPspXIXlpDJY/gqFU
# ZRROeab9GVgmhbdOJcD/63RhxPahFUGbckRONqMe6DYAv6/mOG0pWd3cPStsdcS7
# buj5DyniwRY8yooMH6ptx5vpP/pZzBPBeZD2U4IsthyxB5Jaa8qrOkB5z160TXiM
# 5ADMspZ0TfD9MJoq0tFpFPssKRFhWeEDYPvcUuN7U7lvcdHl4ezQ3NT/7Ffs1sR1
# yh/LRbdZ3B3Vc6q2WmD8mDC0p9kzl2o73iVtS946IkEj7FkRsZGww1teYxERROC7
# 45xrtjvcw9ZyyUjHZWGRIpJeMNsPquCDf0fkyHtB+J4AiNZqCQk23rxh+KbpyMTN
# VKItJ5l92Svl20U9NbqMBOVYl1h54NEYLJq1/xHWFKPNK903zJZA9P2DMYIFqTCC
# BaUCAQEwTTA5MTcwNQYDVQQDDC5FeHBHaWZ0aWEgQXp1ciBQcm9taWxpYSBPcHRp
# bWl6ZXIgQ29kZSBTaWduaW5nAhAkrpYa0MrHuEf6P6t3S1+IMA0GCWCGSAFlAwQC
# AQUAoIGEMBgGCisGAQQBgjcCAQwxCjAIoAKAAKECgAAwGQYJKoZIhvcNAQkDMQwG
# CisGAQQBgjcCAQQwHAYKKwYBBAGCNwIBCzEOMAwGCisGAQQBgjcCARUwLwYJKoZI
# hvcNAQkEMSIEID0r26U+1BWs4VieLJ+FtweLmXT3HBgnrA2Q+G2aIHCDMA0GCSqG
# SIb3DQEBAQUABIIBgAOn69XnoXXK5tRLx1vm5WQWaCLj39KVx15KLfDrhx43Z/Ub
# yajwmhRpjn2xBpX1fwU1p4Hly1hGBCqR+DDManMoaBsuYogxmCjk6m5lunfH67KG
# sz29tj6V83dPfKpBiUwSw6cRPblYYRbMzDHpO9i/GVvWzUvDbwxWu8eoUNt5MH9J
# GpQjyGLF5df1u9jEvcjbhVPRqnJQVQjNC1ZfMc/N3ljPSreRbQCsPkNzM/7qqwir
# lXrUsLGaUOikdrUJ6m/8UTrEbnJmYM4YU0kG5sTUlo3btldKprckoN+z1UzC/VsT
# vZs9JPfU92I19jimpoOVn0OkMUKhpvvzeTPMXbXzoaHhBt0+YeONzr3pruwYODQQ
# 1jYtW6cheSt/RhcFFNoMIWL7pOCSY9eNBG2A+f+2LG4FEd6bmXtUA2N+0AyPfegh
# IR5qzhZFo5V+YPRluBhtcKT1JLbBxXCBHBhwOznoHy9unG0UFrTUPHGlv1690srk
# RJimHRZKVW7XOBng06GCAyYwggMiBgkqhkiG9w0BCQYxggMTMIIDDwIBATB9MGkx
# CzAJBgNVBAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwgSW5jLjFBMD8GA1UEAxM4
# RGlnaUNlcnQgVHJ1c3RlZCBHNCBUaW1lU3RhbXBpbmcgUlNBNDA5NiBTSEEyNTYg
# MjAyNSBDQTECEAhP3DNPfkVO28MPj/mSGDUwDQYJYIZIAWUDBAIBBQCgaTAYBgkq
# hkiG9w0BCQMxCwYJKoZIhvcNAQcBMBwGCSqGSIb3DQEJBTEPFw0yNjEyMDIwNzI2
# NDJaMC8GCSqGSIb3DQEJBDEiBCB66lqd/8iTylzlyX8YZoZRQ2m3hWwRZLNBC6YT
# EVxmyDANBgkqhkiG9w0BAQEFAASCAgBk7pHgXppR0xfBCwbqV4ve4ot0P2h4V9y7
# Z53MFmHn0X7G0EXTOa6P8NaxgSSaYHqEShjLW5uXvs6UkmHXg14v4R9t3hbsDJc6
# hQ1Hcqipw0WqQjtZUcfbFi0qsbob2XWKLaupfYEdT37+7E+OzVlNUTORZ+n78so+
# nxR6BDDAnmHFIy0VKx+iJUjS9mJ74A29a6DYuKwv/G4EBK8pVPCut3ViKCWYKDVp
# c5unAofQTSoXzsL2jDRBDcgZaeYvqeurxhXU6W0HmZDSw0/Q4+TwhhxgMqj/7/8b
# qiA81blH8e320nDEpoVa9V2vVHsMtRcwD8BE/iMCdXfjLsx7WNhu99HWWtC9+qEP
# habzoodUvxj7vLFvTro0IBaLP+I/GLC6igWt0jf1OHa0/odkxVwqi0BKvgzElHwP
# ZxfElp7T/k2lPQsryLIJI/9AhS6GMJKcSt0PCMyhiMlI8QraWYmqKxZLN8rPyR1T
# aKk5bZ+ngwScbBzGWYnv8ciFyhuEqN8qo06UQoVnniMP3wq2O6EHFcJKHAcbCZ/T
# 03BNbSiZi+mvOM/XlwdrjyTXCjz4FR+BOKVoLqn1w7YN3H5JE0+SpF8HQa8eqAmL
# C17A0v+rP7CErj+xLZnTFSd3ENuGHq6Ps+Dt4VtmSYkIxXMOwSwXO7iKt8lZ5mXp
# EW3f1JV3Jw==
# SIG # End signature block
