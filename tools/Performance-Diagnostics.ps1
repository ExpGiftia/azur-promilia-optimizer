<#
.SYNOPSIS
  Performance diagnostics for Azur Promilia: samples CPU / RAM / GPU while you play.

.DESCRIPTION
  Run while the game is running; samples at a fixed interval and writes a CSV:
    - total CPU usage %
    - available RAM MB and committed memory %
    - busiest GPU engine utilization %
  Use it to confirm whether the bottleneck is CPU/RAM rather than the GPU, and whether
  free RAM keeps shrinking over time (memory-leak signature).

  powershell -ExecutionPolicy Bypass -File .\Performance-Diagnostics.ps1 -Seconds 300

  -Seconds   total sampling duration (default 300 s)
  -Interval  sampling interval in seconds (default 3)
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 86400)][int]$Seconds = 300,
    [ValidateRange(1, 3600)][int]$Interval = 3,
    [string]$OutCsv
)

$ErrorActionPreference = 'Stop'
if (!$OutCsv) {
    $fileName = 'performance-diagnostics-{0}.csv' -f (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
    $OutCsv = Join-Path (Split-Path -Parent $PSScriptRoot) $fileName
}
$OutCsv = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutCsv)
$clock = [Diagnostics.Stopwatch]::StartNew()

Write-Host ('Sampling for {0} seconds at {1}-second intervals.' -f $Seconds, $Interval) -ForegroundColor Yellow
Write-Host ('Writing samples to {0}. Press Ctrl+C to stop early.' -f $OutCsv) -ForegroundColor Cyan

do {
    $sampleTime = Get-Date
    $cpu = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue
    $memory = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory -ErrorAction SilentlyContinue
    $gpu = Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -ErrorAction SilentlyContinue
    $row = [pscustomobject]@{
        Time = $sampleTime.ToString('yyyy-MM-dd HH:mm:ss')
        CPU_Pct = $cpu.PercentProcessorTime
        RAMFree_MB = $memory.AvailableMBytes
        RAMCommit_Pct = $memory.PercentCommittedBytesInUse
        GPUbusiest_Pct = ($gpu | Measure-Object UtilizationPercentage -Maximum).Maximum
    }
    $row | Export-Csv -LiteralPath $OutCsv -NoTypeInformation -Encoding UTF8 -Append
    Write-Host ('{0}  CPU {1}%  free RAM {2} MB  committed {3}%  busiest GPU engine {4}%' -f $row.Time, $row.CPU_Pct, $row.RAMFree_MB, $row.RAMCommit_Pct, $row.GPUbusiest_Pct)
    if ($null -eq $row.CPU_Pct -and $null -eq $row.RAMFree_MB -and $null -eq $row.GPUbusiest_Pct) {
        throw 'Windows returned no performance counter data.'
    }

    $remaining = $Seconds - $clock.Elapsed.TotalSeconds
    if ($remaining -gt 0) { Start-Sleep -Milliseconds ([int](1000 * [Math]::Min($Interval, $remaining))) }
} while ($clock.Elapsed.TotalSeconds -lt $Seconds)

Write-Host ('Sampling finished. CSV saved to {0}.' -f $OutCsv) -ForegroundColor Cyan
