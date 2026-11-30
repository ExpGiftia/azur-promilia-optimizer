<#
.SYNOPSIS
  Restores settings changed by Optimize-Performance.ps1 / Start-Optimized.ps1.

.DESCRIPTION
  - Restores the power plan recorded in power-scheme-state.txt (falls back to Balanced);
  - Resets any running game process priority back to Normal.

  powershell -ExecutionPolicy Bypass -File .\Restore-Performance.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

if (!$PSCmdlet.ShouldProcess('Windows', 'Restore power plan and game process priority')) { return }
$active = Restore-AzurPowerPlan -StateFile $StateFile
Write-Host ("Power plan restored: {0}" -f $active) -ForegroundColor Green

Get-Process -ErrorAction SilentlyContinue |
    Where-Object { $_.ProcessName -match '^AzurPromilia(JP)?$' } |
    ForEach-Object {
        try {
            $_.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::Normal
            Write-Host ("{0} (PID {1}) priority reset to Normal" -f $_.ProcessName, $_.Id) -ForegroundColor DarkGray
        } catch { Write-Warning $_.Exception.Message }
    }

Write-Host "Done."
