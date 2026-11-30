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
param([switch]$Remove)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force

# Elevate if not admin
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Admin rights required - requesting elevation (UAC)..." -ForegroundColor Yellow
    $arg = '-NoProfile -ExecutionPolicy Bypass -File "' + $MyInvocation.MyCommand.Path + '"'
    if ($Remove) { $arg += ' -Remove' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList $arg
    exit
}

# ---------- Collect paths (auto-detected, nothing hardcoded) ----------
$paths = New-Object System.Collections.Generic.List[string]

foreach ($c in @(Get-AzurClients)) {
    if ($c.InstallDir)   { $paths.Add($c.InstallDir) }
    if ($c.ExePath)      { $paths.Add((Split-Path -Parent $c.ExePath)) }
    if ($c.LauncherPath) { $paths.Add((Split-Path -Parent $c.LauncherPath)) }
}
foreach ($p in (Get-AzurCachePaths)) {
    $paths.Add($p)
    if (Test-IsJunction $p) {
        $t = Get-JunctionTarget $p
        if ($t) { $paths.Add($t) }
    }
}
$paths = $paths | Select-Object -Unique | Where-Object { $_ -and (Test-Path -LiteralPath $_ -ErrorAction SilentlyContinue) }

Write-Host "Defender exclusions to process:" -ForegroundColor Cyan
$paths | ForEach-Object { Write-Host ("  {0}" -f $_) }

foreach ($p in $paths) {
    if ($Remove) {
        Remove-MpPreference -ExclusionPath $p -ErrorAction SilentlyContinue
        Write-Host "Exclusion removed: $p" -ForegroundColor DarkGray
    } else {
        Add-MpPreference -ExclusionPath $p -ErrorAction SilentlyContinue
        Write-Host "Exclusion added: $p" -ForegroundColor Green
    }
}

if (-not $Remove) {
    Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Name AppCaptureEnabled -Value 0 -ErrorAction SilentlyContinue
    Write-Host "Game DVR background recording disabled." -ForegroundColor Green
}

Write-Host ""
if (-not $Remove) {
    Write-Host "Done. Current Defender exclusion paths:" -ForegroundColor Cyan
    (Get-MpPreference -ErrorAction SilentlyContinue).ExclusionPath
} else {
    Write-Host "Restored." -ForegroundColor Cyan
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBpl79SbpfG3Mc3
# GzlzTSyyS+0l1jlTf8j01JJM9dZ++qCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCB0B2wK8xv8MWV3D5sdFade
# 4biuTvPe8kOHoCbZ5jsZezANBgkqhkiG9w0BAQEFAASCAYBoj3TLTkV+XKtk8RQl
# Hsnx+d8ih46c04iGQ2c9i+Uz8G1L7hvEIZLeWZ72X8Np7B4uu11ZahJSEbqVyqgl
# TTMIhxZli/ozrbtL0Fnc53hQTbp0BYpUNlvr84tkAPMIYPGMbWsdE+DLIgL8zdbY
# nRJFBCwFe33ETrysjyX41FjX0Z78Dkc3/jejtAhQzTxhoa66XK90wr1WZwqLLcBo
# uuY76wd6NpgVdj0b5P7t68MyHFaIJOQBv19OnCAzNrdujZBwgp4HR5WFMKISuP6m
# dOLhOZteXk2EoK1PjS8iltxSRGaPHQsJPCBimwwrkHG4F+8H0AVyeZ2F/Gf/0ku9
# Gd/2yN20X2Vw4C9GDEYCTNFpgzw5nK+Ttx8DxsjOP4zGQQCcQjszc81AfV+dKjMM
# 4zou8aDfhcSx9gBUqad76oJGxGxGndy6W/3elYwLf0hb+Cc1Hf4SJKx59BUDDsXR
# ehRiF7xM1/35gkF+vKQn6/RIAkfRYX1WxpHoGV388h21gpk=
# SIG # End signature block
