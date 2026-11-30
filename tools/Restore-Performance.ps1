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

if (!$PSCmdlet.ShouldProcess('Windows', $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '電源プランとゲームプロセスの優先度を復元' } else { 'Restore power plan and game process priority' }))) { return }
$active = Restore-AzurPowerPlan -StateFile $StateFile
Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "電源プランを復元しました（{0}）。" } else { "Power plan restored: {0}" }) -f $active) -ForegroundColor Green

Get-Process -ErrorAction SilentlyContinue |
    Where-Object { $_.ProcessName -match '^AzurPromilia(JP)?$' } |
    ForEach-Object {
        try {
            $_.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::Normal
            Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "{0}（PID {1}）の優先度を「通常」に戻しました。" } else { "{0} (PID {1}) priority reset to Normal" }) -f $_.ProcessName, $_.Id) -ForegroundColor DarkGray
        } catch { Write-Warning $_.Exception.Message }
    }

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "完了しました。" } else { "Done." })
