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
    [switch]$ShutdownWsl
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

function Write-Banner {
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host "  Azur Promilia (JP / KR / TW) - One-Click Optimizer" -ForegroundColor Cyan
    Write-Host "  Clean cache + Performance tweaks + Launch" -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan
}

# ---------- Detection ----------
$clients = @(Get-AzurClients)

if ($DetectOnly) {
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
function Invoke-SelectedMode {
    param([int]$Mode)

    # ---------- Mode 1: clean only ----------
    if ($Mode -eq 1) {
        Write-Host "`nMode 1: clean cache only" -ForegroundColor Yellow
        $rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$false)
        foreach ($r in $rows) {
            if ($r.Path -eq '(total)') { continue }
            $mb = [math]::Round($r.Bytes / 1MB, 1)
            if (-not $r.Exists) { Write-Host ("  [skip] {0} (missing)" -f $r.Path) -ForegroundColor DarkGray }
            else { Write-Host ("  [{0}] {1} -> {2} files / {3} MB" -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor Green }
        }
        $total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1
        Write-Host ("  Total: {0} files / {1:N1} MB{2}" -f $total.Files, ($total.Bytes / 1MB), $(if ($DryRun) { ' (preview, nothing deleted)' } else { '' })) -ForegroundColor Yellow
        Write-Host "`nTip: use mode 2 to clean + optimize + launch in one go." -ForegroundColor DarkGray
        return
    }

    # ---------- Modes 2/3/4 ----------
    $doClean  = ($Mode -eq 2)
    $doLaunch = ($Mode -eq 2 -or $Mode -eq 3)

    if ($doClean) {
        Write-Host "`n[1/3] Cleaning the repeatedly-written cache..." -ForegroundColor Yellow
        $rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$false)
        foreach ($r in $rows) {
            if ($r.Path -eq '(total)') { continue }
            $mb = [math]::Round($r.Bytes / 1MB, 1)
            if ($r.Exists) { Write-Host ("  [{0}] {1} -> {2} files / {3} MB" -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor Green }
        }
        $total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1
        Write-Host ("  Cleaned: {0} files / {1:N1} MB{2}" -f $total.Files, ($total.Bytes / 1MB), $(if ($DryRun) { ' (DryRun preview)' } else { '' })) -ForegroundColor Green
    }

    Write-Host "`n[2/3] Applying performance tweaks..." -ForegroundColor Yellow

    if (Set-AzurHighPerformancePowerPlan -StateFile $StateFile) {
        Write-Host "  Power plan switched to High performance." -ForegroundColor Green
    } else {
        Write-Host "  Power plan switch failed." -ForegroundColor DarkYellow
        Write-Host "  Windows 11 hint: on Modern Standby (S0) laptops the plan may be missing - set Settings > System > Power mode to 'Best performance', or run this script once as admin (it will create the plan)." -ForegroundColor DarkYellow
    }

    Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Name AppCaptureEnabled -Value 0 -ErrorAction SilentlyContinue
    Write-Host "  Game DVR background recording disabled (steadier frame times)." -ForegroundColor Green

    if ($ShutdownWsl) {
        if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
            wsl --shutdown
            Write-Host "  WSL2 shut down, vmmem memory freed." -ForegroundColor Green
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

    $client = $clients | Select-Object -First 1
    if (-not $client) {
        Write-Host "`n[3/3] International client not auto-detected." -ForegroundColor Red
        Write-Host "  Launch the game manually, then run .\Optimize-Performance.ps1 to finish the tweaks." -ForegroundColor Yellow
        Write-Host "  (Detection scans registry uninstall info and <drive>:\YostarGames folders.)" -ForegroundColor Yellow
        return
    }

    Write-Host ("`n[3/3] Launching: {0} ({1})" -f $client.Label, $client.InstallDir) -ForegroundColor Yellow

    $startPath = $client.LauncherPath
    if (-not $startPath) { $startPath = $client.ExePath }

    if (-not $startPath -or -not (Test-Path -LiteralPath $startPath)) {
        Write-Host "  Cannot find a startable program. Launch the game manually." -ForegroundColor Red
        return
    }
    $launch = @{ FilePath = $startPath; ErrorAction = 'Stop' }
    Start-Process @launch
    Write-Host ("  Started: {0}" -f $startPath) -ForegroundColor Green

    $procName = ''
    if ($client.ExePath) { $procName = [System.IO.Path]::GetFileNameWithoutExtension($client.ExePath) }
    if (-not $procName) { $procName = 'AzurPromiliaJP' }

    Write-Host ("  Waiting for game process {0} (up to {1} s)..." -f $procName, $WaitSeconds) -ForegroundColor DarkGray
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    $game = $null
    while ((Get-Date) -lt $deadline) {
        $game = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -ieq $procName })
        if ($game.Count -gt 0) { break }
        Start-Sleep -Seconds 2
    }

    if ($game.Count -eq 0) {
        Write-Host "  Timed out (the game may start slowly). Run .\Optimize-Performance.ps1 once it is up." -ForegroundColor DarkYellow
        return
    }
    Write-Host ("  Game process found: {0} (PID {1})" -f $game[0].ProcessName, $game[0].Id) -ForegroundColor Green

    # Close launcher (core tweak: the launcher steals CPU/RAM)
    if (-not $KeepLauncher -and $client.LauncherPath) {
        $launchers = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
            ($_.Path -and $_.Path -ieq $client.LauncherPath) -or
            $_.ProcessName -eq 'AZUPRO_JP_Gamelauncher' -or
            ($_.ProcessName -eq 'launcher' -and $_.Path -and $_.Path -match 'AzurPromilia')
        })
        foreach ($l in $launchers) {
            try {
                Stop-Process -InputObject $l -Force -ErrorAction Stop
                if ($l.WaitForExit(5000)) {
                    Write-Host ("  Launcher closed: {0} (PID {1})" -f $l.ProcessName, $l.Id) -ForegroundColor Green
                } else { Write-Warning ("PID {0}: timeout" -f $l.Id) }
            } catch { Write-Warning $_.Exception.Message }
        }
        if ($launchers.Count -eq 0) { Write-Host "  No running launcher found (it may have exited already)." -ForegroundColor DarkGray }
    }

    # High priority
    $pc = [System.Diagnostics.ProcessPriorityClass]::High
    try { $pc = [System.Diagnostics.ProcessPriorityClass]$Priority } catch {}
    foreach ($p in $game) {
        try { $p.PriorityClass = $pc; Write-Host ("  {0} (PID {1}) priority set to {2}" -f $p.ProcessName, $p.Id, $Priority) -ForegroundColor Green } catch {}
    }

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host " All done! In-game recommendations:" -ForegroundColor Cyan
    Write-Host "   - Turn OFF DLSS (it causes frame drops in this game), use FSR or native+TAA" -ForegroundColor Yellow
    Write-Host "   - Disable dynamic resolution; cap FPS to your refresh rate" -ForegroundColor Yellow
    Write-Host "   - Getting worse over time = memory leak; fully restart the game" -ForegroundColor Yellow
    Write-Host "   - Run .\Restore-Performance.ps1 when you finish playing" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Cyan
}

Write-Banner
if ($Mode -ne -1) {
    if ($Mode -eq 0) { Write-Host "Exited." -ForegroundColor DarkGray; return }
    Invoke-SelectedMode -Mode $Mode
    return
}

while ($true) {
    Write-Host "`nChoose a mode:" -ForegroundColor Yellow
    Write-Host "  [1] Clean cache only (no optimize, no launch)"
    Write-Host "  [2] Clean + optimize + launch game (all-in-one, recommended)"
    Write-Host "  [3] Optimize + launch game (no clean)"
    Write-Host "  [4] Optimize only (power plan, no launch)"
    Write-Host "  [0] Exit"
    $pick = Read-Host "Enter number"
    if ($null -eq $pick) { return }
    $choice = 0
    if (-not [int]::TryParse([string]$pick, [ref]$choice)) { $choice = -1 }
    if ($choice -lt 0 -or $choice -gt 4) { Write-Host "Invalid choice. Please try again." -ForegroundColor Red; continue }
    if ($choice -eq 0) { Write-Host "Exited." -ForegroundColor DarkGray; return }
    try {
        Invoke-SelectedMode -Mode $choice
    } catch {
        Write-Warning $_.Exception.Message
    }
}
