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
  -KeepLauncher  do not close the launcher
  -Priority      game priority Normal/AboveNormal/High (default High)
  -ShutdownWsl   also shut down WSL2 (default off)
#>
[CmdletBinding()]
param(
    [int]$WaitSeconds = 180,
    [switch]$NoWait,
    [switch]$KeepLauncher,
    [ValidateSet('Normal', 'AboveNormal', 'High')]
    [string]$Priority = 'High',
    [switch]$ShutdownWsl,
    [ValidateSet('en','ja-JP','zh-TW')][string]$UiLanguage
)

. (Join-Path $PSScriptRoot 'lib\Azur-Language.ps1')

if ($UiLanguage) { $env:AZUR_OPTIMIZER_LANGUAGE = $UiLanguage }
$script:OptimizerEntryPath = $PSCommandPath
if (!$NoWait) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'パフォーマンスを最適化するには、ユーザー アカウント制御（UAC）の画面で「はい」を選択してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請在 Windows 使用者帳戶控制（UAC）視窗選擇「是」，以系統管理員身分執行。' } else { 'Confirm the Windows UAC prompt to run optimization as administrator.' }) }) -ForegroundColor Yellow
        $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $script:OptimizerEntryPath),
            '-WaitSeconds', $WaitSeconds, '-Priority', $Priority)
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
    Write-Host (Get-AzurText 'Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to ''Best performance'', or run this script once as admin (it will create the plan).' 'Windows 11 のモダン スタンバイ対応 PC では、電源プランが表示されない場合があります。「設定」で電源モードをご確認ください。') -ForegroundColor DarkYellow
}

# 2) Optional: shut down WSL2
if ($ShutdownWsl) {
    if (Get-Command wsl.exe -ErrorAction SilentlyContinue) { wsl --shutdown; Write-Host (Get-AzurText 'WSL2 shut down (vmmem memory freed).' 'WSL2 を終了しました。') -ForegroundColor Green }
    else { Write-Host (Get-AzurText 'WSL not found, skipped.' 'WSL が見つからないため、この手順をスキップしました。') -ForegroundColor DarkGray }
}

if ($NoWait) {
    Write-Host (Get-AzurText 'Power plan only - done. Run .\Restore-Performance.ps1 after gaming.' '電源プランを変更しました。元に戻すには「設定の復元」を選んでください。') -ForegroundColor Yellow
    return
}

# 3) Wait for the game process
Write-Host ((Get-AzurText 'Waiting for the game process (up to {0} s)...' 'ゲームプロセスの起動を待っています（最大 {0} 秒）。') -f $WaitSeconds) -ForegroundColor Yellow
$deadline = (Get-Date).AddSeconds($WaitSeconds)
$game = @()
while ((Get-Date) -lt $deadline) {
    $game = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^AzurPromilia(JP)?$' })
    if ($game.Count -gt 0) { break }
    Start-Sleep -Seconds 2
}

if ($game.Count -eq 0) {
    Write-Host (Get-AzurText 'Timed out - game process not found. Start the game first (or use -NoWait for power plan only).' '待機時間内にゲームを検出できませんでした。先にゲームを起動してください。電源プランだけを変更する場合は -NoWait を指定します。') -ForegroundColor Red
    return
}
Write-Host ((Get-AzurText 'Game process found: {0} (PID {1})' 'ゲームプロセス {0}（PID {1}）を検出しました。') -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

# 4) Close the launcher (auto-detected paths, nothing hardcoded)
if (-not $KeepLauncher) {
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

    $clients = @(Get-AzurClients | Where-Object {
        $client = $_
        if (!$client.ExePath -or !$client.LauncherPath) { return $false }
        $name = [IO.Path]::GetFileNameWithoutExtension($client.ExePath)
        @($game | Where-Object {
            $_.ProcessName -ieq $name -and (!$_.Path -or $_.Path -ieq $client.ExePath)
        }).Count -gt 0
    })
    if (@($clients | Where-Object Key -eq 'JP').Count) {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームも終了する場合があるため、日本版のランチャーは起動したままにします。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '關閉日服啟動器可能連同遊戲一起結束，因此會保留日服啟動器。' } else { 'The JP launcher will stay open because closing it can also exit the game.' }) }) -ForegroundColor DarkYellow
    }
    $launcherPaths = @($clients | Where-Object Key -ne 'JP' | ForEach-Object LauncherPath)
    $launchers = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
        ($_.Path -and $_.Path -in $launcherPaths)
    })
    foreach ($l in $launchers) {
        try {
            Stop-Process -InputObject $l -Force -ErrorAction Stop
            if ($l.WaitForExit(5000)) {
                Write-Host ((Get-AzurText 'Launcher closed: {0} (PID {1})' 'ランチャー {0}（PID {1}）を終了しました。') -f $l.ProcessName, $l.Id) -ForegroundColor Green
            } else { Write-Warning ((Get-AzurText 'PID {0}: timeout' 'PID {0} の終了待ちがタイムアウトしました。') -f $l.Id) }
        } catch { Write-Warning $_.Exception.Message }
    }
    if ($launcherPaths.Count -gt 0 -and $launchers.Count -eq 0) { Write-Host (Get-AzurText 'No verified launcher process found. Check whether the launcher is still running.' '対象のランチャーが見つかりません。起動状態をご確認ください。') -ForegroundColor DarkGray }
}

# 5) Game priority
$pc = [System.Diagnostics.ProcessPriorityClass]::High
try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
foreach ($p in $game) {
    try { $p.PriorityClass = $pc; Write-Host ((Get-AzurText '{0} priority set to {1}' '{0} の優先度を {1} に設定しました。') -f $p.ProcessName, $Priority) -ForegroundColor Green }
    catch { Write-Host ((Get-AzurText 'Failed to set priority ({0}): {1}' '{0} の優先度を設定できませんでした。{1}') -f $p.ProcessName, $_.Exception.Message) -ForegroundColor DarkYellow }
}

Write-Host ""
Write-Host (Get-AzurText 'Performance tweaks applied. Run .\Restore-Performance.ps1 after gaming.' 'パフォーマンス設定を適用しました。元に戻すには「設定の復元」を選んでください。') -ForegroundColor Cyan
Write-Host (Get-AzurText '(Getting worse over time is usually the game''s memory leak - fully restarting the game helps.)' '長時間のプレイで動作が重くなった場合は、ゲームを再起動してみてください。') -ForegroundColor DarkGray

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBwptzklAM53aPs
# zwYQRedtVvZ89EJnx3pg87N/yTjqyaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCBFbkXf04yoYerPIU022dat
# 3BUBpDRrwKU/wmCWD5J3KTANBgkqhkiG9w0BAQEFAASCAYCTW7Dv4NpnQuxnSkwP
# 9NsymbuVsfvEEuc5Fuu9n4t+Q3/B81+O9ufV61PeK+pDD8Vb35SZsTwWLsr0q2NV
# DvMaWovVJIyHUOBnDp/w/gLVftHdZjBuHSYemp7/ZzTwoWQUupq/PIJS448etJvc
# ilX9lhUgu+6GSn12GasYdssrcf5/tIM1rMaFQpV6KYZ9cf/r6ahC+LIHR9pkJKtQ
# YU3lqxgOpQyCVG8yvELC+rZplsguREA8PF5V0rqS5bTMweBag613bVsz2ANCCVV5
# iFUt3BD7znidyN+PF4Ds0CVgxH+lBg1OX/+pITZ+jb7fuAW1NX1Vegs9LmhZir38
# gHdyRubOPFAyR3m8Qvh8CBiaB5cBNVcCQ74KMjLAUrLm2asA+lt7Pyy4qoeGfi9D
# gb1fvoWGadxH7Czi7rG6eggoK05UsuYJWKQJv0GuDAwGcdX0VELxoUUEQHomCXZn
# 4YoWsWw4LUSIzP8Da7F6wGq0dRnqMak66wREanhO5kSNH7w=
# SIG # End signature block
