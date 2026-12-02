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
        $answer = Read-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { "請輸入快取的移轉目的地（建議：$suggest）。按 Enter 使用建議路徑，或輸入 0 取消" } else { "Where should the cache live? (suggestion: $suggest) - press Enter for the suggestion, or enter 0 to cancel" })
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


if ($rows | Where-Object { $_.State -like '*skipped*' }) {
    Write-Host "`nNote: parts skipped while the game was running - re-run after exiting the game." -ForegroundColor Yellow
}
Write-Host "`nTip: run .\Login-Healer.ps1 -Install to auto-check/rebuild the junction at every logon." -ForegroundColor DarkGray

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBTbCozsMz4ni1I
# i/H7Lg3PI8TdvsnLfolT9+uTRyWBV6CCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDQyzutn983SJtrlAHE08CV
# 5kFXmpYdVhxfrTEtEKpPPjANBgkqhkiG9w0BAQEFAASCAYDaIesD3YHA8EWNvBeo
# J3fFGK6MLaMRs9rmg23udvJfLcdYcTmJKGNQbvgGPfUzGvYPxcCwsbum5uf7EC7p
# WUcqPoyYQqscGVSYbHrSKmiHfjfYmb/LxMTNHMpKKKrERlMWx42gm+oxX2Hv5Ne9
# czzUgYLbdV0X41DvjiU89UjjN16SQMW60emMARAaGMxJBGWJjMbckxZ/tV1v3V1m
# flf73EXP6IsQQNv0+M+VPvbb9sDNBcn9ZkRcJDCA6cl5a1/HyM+kZ3xAHwJu5eW7
# ESC+4rrFjNlfBj024BejzEPo3vc7H+LQa3y1t48h4fbC5fuE61eNfXtgf12B79qR
# lkUWKv2wqgZeg+9iYAbTDvjH8nplWrU7S7olr2to3Svm4SJMmrgJAA7oGEwNJWpV
# X41GRtx/k2wflLigaKuo8CJe2aXwIIEV3wrpJd1lhHdU3dT7k4UVcpRdd0fPbyuY
# ofE8VEiiUc2KCvKVhTReasgU4TWmRxeXvDpk9yykVXrhS94=
# SIG # End signature block
