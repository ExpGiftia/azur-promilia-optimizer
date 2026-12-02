<#
.SYNOPSIS
  Standalone shader-cache cleaner for Azur Promilia (international servers: JP / KR / TW).
  Auto-detects everything - no hardcoded paths.

.DESCRIPTION
  The game re-writes ~450 MB of shader cache (ShaderProgramCodeCache) to %TEMP% on
  every launch and never cleans the old files:
    JP: %TEMP%\YostarJP
    TW: %TEMP%\manju  or  %TEMP%\manjuu
    KR: %TEMP%\nexon\AzurPromilia*  (auto-discovered)

  This script:
    - auto-detects the cache directory and the installed client (for display only);
    - detects whether the game/launcher is running (process name + path patterns);
    - if the cache dir is a directory junction (moved to another drive), only its
      only active .spcb shader files are removed; junctions, backups and crash logs are kept;
    - prints free space of the system drive and the drive that actually holds the cache.

  Usage:
    powershell -ExecutionPolicy Bypass -File .\Clean-Cache.ps1           # clean now
    powershell -ExecutionPolicy Bypass -File .\Clean-Cache.ps1 -DryRun   # preview only
    powershell -ExecutionPolicy Bypass -File .\Clean-Cache.ps1 -Force    # clean even while the game runs (not recommended)

  Deleting the cache is safe: the game regenerates it; account/saves are unaffected.
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Force
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force

Write-Host "===== Azur Promilia (JP / KR / TW) - Cache Cleaner =====" -ForegroundColor Cyan

# ---------- Detect client (display only) ----------
$clients = @(Get-AzurClients)
if ($clients.Count -gt 0) {
    Write-Host "`nDetected game client:" -ForegroundColor Cyan
    foreach ($c in $clients) {
        Write-Host ("  [{0}] {1}" -f $c.Label, $c.InstallDir)
        if ($c.ExePath)      { Write-Host ("       game:    {0}" -f $c.ExePath) }
        if ($c.LauncherPath) { Write-Host ("       launcher:{0}" -f $c.LauncherPath) }
    }
} else {
    Write-Host "`nClient not detected in registry/common locations (cleaning is unaffected - it only targets the %TEMP% cache dir)." -ForegroundColor DarkYellow
}

# ---------- Running check ----------
$running = @(Get-RunningGameProcesses)
if ($running.Count -gt 0) {
    $running | Select-Object -First 3 Id, ProcessName, Path | Format-Table -AutoSize | Out-Host
    if (-not $Force -and -not $DryRun) {
        Write-Host "Game/launcher is still running. Exit the game first (or use -Force)." -ForegroundColor Red
        exit 1
    }
    if (-not $Force) {
        Write-Host "Game is running - preview only, nothing will be deleted." -ForegroundColor Yellow
    } else {
        Write-Host "Game is running and -Force was given, attempting cleanup anyway..." -ForegroundColor Yellow
    }
}

# ---------- Clean ----------
Write-Host "`nCache directory (auto-detected):" -ForegroundColor Cyan
$rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$Force)
$total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1

foreach ($r in $rows) {
    if ($r.Path -eq '(total)') { continue }
    $mb = [math]::Round($r.Bytes / 1MB, 1)
    if (-not $r.Exists) {
        Write-Host ("  [skip] {0} (does not exist)" -f $r.Path) -ForegroundColor DarkGray
    } else {
        $color = if ($r.Action -like '*junction kept*') { 'Green' } else { 'Yellow' }
        Write-Host ("  [{0}] {1} -> {2} files / {3} MB" -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor $color
    }
}

Write-Host ""
if ($DryRun) {
    Write-Host ("Preview total: {0} files / {1:N1} MB (nothing deleted)" -f $total.Files, ($total.Bytes / 1MB)) -ForegroundColor Yellow
} else {
    Write-Host ("Cleanup finished: {0} files / {1:N1} MB processed." -f $total.Files, ($total.Bytes / 1MB)) -ForegroundColor Green
}

# ---------- Free space of relevant drives ----------
$drives = New-Object System.Collections.Generic.List[string]
$sysDrive = Get-PSDrive -Name ($env:SystemDrive -replace ':', '') -ErrorAction SilentlyContinue
if ($sysDrive) { $drives.Add($sysDrive.Name + ':') }
foreach ($p in (Get-AzurCachePaths)) {
    if (Test-IsJunction $p) {
        $t = Get-JunctionTarget $p
        if ($t) {
            $root = [System.IO.Path]::GetPathRoot($t).TrimEnd('\')
            if ($root -and $drives -notcontains $root) { $drives.Add($root) }
        }
    }
}
foreach ($d in $drives | Select-Object -Unique) {
    $ps = Get-PSDrive -Name ($d -replace ':', '') -ErrorAction SilentlyContinue
    if ($ps) { Write-Host ("{0} drive free space: {1:N1} GB" -f $d, ($ps.Free / 1GB)) -ForegroundColor DarkGray }
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCCbDaXnnxwyyOcF
# 5o+jHrVitbuNNcYP7yArvsnZ+gb5kaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCA86c4cPM7zT9uQNZTxJkDo
# T3lbImlDAWV3seuISX1SwzANBgkqhkiG9w0BAQEFAASCAYCrvw0nf8YGrdZyGUmw
# nzxTkcaUSBaWJd0nau3vZ9xVFzCHKcwqGOXJXqfYt3PfdlmQPC2DSdVo1ZVk0OEr
# jVeBe//y+L634kqWER9tgTHTBmzn21x5q5WKbKcFvpEiLFrvNHzF3vftHoaEjFjT
# lZIcolDyv7F8v6zxqfsZPCWb3Q54AHr4Jh8c8b5H60pvfjM49R/eli0E6Ljaa1u/
# EjIjIWDdesEL2lxzkE/kAMER12J290SKmLNOYykqLIdUQn7TkURf5ReVllanAZka
# jugbCU4Er+nSS+FX2upfKKZYuvun3+8SKFtk3ksBdHcOeUygtGdwiSXUfTBR9b7i
# /8zy6MKyNi2OBgo5I80lGjGWZLGljDyukeL5dFod8xQQijHP0vkiu3WKof0SrJ/U
# sRxajMOLu1srog95hEOzn/hUR0rdwSv/ngCNu0BjxG/m6KpK98ieMj68A6BZDq5o
# pEa/4iCvWX45k5AhqNmsqPz9wvHQayJ8nFl0owfSK3kn1Wg=
# SIG # End signature block
