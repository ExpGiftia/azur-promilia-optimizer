<#
.SYNOPSIS
  Standalone shader-cache cleaner for Azur Promilia (international servers: JP / KR / TW).
  Auto-detects everything - no hardcoded paths.

.DESCRIPTION
  The game re-writes ~450 MB of shader cache (ShaderProgramCodeCache) to %TEMP% on
  every launch and never cleans the old files:
    JP: %TEMP%\YostarJP
    TW: %TEMP%\manju  or  %TEMP%\manjuu
    KR: %TEMP%\nexon\AzurPromilia*  (auto-discovered)

  This script:
    - auto-detects the cache directory and the installed client (for display only);
    - detects whether the game/launcher is running (process name + path patterns);
    - if the cache dir is a directory junction (moved to another drive), only its
      contents are cleared and the junction is kept;
    - prints free space of the system drive and the drive that actually holds the cache.

  Usage:
    powershell -ExecutionPolicy Bypass -File .\Clean-Cache.ps1           # clean now
    powershell -ExecutionPolicy Bypass -File .\Clean-Cache.ps1 -DryRun   # preview only
    powershell -ExecutionPolicy Bypass -File .\Clean-Cache.ps1 -Force    # clean even while the game runs (not recommended)

  Deleting the cache is safe: the game regenerates it; account/saves are unaffected.
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Force
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force

Write-Host "===== Azur Promilia (JP / KR / TW) - Cache Cleaner =====" -ForegroundColor Cyan

# ---------- Detect client (display only) ----------
$clients = @(Get-AzurClients)
if ($clients.Count -gt 0) {
    Write-Host "`nDetected game client:" -ForegroundColor Cyan
    foreach ($c in $clients) {
        Write-Host ("  [{0}] {1}" -f $c.Label, $c.InstallDir)
        if ($c.ExePath)      { Write-Host ("       game:    {0}" -f $c.ExePath) }
        if ($c.LauncherPath) { Write-Host ("       launcher:{0}" -f $c.LauncherPath) }
    }
} else {
    Write-Host "`nClient not detected in registry/common locations (cleaning is unaffected - it only targets the %TEMP% cache dir)." -ForegroundColor DarkYellow
}

# ---------- Running check ----------
$running = @(Get-RunningGameProcesses)
if ($running.Count -gt 0) {
    $running | Select-Object -First 3 Id, ProcessName, Path | Format-Table -AutoSize | Out-Host
    if (-not $Force -and -not $DryRun) {
        Write-Host "Game/launcher is still running. Exit the game first (or use -Force)." -ForegroundColor Red
        exit 1
    }
    if (-not $Force) {
        Write-Host "Game is running - preview only, nothing will be deleted." -ForegroundColor Yellow
    } else {
        Write-Host "Game is running and -Force was given, attempting cleanup anyway..." -ForegroundColor Yellow
    }
}

# ---------- Clean ----------
Write-Host "`nCache directory (auto-detected):" -ForegroundColor Cyan
$rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$Force)
$total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1

foreach ($r in $rows) {
    if ($r.Path -eq '(total)') { continue }
    $mb = [math]::Round($r.Bytes / 1MB, 1)
    if (-not $r.Exists) {
        Write-Host ("  [skip] {0} (does not exist)" -f $r.Path) -ForegroundColor DarkGray
    } else {
        $color = if ($r.Action -like '*junction kept*') { 'Green' } else { 'Yellow' }
        Write-Host ("  [{0}] {1} -> {2} files / {3} MB" -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor $color
    }
}

Write-Host ""
if ($DryRun) {
    Write-Host ("Preview total: {0} files / {1:N1} MB (nothing deleted)" -f $total.Files, ($total.Bytes / 1MB)) -ForegroundColor Yellow
} else {
    Write-Host ("Cleanup finished: {0} files / {1:N1} MB processed." -f $total.Files, ($total.Bytes / 1MB)) -ForegroundColor Green
}

# ---------- Free space of relevant drives ----------
$drives = New-Object System.Collections.Generic.List[string]
$sysDrive = Get-PSDrive -Name ($env:SystemDrive -replace ':', '') -ErrorAction SilentlyContinue
if ($sysDrive) { $drives.Add($sysDrive.Name + ':') }
foreach ($p in (Get-AzurCachePaths)) {
    if (Test-IsJunction $p) {
        $t = Get-JunctionTarget $p
        if ($t) {
            $root = [System.IO.Path]::GetPathRoot($t).TrimEnd('\')
            if ($root -and $drives -notcontains $root) { $drives.Add($root) }
        }
    }
}
foreach ($d in $drives | Select-Object -Unique) {
    $ps = Get-PSDrive -Name ($d -replace ':', '') -ErrorAction SilentlyContinue
    if ($ps) { Write-Host ("{0} drive free space: {1:N1} GB" -f $d, ($ps.Free / 1GB)) -ForegroundColor DarkGray }
}
