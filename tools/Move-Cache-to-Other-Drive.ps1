<#
.SYNOPSIS
  Move the Azur Promilia (international servers: JP / KR / TW) shader cache off the
  system drive using directory junctions.

.DESCRIPTION
  The game writes ~450 MB of shader cache to %TEMP%\YostarJP on every launch.
  This script moves that directory to another drive and points the original %TEMP%
  path at it with a junction: transparent to the game, no shortcut changes, no admin
  rights required. The system drive stops growing.

  Idempotent - safe to re-run any time (e.g. after a cleaner app deletes the junction).

  powershell -ExecutionPolicy Bypass -File .\Move-Cache-to-Other-Drive.ps1
  powershell -ExecutionPolicy Bypass -File .\Move-Cache-to-Other-Drive.ps1 -TargetDir D:\AzurPromilia_Cache
  powershell -ExecutionPolicy Bypass -File .\Move-Cache-to-Other-Drive.ps1 -TargetDir D:\AzurPromilia_Cache -WaitForExit

  -TargetDir       migration target (interactive by default; suggestion: fixed disk with most free space)
  -Force           migrate even while the game runs (not recommended)
  -WaitForExit     wait for the game to exit, then migrate automatically
  -TimeoutMinutes  max wait for -WaitForExit (default 480)
  -Quiet           non-interactive: use the suggested target (for scheduled tasks)
#>
[CmdletBinding()]
param(
    [string]$TargetDir = '',
    [switch]$Force,
    [switch]$WaitForExit,
    [int]$TimeoutMinutes = 480,
    [switch]$Quiet
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force

if ($WaitForExit) {
    $deadline = (Get-Date).AddMinutes($TimeoutMinutes)
    Write-Host "Waiting for the game to exit (up to $TimeoutMinutes min)..." -ForegroundColor Yellow
    $idle = 0
    while ((Get-Date) -lt $deadline -and $idle -lt 3) {
        $running = @(Get-RunningGameProcesses)
        if ($running.Count -gt 0) { $idle = 0 } else { $idle++ }
        if ($idle -lt 3) { Start-Sleep -Seconds 20 }
    }
    if ($idle -lt 3) { Write-Host "Timed out, proceeding with the current state." -ForegroundColor Yellow }
    else { Write-Host "Game exited - starting the migration." -ForegroundColor Green }
}

if (-not $TargetDir) {
    $suggest = Get-AzurSuggestionTarget
    if ($Quiet) {
        $TargetDir = $suggest
    } else {
        $answer = Read-Host "Where should the cache live? (suggestion: $suggest) - press Enter for the suggestion, or enter 0 to cancel"
        if ($null -eq $answer -or $answer -eq '0') { return }
        $TargetDir = if ($answer.Trim()) { $answer.Trim() } else { $suggest }
    }
}
if (-not $TargetDir) { Write-Host "No usable target directory." -ForegroundColor Red; return }

Write-Host ("Migration target: {0}" -f $TargetDir) -ForegroundColor Cyan
$rows = @(Invoke-AzurJunctionMigrate -TargetDir $TargetDir -Force:$Force)

foreach ($r in $rows) {
    Write-Host ("  [{0}] {1} -> {2}" -f $r.State, $r.Path, $r.Target) -ForegroundColor $(if ($r.State -like '*intact*') { 'Green' } elseif ($r.State -like '*failed*') { 'Red' } else { 'Yellow' })
}

Write-Host ""
foreach ($r in $rows) {
    if ($r.State -like '*failed*' -or -not (Test-IsJunction $r.Path)) { continue }
    $probe = Join-Path $r.Path '_link_test.txt'
    try {
        Set-Content -LiteralPath $probe -Value 'ok' -ErrorAction Stop
        $ok = Test-Path -LiteralPath (Join-Path $r.Target '_link_test.txt')
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
        Write-Host ("[{0}] write-through check: {1}" -f $r.Path, $(if ($ok) { 'PASSED, writes land on ' + $r.Target } else { 'FAILED' })) -ForegroundColor $(if ($ok) { 'Green' } else { 'Red' })
    } catch {
        Write-Host ("[{0}] write-through check failed: {1}" -f $r.Path, $_.Exception.Message) -ForegroundColor Red
    }
}

if ($rows | Where-Object { $_.State -like '*skipped*' }) {
    Write-Host "`nNote: parts skipped while the game was running - re-run after exiting the game." -ForegroundColor Yellow
}
Write-Host "`nTip: run .\Login-Healer.ps1 -Install to auto-check/rebuild the junction at every logon." -ForegroundColor DarkGray
