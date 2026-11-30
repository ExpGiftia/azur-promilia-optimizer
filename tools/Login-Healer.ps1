<#
.SYNOPSIS
  Logon self-healer for the Azur Promilia (international servers) cache junctions.

.DESCRIPTION
  Cleaner apps can delete the %TEMP%\YostarJP junction, which makes the cache fall back
  to the system drive. This script registers a logon scheduled task that checks and
  rebuilds the junction automatically (idempotent).

  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Install              # install the task
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Install -TargetDir D:\AzurPromilia_Cache
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Status               # show status
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Heal                 # check + fix once now
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Uninstall            # remove the task

  Task name : AzurPromilia-EN-CacheJunctionHeal
  Trigger   : 20 s after the current user logs on
  Log       : heal-log.txt next to this script
#>
[CmdletBinding()]
param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Status,
    [switch]$Heal,
    [string]$TargetDir = ''
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
$TaskName = 'AzurPromilia-EN-CacheJunctionHeal'
$Log = Join-Path $PSScriptRoot 'heal-log.txt'

function Write-Log {
    param([string]$Text)
    ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Text) | Out-File -LiteralPath $Log -Append -Encoding utf8
}

function Do-Heal {
    param([string]$Dir)
    if (-not $Dir) { $Dir = Get-AzurSuggestionTarget }
    if (-not $Dir) { Write-Log 'ERROR could not determine target directory'; return $false }

    $before = @()
    $after = @()
    foreach ($p in (Get-AzurCachePaths)) {
        $n = Split-Path -Leaf $p
        $s = if (-not (Test-Path -LiteralPath $p)) { 'missing' }
             elseif (Test-IsJunction $p) { 'junction' }
             else { 'real-dir' }
        $before += "$n=$s"
    }

    $rows = @(Invoke-AzurJunctionMigrate -TargetDir $Dir)

    foreach ($p in (Get-AzurCachePaths)) {
        $n = Split-Path -Leaf $p
        $s = if (-not (Test-Path -LiteralPath $p)) { 'missing' }
             elseif (Test-IsJunction $p) { 'junction' }
             else { 'real-dir' }
        $after += "$n=$s"
    }

    $b = $before -join '; '; $a = $after -join '; '
    if ($a -match 'real-dir|missing') {
        Write-Log "FIX FAILED | before: $b | after: $a"
        return $false
    }
    $action = if ($b -eq $a) { 'no change' } else { 'repaired' }
    Write-Log "$action | before: $b | after: $a"
    return $true
}

if ($Status) {
    "Scheduled task '$TaskName':"
    $t = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($t) {
        $info = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction SilentlyContinue
        [pscustomobject]@{ State = $t.State; LastRun = $info.LastRunTime; LastResult = $info.LastTaskResult } | Format-List | Out-Host
        $t.Triggers | Select-Object -First 1 | Format-List | Out-Host
    } else { '  not installed (run -Install)' }
    "`nCurrent junction state:"
    foreach ($p in (Get-AzurCachePaths)) {
        if (-not (Test-Path -LiteralPath $p)) { "  [missing]  $p"; continue }
        if (Test-IsJunction $p) { "  [junction] $p -> $(Get-JunctionTarget $p)" }
        else { "  [real dir] $p" }
    }
    return
}

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        'Uninstall failed (admin rights may be needed).'
    } else {
        "Task '$TaskName' removed."
    }
    return
}

if ($Heal) {
    $null = Do-Heal -Dir $TargetDir
    'Result logged to: ' + $Log
    Get-Content -LiteralPath $Log -Tail 2 -ErrorAction SilentlyContinue
    return
}

if ($Install) {
    if (-not $TargetDir) { $TargetDir = Get-AzurSuggestionTarget }
    if (-not $TargetDir) { 'Cannot determine a target directory - use -TargetDir.'; return }

    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    }

    $scriptPath = $MyInvocation.MyCommand.Path
    $action = New-ScheduledTaskAction -Execute 'powershell.exe' `
        -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" -Heal -TargetDir "{1}"' -f $scriptPath, $TargetDir)
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
    $trigger.Delay = 'PT20S'
    $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 15)

    try {
        Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings `
            -Description 'Checks and rebuilds the Azur Promilia cache junction at logon, keeping the cache off the system drive' -ErrorAction Stop | Out-Null
        "Installed task '$TaskName': auto-check 20 s after logon, target $TargetDir"
        'Running a test now...'
        Start-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 10
        $info = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction SilentlyContinue
        "Test run result code: $($info.LastTaskResult) (0 = success)"
        Get-Content -LiteralPath $Log -Tail 1 -ErrorAction SilentlyContinue
    } catch {
        "Install failed: $($_.Exception.Message)"
    }
    return
}

'No action. Usage: -Install / -Uninstall / -Status / -Heal (see script header).'
