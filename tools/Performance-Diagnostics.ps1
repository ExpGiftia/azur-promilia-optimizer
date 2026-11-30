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
    [int]$Seconds = 300,
    [int]$Interval = 3
)

$ErrorActionPreference = 'SilentlyContinue'
$OutCsv = Join-Path $PSScriptRoot 'performance-diagnostics.csv'

$cpuC  = '\Processor(_Total)\% Processor Time'
$memC  = '\Memory\Available MBytes'
$commC = '\Memory\% Committed Bytes In Use'
$gpuC  = '\GPU Engine(*)\Utilization Percentage'

$rows = New-Object System.Collections.Generic.List[object]
$deadline = (Get-Date).AddSeconds($Seconds)

Write-Host ("Diagnostics started: {0} s, every {1} s..." -f $Seconds, $Interval) -ForegroundColor Yellow
Write-Host "Play normally (especially the scenes that stutter). Ctrl+C to stop early.`n"

while ((Get-Date) -lt $deadline) {
    $ts = (Get-Date).ToString('HH:mm:ss')
    $cpu = $null; $avail = $null; $comm = $null; $gmax = $null

    $s = Get-Counter -Counter $cpuC -ErrorAction SilentlyContinue
    if ($s) { $cpu = [math]::Round($s.CounterSamples[0].CookedValue, 1) }

    $s = Get-Counter -Counter $memC -ErrorAction SilentlyContinue
    if ($s) { $avail = [math]::Round($s.CounterSamples[0].CookedValue, 0) }

    $s = Get-Counter -Counter $commC -ErrorAction SilentlyContinue
    if ($s) { $comm = [math]::Round($s.CounterSamples[0].CookedValue, 1) }

    $s = Get-Counter -Counter $gpuC -ErrorAction SilentlyContinue
    if ($s -and $s.CounterSamples) { $gmax = [math]::Round(($s.CounterSamples | Measure-Object CookedValue -Maximum).Maximum, 1) }

    $rows.Add([pscustomobject]@{
        Time          = $ts
        CPU_Pct       = $cpu
        RAMFree_MB    = $avail
        RAMCommit_Pct = $comm
        GPUbusiest_Pct = $gmax
    }) | Out-Null

    Write-Host ("{0}  CPU {1}%  free RAM {2} MB  committed {3}%  GPU busiest {4}%" -f $ts, $cpu, $avail, $comm, $gmax)
    Start-Sleep -Seconds $Interval
}

if ($rows.Count -gt 0) {
    $rows | Export-Csv -LiteralPath $OutCsv -NoTypeInformation -Encoding UTF8
    Write-Host "`nDetails saved to: $OutCsv" -ForegroundColor Cyan

    $avgCpu = [math]::Round(($rows | Where-Object { $_.CPU_Pct -ne $null } | Measure-Object CPU_Pct -Average).Average, 1)
    $avgGpu = [math]::Round(($rows | Where-Object { $_.GPUbusiest_Pct -ne $null } | Measure-Object GPUbusiest_Pct -Average).Average, 1)
    $firstRam = $rows[0].RAMFree_MB
    $lastRam  = $rows[$rows.Count - 1].RAMFree_MB
    Write-Host "===== Summary =====" -ForegroundColor Yellow
    Write-Host ("Average CPU {0}% / GPU (busiest engine) {1}%" -f $avgCpu, $avgGpu)
    if ($firstRam -and $lastRam) {
        $delta = [math]::Round($firstRam - $lastRam, 0)
        Write-Host ("Free RAM: start {0} MB -> end {1} MB (delta {2} MB)" -f $firstRam, $lastRam, $delta)
        if ($delta -gt 800) { Write-Host "Free RAM is shrinking steadily - consistent with a memory leak. Fully restarting the game is the most effective fix." -ForegroundColor DarkYellow }
    }
    Write-Host "Reading: if GPU stays far below 90% while CPU is high and RAM shrinks, the bottleneck is CPU/RAM, not the GPU. Prioritize: close the launcher, close background apps, restart the game to clear leaked memory, turn off DLSS." -ForegroundColor Cyan
}
