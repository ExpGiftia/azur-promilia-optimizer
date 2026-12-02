<#
.SYNOPSIS
  Logon self-healer for the Azur Promilia (international servers) cache junctions.

.DESCRIPTION
  Cleaner apps can delete the %TEMP%\YostarJP junction, which makes the cache fall back
  to the system drive. This script registers a logon scheduled task that checks and
  rebuilds the junction automatically (idempotent).

  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Install              # install the task
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Install -TargetDir D:\AzurPromilia_Cache
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Status               # show status
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Heal                 # check + fix once now
  powershell -ExecutionPolicy Bypass -File .\Login-Healer.ps1 -Uninstall            # remove the task

  Task name : AzurPromilia-EN-CacheJunctionHeal
  Trigger   : 20 s after the current user logs on
  Log       : heal-log.txt next to this script
#>
[CmdletBinding()]
param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Status,
    [switch]$Heal,
    [string]$TargetDir = ''
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
$TaskName = 'AzurPromilia-EN-CacheJunctionHeal'
$Log = Join-Path $PSScriptRoot 'heal-log.txt'

function Write-Log {
    param([string]$Text)
    ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Text) | Out-File -LiteralPath $Log -Append -Encoding utf8
}

function Do-Heal {
    param([string]$Dir)
    if (-not $Dir) { $Dir = Get-AzurSuggestionTarget }
    if (-not $Dir) { Write-Log 'ERROR could not determine target directory'; return $false }

    $before = @()
    $after = @()
    foreach ($p in (Get-AzurCachePaths)) {
        $n = Split-Path -Leaf $p
        $s = if (-not (Test-Path -LiteralPath $p)) { 'missing' }
             elseif (Get-AzurRedirect $p) { 'junction' }
             else { 'real-dir' }
        $before += "$n=$s"
    }

    $rows = @(Invoke-AzurJunctionMigrate -TargetDir $Dir)

    foreach ($p in (Get-AzurCachePaths)) {
        $n = Split-Path -Leaf $p
        $s = if (-not (Test-Path -LiteralPath $p)) { 'missing' }
             elseif (Get-AzurRedirect $p) { 'junction' }
             else { 'real-dir' }
        $after += "$n=$s"
    }

    $b = $before -join '; '; $a = $after -join '; '
    if ($a -match 'real-dir|missing') {
        Write-Log "FIX FAILED | before: $b | after: $a"
        return $false
    }
    $action = if ($b -eq $a) { 'no change' } else { 'repaired' }
    Write-Log "$action | before: $b | after: $a"
    return $true
}

if ($Status) {
    "Scheduled task '$TaskName':"
    $t = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($t) {
        $info = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction SilentlyContinue
        [pscustomobject]@{ State = $t.State; LastRun = $info.LastRunTime; LastResult = $info.LastTaskResult } | Format-List | Out-Host
        $t.Triggers | Select-Object -First 1 | Format-List | Out-Host
    } else { '  not installed (run -Install)' }
    "`nCurrent junction state:"
    foreach ($p in (Get-AzurCachePaths)) {
        if (-not (Test-Path -LiteralPath $p)) { "  [missing]  $p"; continue }
        if (Get-AzurRedirect $p) { "  [junction] $p -> $(@((Get-AzurRedirect $p).Target)[0])" }
        else { "  [real dir] $p" }
    }
    return
}

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        'Uninstall failed (admin rights may be needed).'
    } else {
        "Task '$TaskName' removed."
    }
    return
}

if ($Heal) {
    if (!(Do-Heal -Dir $TargetDir)) { throw "Cache repair failed. $Log" }
    'Result logged to: ' + $Log
    Get-Content -LiteralPath $Log -Tail 2 -ErrorAction SilentlyContinue
    return
}

if ($Install) {
    if (-not $TargetDir) { $TargetDir = Get-AzurSuggestionTarget }
    if (-not $TargetDir) { 'Cannot determine a target directory - use -TargetDir.'; return }

    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    }

    $scriptPath = $MyInvocation.MyCommand.Path
    $action = New-ScheduledTaskAction -Execute 'powershell.exe' `
        -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" -Heal -TargetDir "{1}"' -f $scriptPath, $TargetDir)
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
    $trigger.Delay = 'PT20S'
    $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 15)

    try {
        Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings `
            -Description 'Checks and rebuilds the Azur Promilia cache junction at logon, keeping the cache off the system drive' -ErrorAction Stop | Out-Null
        "Installed task '$TaskName': auto-check 20 s after logon, target $TargetDir"
        'Running a test now...'
        Start-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 10
        $info = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction SilentlyContinue
        "Test run result code: $($info.LastTaskResult) (0 = success)"
        Get-Content -LiteralPath $Log -Tail 1 -ErrorAction SilentlyContinue
    } catch {
        "Install failed: $($_.Exception.Message)"
    }
    return
}

'No action. Usage: -Install / -Uninstall / -Status / -Heal (see script header).'

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAM9g8CTrpo2MWB
# qQpRyevl7JWsXgqfwMxJVYXygCAxHKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCBpn0HDFi5/BMvBWvz4tbm0
# 00VciOr+R2bgTGtfImrWsTANBgkqhkiG9w0BAQEFAASCAYBFIQ2BOH4QKr/fpA6Z
# 9lCR4PBR0JUwE+Ol/5rlDrII5yyhivRn9KYNN+ZyaDSLxjIiIZY8ojjNrSP3q4La
# /zBEdqdAcu3WU8j2rzUE0oSAXy9MGUvRmu9nZPwhRafF98Nj3tWZMzpj1MO7+sjI
# rVOp7yyZc+Z3VB9HaK7LeO3dYehR6NqkWTI2EBSFP3kXSVv5iNFRmXCL6MudYJC/
# q/2XICiTNbw1rKFEI5uWFYZeNUBwGHCdB1Aoby9CXmMGW00STvrrVendfhvwtnlW
# g2803ixwk6VFB38TrFYZBqxZTUEjrn+K9ZlLQty5iphQyf/DQlmE2tyfMuJiR7KH
# 1+j/SajzAez6WGYHNkRkVtROMQe9kaISnGdWwW5M+qYtwAL+BGNo1v4GVaufy/tH
# 7btX4PaIEFkOyx1ImA8eCjpY/nfWxyDX1xnUhDG7IqkkTzJP10qfk/jnFayO8Kwp
# qS3aXH9sDsB1nbysRQfl9km4nxvJsmYNxPYxIwyJ80j32V0=
# SIG # End signature block
