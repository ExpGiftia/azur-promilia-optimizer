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
    Write-Host (Get-AzurText "Waiting for the game to exit (up to $TimeoutMinutes min)..." "ゲームの終了を待っています（最大 $TimeoutMinutes 分）。") -ForegroundColor Yellow
    $idle = 0
    while ((Get-Date) -lt $deadline -and $idle -lt 3) {
        $running = @(Get-RunningGameProcesses)
        if ($running.Count -gt 0) { $idle = 0 } else { $idle++ }
        if ($idle -lt 3) { Start-Sleep -Seconds 20 }
    }
    if ($idle -lt 3) { Write-Host (Get-AzurText 'Timed out, proceeding with the current state.' '待機時間を過ぎたため、現在の起動状態を再確認します。') -ForegroundColor Yellow }
    else { Write-Host (Get-AzurText 'Game exited - starting the migration.' 'ゲームの終了を確認しました。移行を開始します。') -ForegroundColor Green }
}

if (-not $TargetDir) {
    $suggest = Get-AzurSuggestionTarget
    if ($Quiet) {
        $TargetDir = $suggest
    } else {
        $answer = Read-Host (Get-AzurText "Where should the cache live? (suggestion: $suggest) - press Enter for the suggestion, or enter 0 to cancel" "キャッシュの移行先を入力してください。Enter キーで候補（$suggest）を使用し、0 で中止します" "請輸入快取的移轉目的地（建議：$suggest）。按 Enter 使用建議路徑，或輸入 0 取消")
        if ($null -eq $answer -or ($answer.Trim() -eq '0' -or ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP' -and $answer.Trim() -ceq '０'))) { return }
        $TargetDir = if ($answer.Trim()) { $answer.Trim() } else { $suggest }
    }
}
if (-not $TargetDir) { Write-Host (Get-AzurText 'No usable target directory.' '使用できる移行先が見つかりませんでした。') -ForegroundColor Red; return }

Write-Host ((Get-AzurText 'Migration target: {0}' '移行先：{0}') -f $TargetDir) -ForegroundColor Cyan
$rows = @(Invoke-AzurJunctionMigrate -TargetDir $TargetDir -Force:$Force)

foreach ($r in $rows) {
    Write-Host ("  [{0}] {1} -> {2}" -f $r.State, $r.Path, $r.Target) -ForegroundColor $(if ($r.State -like '*intact*') { 'Green' } elseif ($r.State -like '*failed*') { 'Red' } else { 'Yellow' })
}

Write-Host ""


if ($rows | Where-Object { $_.State -like '*skipped*' }) {
    Write-Host (Get-AzurText "`nNote: parts skipped while the game was running - re-run after exiting the game." "`nゲームの起動中にスキップした項目があります。ゲームを終了してからもう一度お試しください。") -ForegroundColor Yellow
}
Write-Host (Get-AzurText "`nTip: run .\Login-Healer.ps1 -Install to auto-check/rebuild the junction at every logon." "`nログオン時に自動でジャンクションを修復するには、ツール一覧の「ログオン時の自動修復」で「登録」を選んでください。") -ForegroundColor DarkGray

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAx6TuRaMkN4Pbg
# jMrJsa791Weiz2jHdK9Yv3Cn5dsO9aCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCA6/vw1rrGhbVF5493nSkdu
# AuQVTjidOv5cnyZTUNIyCDANBgkqhkiG9w0BAQEFAASCAYCgaZbEqorBIcPqYZ8I
# VN9be62QjTdWKU/fcV+tuxxe0zxOdlfddVdjdPSkHU2CcqRQ7Qvfh1PZUHv6F7uF
# Fx8nzKZCBStQLx94gBTgG+Py0NjwdN01hFRvkx9vqvvhs8CQp9tnEW2oEGReJrXr
# QQVf9ZhZ1mI3Gt+lyNRysmFue2AhPLUEzeHIduYRncNOP7dkx1Ntj0ZVEIYvObok
# zIHsc8Zbn6nmTrj2xISZ6LDFzviCPb332Qp0okXDU0ITxhgL0FgSFC7kz5NtVA+o
# W4/5ZBNzLDX0k8R1kT8IJJj+2LIG/Au15/3VRM42aajrBo3zxygMk82O27h1X1bR
# DoeaHIFhfrSaBrFZVJxV0O9/tS49XSmli9ShI2RqxO0RqVMJlpnkQ8I514mCQFrC
# 8KoWGfciKHm7etna+P8wnZju5r21Fpo365rTRtJvDdc3S13PuOp0sw0bB7rLoDxt
# Cu5m1V1bQGM9RQsRM9w+/AZV2fQ7OcKRuDGKo3Mx26fyPv4=
# SIG # End signature block
