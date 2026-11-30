<#
.SYNOPSIS
  Cache write monitor for Azur Promilia: measures how many MB each session writes.

.DESCRIPTION
  Scans the auto-detected cache directory (%TEMP%\YostarJP) every N seconds and logs
  file count / total size / new files, to the console and a CSV.
  Start it before launching the game to see how much gets written per session.
  If the cache dir is a junction (moved to another drive), the real files behind it are counted.

  powershell -ExecutionPolicy Bypass -File .\Cache-Monitor.ps1 -DurationMinutes 30

  -DurationMinutes  how long to monitor (default 15)
  -IntervalSeconds  sampling interval in seconds (default 5)
  -OutCsv           output CSV (default: cache-write-log.csv next to this script)
#>
[CmdletBinding()]
param(
    [int]$DurationMinutes = 15,
    [int]$IntervalSeconds = 5,
    [string]$OutCsv = ''
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
if (-not $OutCsv) { $OutCsv = Join-Path $PSScriptRoot 'cache-write-log.csv' }

$roots = @(Get-AzurCachePaths) | Where-Object { Test-Path -LiteralPath $_ }

function Get-DirStats {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        return [pscustomobject]@{ Exists = $false; Count = 0; Bytes = [long]0; Newest = $null }
    }
    $files = @(Get-ChildItem -LiteralPath $Path -File -Recurse -Force -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        Exists = $true
        Count  = $files.Count
        Bytes  = [long](($files | Measure-Object -Property Length -Sum).Sum)
        Newest = if ($files) { ($files | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } else { $null }
    }
}

function Format-MB([long]$Bytes) { '{0:N1} MB' -f ($Bytes / 1MB) }

$start = Get-Date
$end = $start.AddMinutes($DurationMinutes)
$baseline = @{}
$seen = @{}
$rows = New-Object System.Collections.Generic.List[object]

Write-Host "Monitoring started: $($start.ToString('HH:mm:ss')), $DurationMinutes min, every $IntervalSeconds s." -ForegroundColor Yellow
Write-Host "Launch the game now to observe the write volume. Ctrl+C to stop early.`n"

foreach ($p in $roots) {
    $key = Split-Path -Leaf $p
    $baseline[$key] = Get-DirStats $p
    $seen[$key] = @{}
    Get-ChildItem -LiteralPath $p -File -Recurse -Force -ErrorAction SilentlyContinue |
        ForEach-Object { $seen[$key][$_.FullName] = $true }
    if (Test-IsJunction $p) {
        Write-Host ("[{0}] {1} -> {2} (junction) {3} files, {4}" -f $key, $p, (Get-JunctionTarget $p), $baseline[$key].Count, (Format-MB $baseline[$key].Bytes)) -ForegroundColor Cyan
    } else {
        Write-Host ("[{0}] {1} : {2} files, {3}" -f $key, $p, $baseline[$key].Count, (Format-MB $baseline[$key].Bytes)) -ForegroundColor Cyan
    }
}

while ((Get-Date) -lt $end) {
    Start-Sleep -Seconds $IntervalSeconds
    foreach ($p in $roots) {
        $key = Split-Path -Leaf $p
        $s = Get-DirStats $p
        if (-not $s.Exists) { continue }

        $new = @(Get-ChildItem -LiteralPath $p -File -Recurse -Force -ErrorAction SilentlyContinue |
                 Where-Object { -not $seen[$key].ContainsKey($_.FullName) })
        foreach ($n in $new) { $seen[$key][$n.FullName] = $true }

        $row = [pscustomobject]@{
            Time            = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
            Dir             = $key
            Path            = $p
            FileCount       = $s.Count
            TotalMB         = [math]::Round($s.Bytes / 1MB, 2)
            NewFiles        = $new.Count
            NewMB           = if ($new.Count) { [math]::Round((($new | Measure-Object -Property Length -Sum).Sum) / 1MB, 2) } else { 0 }
            DeltaFromStartMB = [math]::Round(($s.Bytes - $baseline[$key].Bytes) / 1MB, 2)
        }
        $rows.Add($row) | Out-Null

        if ($new.Count -gt 0) {
            Write-Host ("{0}  [{1}] {2} files / {3} MB, new {4} / {5} MB" -f `
                $row.Time, $key, $row.FileCount, $row.TotalMB, $row.NewFiles, $row.NewMB) -ForegroundColor Green
            $new | Sort-Object Length -Descending | Select-Object -First 3 |
                ForEach-Object { Write-Host ("        + {0}  {1:N2} MB" -f $_.Name, ($_.Length / 1MB)) -ForegroundColor DarkGray }
        }
    }
}

if ($rows.Count -gt 0) {
    $rows | Export-Csv -LiteralPath $OutCsv -NoTypeInformation -Encoding UTF8
    Write-Host "`nDetails saved to: $OutCsv" -ForegroundColor Cyan
}

Write-Host "`n===== Summary =====" -ForegroundColor Yellow
foreach ($p in $roots) {
    $key = Split-Path -Leaf $p
    $s = Get-DirStats $p
    $d = $s.Bytes - $baseline[$key].Bytes
    Write-Host ("[{0}] start {1} -> end {2}, new writes {3}, currently {4} files" -f `
        $key, (Format-MB $baseline[$key].Bytes), (Format-MB $s.Bytes), (Format-MB $d), $s.Count)
}
