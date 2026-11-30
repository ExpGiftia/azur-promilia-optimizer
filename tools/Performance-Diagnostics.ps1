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

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAgCWsdlO+2waH1
# 2uqxy4HxkxIujYLFard34DN3REdZnaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
# uEf6P6t3S1+IMA0GCSqGSIb3DQEBCwUAMDkxNzA1BgNVBAMMLkV4cEdpZnRpYSBB
# enVyIFByb21pbGlhIE9wdGltaXplciBDb2RlIFNpZ25pbmcwHhcNMjYxMTMwMjMz
# ODEzWhcNMjkxMTMwMjM0ODEzWjA5MTcwNQYDVQQDDC5FeHBHaWZ0aWEgQXp1ciBQ
# cm9taWxpYSBPcHRpbWl6ZXIgQ29kZSBTaWduaW5nMIIBojANBgkqhkiG9w0BAQEF
# AAOCAY8AMIIBigKCAYEA8KT4NVMMBUB4gkhxtI8ANkk+rB+Mqce56xdTORHpXMp8
# W5rybaCwA3BFHfd1WIDEQ46jEO8bcMM2hgF8uZEl0+VZ7+VN0SqVHstR7aXvv6s5
# EfUO8yWiQloyCHKHhJtimB2liB+3IysWu16K8pF+Ohz8kN3ZuiVNjQkX2myeTHgN
# ZmuMNNV+68B5hojJsoHNP9bVBq1u4+QPzjFAwLySgPMXPJwmntRCnwrmts48/rJA
# vSKbrtHeASYCGlyUv9WyoJRHH66LDOelkTmIZaMDaKKbCyaEMIQd/y4C5GlDMTbW
# QqRhtTrNLYmeW2iIh1/LZWsOLW45XOsiFVtUet7jdhXXdXP6wYu2FxAsgPZW7xqi
# tLz2kRgDnv+PE+xxAwVl4IUWr3NBZ04Xg3PQFSud9V3dpz50poDgePi900gqw7XV
# W290/5MU2QVoOdFPHrdtL2fIHYOzDb3KvaJOWvyNiXRCqKG2jbVAbu/n+pbHRJYk
# b6xj6msie+4fFfOFsaOdAgMBAAGjRjBEMA4GA1UdDwEB/wQEAwIHgDATBgNVHSUE
# DDAKBggrBgEFBQcDAzAdBgNVHQ4EFgQUJoTZ/dN4TbIHYBhPpxJNQPWFEi0wDQYJ
# KoZIhvcNAQELBQADggGBAHm8UJcyZYj0+El8ZYFsgXQAAMJa/UBXPmoV54AzYZ49
# i6KqfzcJ7lv/VnLgBK2QI1V+6d1MG/dF/Aopx3m4VSl7HObPToko9GXstu/4vTe7
# v2NB+LoteijYUqZ4QpnZaFwt7XOsCTHacXkv1VV2mjhO1IIbMq4W5i2gO3I4PRDb
# aSj04B4dgbVtwoQ/XCU4KEO+L9L/wbzReg5I3XhBU10ZKt+/zStQK78Fb+7nkQxk
# Cp1Zpmr+g19qAeEX3kuHwdRib0MJ7cgfzTMn3WV+ebW0tV4sVJCljA5uy674rVUj
# SkGJDrwSl/rmiGjRzhmABkL4L6xDIJAgixMk0+t/tb8EddjmN3xBCy2LV7XdugDm
# OIL+Yzmq+KaWIxq2gxgjBhkhMHe0j0KMTKOOywtcXPZ0y4XYNicKbqoxouLFuiX0
# 7qsJ30BmyfidG2uhhFb7Chn7mMWkq7Iel96b1fo2PTO7Asei9sqqb787QJzqkL7l
# MwhWJMCeOup41EXo1TV7eDGCAn8wggJ7AgEBME0wOTE3MDUGA1UEAwwuRXhwR2lm
# dGlhIEF6dXIgUHJvbWlsaWEgT3B0aW1pemVyIENvZGUgU2lnbmluZwIQJK6WGtDK
# x7hH+j+rd0tfiDANBglghkgBZQMEAgEFAKCBhDAYBgorBgEEAYI3AgEMMQowCKAC
# gAChAoAAMBkGCSqGSIb3DQEJAzEMBgorBgEEAYI3AgEEMBwGCisGAQQBgjcCAQsx
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCBON4xppHewJsjQXkJwRfxo
# n8LKby+lSa6qOfNZpiLBODANBgkqhkiG9w0BAQEFAASCAYCFk5SvHmoaqOuP8hp1
# bDcDTMAUKsR2gBw1RdZWT2QAQy9yfcwMwJBT2Y8THieZDxW42a0VZmjR6uon/Ztj
# mY3NNi/CD3GX22l/HKcas6LvcHL+Vo3RqwRvLu2fp3DnSg/nKjES/8BpfIhY7LLY
# 8eAgMdj30xnQE60KHWK5tlaBOUMEFYXfTiPbPgzBUd590oE4URaNhhkxhPRTjVOC
# qeF0WYnl1WPLl1GG4MuQIbdmwYZvCYVbir1HghaYsOFgN2if4iGv6W8JWhOoQG7P
# Ufk3Y5FrDl6BGBBI1koU54JZmmbL3ajxxGnhHhSDG0Nzvwgri+NhWtco4vc75q7I
# m2/jlWm5wX0bwjxEaH8Jz21+T+R9v3Sf4XQuMm7ouW5aMYNqyzqgLpm0Ah3QjNMl
# Vxk+k5e0+hETYVEKcfpdbDdMxsI53oFbeheJ4oSfbHclPv3rpy71y23vJDeGeouA
# Ha18kCX+x8zjYVjQiM7GLfiusjW/paDrmiMNkbu4mhbc95c=
# SIG # End signature block
