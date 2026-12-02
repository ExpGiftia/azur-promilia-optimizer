<#
.SYNOPSIS
  One-time system setup for Azur Promilia (International / JP client). Requires admin rights.

.DESCRIPTION
  Pure system settings, unrelated to the ACE anti-cheat:
    1) Adds the auto-detected game directory and shader-cache directory to Windows Defender
       exclusions, so real-time scanning does not slow down the ~450 MB cache rewrite;
    2) Disables Game DVR background recording.

  Run from an elevated PowerShell (UAC prompt appears if run with "Run with PowerShell"):
    powershell -ExecutionPolicy Bypass -File .\System-Setup.ps1

  -Remove  remove the exclusions added by this script (undo)
#>
[CmdletBinding()]
param(
    [switch]$Remove,
    [ValidateSet('en','ja-JP','zh-TW')][string]$UiLanguage
)

if ($UiLanguage) { $env:AZUR_OPTIMIZER_LANGUAGE = $UiLanguage }
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force

# Elevate if not admin
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host (Get-AzurText 'Admin rights required - requesting elevation (UAC)...' 'Windows の設定を変更するには、ユーザー アカウント制御の画面で「はい」を選択してください。') -ForegroundColor Yellow
    $arg = '-NoProfile -ExecutionPolicy Bypass -File "' + $MyInvocation.MyCommand.Path + '"'
    if ($env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') { $arg += ' -UiLanguage ' + $env:AZUR_OPTIMIZER_LANGUAGE }
    if ($Remove) { $arg += ' -Remove' }
    exit (Start-Process powershell.exe -Verb RunAs -ArgumentList $arg -Wait -PassThru).ExitCode
}

# ---------- Collect paths (auto-detected, nothing hardcoded) ----------
$paths = New-Object System.Collections.Generic.List[string]

foreach ($c in @(Get-AzurClients)) {
    if ($c.ExePath)      { $paths.Add((Split-Path -Parent $c.ExePath)) }
    if ($c.LauncherPath) { $paths.Add((Split-Path -Parent $c.LauncherPath)) }
}
foreach ($p in (Get-AzurCachePaths)) {
    $paths.Add((Join-Path $p 'ShaderProgramCodeCache'))
}
$paths = $paths | Select-Object -Unique | Where-Object { $_ -and (Test-Path -LiteralPath $_ -ErrorAction SilentlyContinue) }

Write-Host (Get-AzurText 'Defender exclusions to process:' 'Defender の除外設定の対象：') -ForegroundColor Cyan
$paths | ForEach-Object { Write-Host ("  {0}" -f $_) }

. (Join-Path $PSScriptRoot 'lib\Azur-Defender.ps1')
Update-AzurExclusions $paths ([bool]$Remove) 2

if (-not $Remove) {
    & (Join-Path $PSScriptRoot 'lib\Set-AzurGameCapture.ps1')
}

Write-Host ""
if (-not $Remove) {
    Write-Host (Get-AzurText 'Done. Current Defender exclusion paths:' '設定が完了しました。現在の Defender の除外パス：') -ForegroundColor Cyan
    (Get-MpPreference -ErrorAction SilentlyContinue).ExclusionPath
} else {
    Write-Host (Get-AzurText 'Restored.' '除外設定を復元しました。') -ForegroundColor Cyan
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAHC9r0yzv3nDx6
# L3xoc2Tvmzzpa1lJIQnX3BAw0VY5p6CCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCAkqLYCEwHcOBwh3/IoF0J6
# n9XZuHMJRq5sn9USTo38gjANBgkqhkiG9w0BAQEFAASCAYBNQi8dQYT+qhDsubzQ
# xyHr1SLKOypO7Hxg5rBiCndoZGzVwZAQPHwXEslD/5DkvVCEIQm7gRnLlrFXAdas
# PIcZfd8cxzdVTVyZWjjBA68jmsW1tktB+DtsqN9Fc15EgV/uQ9Tmj4Fbp6cvtURO
# mUhyVNBu72ciL9XJfIrciGlKQzWzwSpXLJFOi3ymMncla5PbnpjV4HbhEP5hubdg
# 2gqIgU1Jjm+9x327BQBiB08aEgjAHFEBKGWwH/+i8HrXPpJ8CmgFkBooFEOrcLAj
# kpGWYQJkKQMaUKsgCBExvNKqQGJNHk25uo/OMhbv7XxRe4sU3MqN1bj0C2Mef1iR
# hjRFn/wmKEdr0oabvB6e9XCStp0TSOxjcwCO9DM9X3/H1HMbWw13oATx9X9yGsYZ
# xPurWapcEI4bqFzy5IGH6FP0jT3wSxNpqlEUT8EcuYY88sGpMEeuvuaEogp+ymcC
# 9vlLzR0OkJVE2PDKYWoPIE9KdMcU1/ovv3GrpU/F2z8xShQ=
# SIG # End signature block
