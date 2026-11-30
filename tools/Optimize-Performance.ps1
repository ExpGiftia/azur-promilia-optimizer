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
    [switch]$ShutdownWsl
)

$script:OptimizerEntryPath = $PSCommandPath
if (!$NoWait) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'パフォーマンスを最適化するには、ユーザー アカウント制御（UAC）の画面で「はい」を選択してください。' } else { 'Confirm the Windows UAC prompt to run optimization as administrator.' }) -ForegroundColor Yellow
        $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $script:OptimizerEntryPath),
            '-WaitSeconds', $WaitSeconds, '-Priority', $Priority)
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
            $message = if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '管理者権限での実行に失敗したか、操作が取り消されました。' } else { 'Elevated optimization failed or was cancelled.' }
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
    Write-Host "Power plan switched to High performance." -ForegroundColor Green
} else {
    Write-Host "Power plan switch failed." -ForegroundColor DarkYellow
    Write-Host "Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to 'Best performance', or run this script once as admin (it will create the plan)." -ForegroundColor DarkYellow
}

# 2) Optional: shut down WSL2
if ($ShutdownWsl) {
    if (Get-Command wsl.exe -ErrorAction SilentlyContinue) { wsl --shutdown; Write-Host "WSL2 shut down (vmmem memory freed)." -ForegroundColor Green }
    else { Write-Host "WSL not found, skipped." -ForegroundColor DarkGray }
}

if ($NoWait) {
    Write-Host "Power plan only - done. Run .\Restore-Performance.ps1 after gaming." -ForegroundColor Yellow
    return
}

# 3) Wait for the game process
Write-Host ("Waiting for the game process (up to {0} s)..." -f $WaitSeconds) -ForegroundColor Yellow
$deadline = (Get-Date).AddSeconds($WaitSeconds)
$game = @()
while ((Get-Date) -lt $deadline) {
    $game = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^AzurPromilia(JP)?$' })
    if ($game.Count -gt 0) { break }
    Start-Sleep -Seconds 2
}

if ($game.Count -eq 0) {
    Write-Host "Timed out - game process not found. Start the game first (or use -NoWait for power plan only)." -ForegroundColor Red
    return
}
Write-Host ("Game process found: {0} (PID {1})" -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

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
        Write-Warning 'The game window is not ready. The launcher will stay open.'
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
        Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームも終了する場合があるため、日本版のランチャーは起動したままにします。' } else { 'The JP launcher will stay open because closing it can also exit the game.' }) -ForegroundColor DarkYellow
    }
    $launcherPaths = @($clients | Where-Object Key -ne 'JP' | ForEach-Object LauncherPath)
    $launchers = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
        ($_.Path -and $_.Path -in $launcherPaths)
    })
    foreach ($l in $launchers) {
        try {
            Stop-Process -InputObject $l -Force -ErrorAction Stop
            if ($l.WaitForExit(5000)) {
                Write-Host ("Launcher closed: {0} (PID {1})" -f $l.ProcessName, $l.Id) -ForegroundColor Green
            } else { Write-Warning ("PID {0}: timeout" -f $l.Id) }
        } catch { Write-Warning $_.Exception.Message }
    }
    if ($launcherPaths.Count -gt 0 -and $launchers.Count -eq 0) { Write-Host "No verified launcher process found. Check whether the launcher is still running." -ForegroundColor DarkGray }
}

# 5) Game priority
$pc = [System.Diagnostics.ProcessPriorityClass]::High
try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
foreach ($p in $game) {
    try { $p.PriorityClass = $pc; Write-Host ("{0} priority set to {1}" -f $p.ProcessName, $Priority) -ForegroundColor Green }
    catch { Write-Host ("Failed to set priority ({0}): {1}" -f $p.ProcessName, $_.Exception.Message) -ForegroundColor DarkYellow }
}

Write-Host ""
Write-Host "Performance tweaks applied. Run .\Restore-Performance.ps1 after gaming." -ForegroundColor Cyan
Write-Host "(Getting worse over time is usually the game's memory leak - fully restarting the game helps.)" -ForegroundColor DarkGray
