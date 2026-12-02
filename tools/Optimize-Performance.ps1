<#
.SYNOPSIS
  Pre-game performance optimizer for Azur Promilia (International / JP client).
  Safe, system-level and reversible. Based on Bilibili videos BV1xv1Nz9Ewf and BV1js11zXEBd.

.DESCRIPTION
  Only does anti-cheat-safe (ACE) system-level operations - no injection, no game file/memory edits:
    1) Switches the power plan to High performance (less CPU downclocking frame jitter);
    2) After the game process appears, closes the launcher (it steals CPU/RAM);
    3) Sets the game process priority to High (optional);
    4) Optional: shuts down WSL2 to free vmmem memory.

  Usage (recommended: start the game first, then run this script):
    powershell -ExecutionPolicy Bypass -File .\Optimize-Performance.ps1
    powershell -ExecutionPolicy Bypass -File .\Optimize-Performance.ps1 -NoWait      # power plan only
    powershell -ExecutionPolicy Bypass -File .\Restore-Performance.ps1               # restore after gaming

  -WaitSeconds   how long to wait for the game process (default 180)
  -NoWait        only switch the power plan
  -CompatibilityMode  use the official launcher for this run
  -KeepLauncher  do not close the launcher
  -Priority      game priority Normal/AboveNormal/High (default High)
  -ShutdownWsl   also shut down WSL2 (default off)
#>
[CmdletBinding()]
param(
    [int]$WaitSeconds = 180,
    [switch]$NoWait,
    [switch]$ElevatedWorker,
    [switch]$CompatibilityMode,
    [switch]$KeepLauncher,
    [ValidateSet('Normal', 'AboveNormal', 'High')]
    [string]$Priority = 'High',
    [switch]$ShutdownWsl,
    [ValidateSet('en','ja-JP','zh-TW')][string]$UiLanguage
)

. (Join-Path $PSScriptRoot 'lib\Azur-Language.ps1')

if ($UiLanguage) { $env:AZUR_OPTIMIZER_LANGUAGE = $UiLanguage }
. (Join-Path $PSScriptRoot 'lib\Azur-Launch.ps1')
if (!$ElevatedWorker -and !$PSBoundParameters.ContainsKey('CompatibilityMode')) {
    $CompatibilityMode = Get-AzurLauncherCompatibility
}
$script:OptimizerEntryPath = $PSCommandPath
if (!$NoWait) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        if ($ElevatedWorker) { throw (Get-AzurText 'Administrator privileges were not granted.' '管理者権限を取得できませんでした。' '未取得系統管理員權限。') }
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'パフォーマンスを最適化するには、ユーザー アカウント制御（UAC）の画面で「はい」を選択してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請在 Windows 使用者帳戶控制（UAC）視窗選擇「是」，以系統管理員身分執行。' } else { 'Confirm the Windows UAC prompt to run optimization as administrator.' }) }) -ForegroundColor Yellow
        $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $script:OptimizerEntryPath),
            '-WaitSeconds', $WaitSeconds, '-Priority', $Priority)
        if ($env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') { $arguments += @('-UiLanguage', $env:AZUR_OPTIMIZER_LANGUAGE) }
        $arguments += '-ElevatedWorker'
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
            $message = if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '管理者権限での実行に失敗したか、操作が取り消されました。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '提升權限失敗或操作已取消。' } else { 'Elevated optimization failed or was cancelled.' }) }
            throw ('{0} {1}' -f $message, $_.Exception.Message)
        }
        return
    }
}

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

# 1) Power plan
if (Set-AzurHighPerformancePowerPlan -StateFile $StateFile) {
    Write-Host (Get-AzurText 'Power plan switched to High performance.' '高パフォーマンスの電源プランに切り替えました。' '電源計畫已切換為「高效能」。') -ForegroundColor Green
} else {
    Write-Host (Get-AzurText 'Power plan switch failed.' '電源プランを切り替えられませんでした。' '無法切換電源計畫。') -ForegroundColor DarkYellow
    Write-Host (Get-AzurText 'Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to ''Best performance'', or run this script once as admin (it will create the plan).' 'Windows 11 のモダン スタンバイ対応 PC では、電源プランが表示されない場合があります。「設定」で電源モードをご確認ください。' '支援新式待命（S0）的 Windows 11 筆電可能沒有此電源計畫。可在「設定」的「系統」中將電源模式設為「最佳效能」，或以系統管理員身分執行一次此指令碼來建立計畫。') -ForegroundColor DarkYellow
}

# 2) Optional: shut down WSL2
if ($ShutdownWsl) {
    if (Get-Command wsl.exe -ErrorAction SilentlyContinue) { wsl --shutdown; Write-Host (Get-AzurText 'WSL2 shut down (vmmem memory freed).' 'WSL2 を終了しました。' '已關閉 WSL2，並釋放 vmmem 使用的記憶體。') -ForegroundColor Green }
    else { Write-Host (Get-AzurText 'WSL not found, skipped.' 'WSL が見つからないため、この手順をスキップしました。' '找不到 WSL，已略過。') -ForegroundColor DarkGray }
}

if ($NoWait) {
    Write-Host (Get-AzurText 'Power plan only - done. Run .\Restore-Performance.ps1 after gaming.' '電源プランを変更しました。元に戻すには「設定の復元」を選んでください。' '已套用電源計畫。遊戲結束後可執行 .\Restore-Performance.ps1 還原。') -ForegroundColor Yellow
    return
}

# 3) Wait for the game process
Write-Host ((Get-AzurText 'Waiting for the game process (up to {0} s)...' 'ゲームプロセスの起動を待っています（最大 {0} 秒）。' '正在等待遊戲處理程序啟動（最多 {0} 秒）……') -f $WaitSeconds) -ForegroundColor Yellow
$clients = @(Get-AzurClients)
$deadline = (Get-Date).AddSeconds($WaitSeconds)
$game = @()
while ((Get-Date) -lt $deadline) {
    $game = @(Get-AzurProcessAtPath -Path $clients.ExePath)
    if ($game.Count -gt 0) { break }
    Start-Sleep -Seconds 2
}

if ($game.Count -eq 0) {
    Write-Host (Get-AzurText 'Timed out - game process not found. Start the game first (or use -NoWait for power plan only).' '待機時間内にゲームを検出できませんでした。先にゲームを起動してください。電源プランだけを変更する場合は -NoWait を指定します。' '等候逾時，找不到遊戲處理程序。請先啟動遊戲；若只要變更電源計畫，可使用 -NoWait。') -ForegroundColor Red
    return
}
Write-Host ((Get-AzurText 'Game process found: {0} (PID {1})' 'ゲームプロセス {0}（PID {1}）を検出しました。' '已偵測到遊戲處理程序 {0}（PID {1}）。') -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

# 4) Close the launcher (auto-detected paths, nothing hardcoded)
if ($CompatibilityMode -and -not $KeepLauncher) {
    $ready = @(Wait-AzurGameWindow -Processes $game -Deadline $deadline)
    if (!$ready.Count) {
        Write-Warning (Get-AzurText 'The game window is not ready. The launcher will stay open.' 'ゲーム画面の準備ができていないため、ランチャーは起動したままにします。' '遊戲主視窗尚未就緒，會保留啟動器。')
        return
    }

    $clients = @($clients | Where-Object { $_.LauncherPath -and $_.ExePath -in $ready.Path })
    if (@($clients | Where-Object Key -eq 'JP').Count) {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームも終了する場合があるため、日本版のランチャーは起動したままにします。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '關閉日服啟動器可能連同遊戲一起結束，因此會保留日服啟動器。' } else { 'The JP launcher will stay open because closing it can also exit the game.' }) }) -ForegroundColor DarkYellow
    }
    $launcherPaths = @($clients | Where-Object Key -ne 'JP' | ForEach-Object LauncherPath)
    $launchers = @(Get-AzurProcessAtPath -Path $launcherPaths)
    foreach ($l in $launchers) {
        try {
            Stop-Process -InputObject $l -Force -ErrorAction Stop
            if ($l.WaitForExit(5000)) {
                Write-Host ((Get-AzurText 'Launcher closed: {0} (PID {1})' 'ランチャー {0}（PID {1}）を終了しました。' '已關閉啟動器 {0}（PID {1}）。') -f $l.ProcessName, $l.Id) -ForegroundColor Green
            } else { Write-Warning ((Get-AzurText 'PID {0}: timeout' 'PID {0} の終了待ちがタイムアウトしました。' '等候 PID {0} 結束時逾時。') -f $l.Id) }
        } catch { Write-Warning $_.Exception.Message }
    }
    if ($launcherPaths.Count -gt 0 -and $launchers.Count -eq 0) { Write-Host (Get-AzurText 'No verified launcher process found. Check whether the launcher is still running.' '対象のランチャーが見つかりません。起動状態をご確認ください。' '找不到可確認身分的啟動器處理程序，請查看啟動器是否仍在執行。') -ForegroundColor DarkGray }
}

# 5) Game priority
$pc = [System.Diagnostics.ProcessPriorityClass]::High
try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
foreach ($p in $game) {
    try { $p.PriorityClass = $pc; Write-Host ((Get-AzurText '{0} priority set to {1}' '{0} の優先度を {1} に設定しました。' '已將 {0} 的優先順序設為 {1}。') -f $p.ProcessName, $Priority) -ForegroundColor Green }
    catch { Write-Host ((Get-AzurText 'Failed to set priority ({0}): {1}' '{0} の優先度を設定できませんでした。{1}' '無法設定 {0} 的優先順序：{1}') -f $p.ProcessName, $_.Exception.Message) -ForegroundColor DarkYellow }
}

Write-Host ""
Write-Host (Get-AzurText 'Performance tweaks applied. Run .\Restore-Performance.ps1 after gaming.' 'パフォーマンス設定を適用しました。元に戻すには「設定の復元」を選んでください。' '已套用效能設定。遊戲結束後可執行 .\Restore-Performance.ps1 還原。') -ForegroundColor Cyan
Write-Host (Get-AzurText '(Getting worse over time is usually the game''s memory leak - fully restarting the game helps.)' '長時間のプレイで動作が重くなった場合は、ゲームを再起動してみてください。' '若遊玩時間越長越卡頓，可能與遊戲的記憶體流失有關，可嘗試完全關閉遊戲後再啟動。') -ForegroundColor DarkGray

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCDXYtALMvPG4Tfd
# /rEfWTMfbbl6H12SiALmatyK2bXqnKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDRBMO3KNKrw2jUFcsnLXRk
# C4nOJ12d5vJPhFsP3geoBDANBgkqhkiG9w0BAQEFAASCAYAIzzW2hn0tDrRFqhyu
# JaeMdx/wZ9yz9JMbrfdFUaq2ttv2eedgnHUkkkBpEvZCfMFIHXDJAnxacb4Enitm
# CUEnEH8Gc9wA0GMKFysvmkm7HBaUq925M+w3Eh1C6yzMnx9Sr3ikZTiGrSM6nGdu
# KZGzcFZ1wO8zj3SpFBvFC+0d6+NvLDuLuZB6pSpCZIYK3HpMzES6syUqGIgPDpdp
# HYBtvk+tWOu/sS7TGD+x5KUeuM1n87bcgg/h7+bW9MLraA/jKot2xdQ+TU57xWhL
# xv2NExltavKuWX+G5UV1tKMiVnR4AdyCno20H3ydoWORz1q+H1Qx9t/XWiZ+JYVk
# tJdEaRh2D7bMQDP3A3uaiVYmO4ybXQdFtgTzzwAg6uTDCHeVvKD6bVpU+nYvi7Um
# jiKq1uIJuUJMzU27wmj8y/3uxfhtldwsIW3X9QZcrmw/eSzlt0I7OuE5RIi2/msF
# 4rFuUVGWaMHHuJ+NEaKzAAMbQ46fxkU5E/UQkfIDEsxtZDY=
# SIG # End signature block
