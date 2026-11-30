<#
.SYNOPSIS
  Restores settings changed by Optimize-Performance.ps1 / Start-Optimized.ps1.

.DESCRIPTION
  - Restores the power plan recorded in power-scheme-state.txt (falls back to Balanced);
  - Resets any running game process priority back to Normal.

  powershell -ExecutionPolicy Bypass -File .\Restore-Performance.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
$StateFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'power-scheme-state.txt'

if (!$PSCmdlet.ShouldProcess('Windows', $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '電源プランとゲームプロセスの優先度を復元' } else { 'Restore power plan and game process priority' }))) { return }
$active = Restore-AzurPowerPlan -StateFile $StateFile
Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "電源プランを復元しました（{0}）。" } else { "Power plan restored: {0}" }) -f $active) -ForegroundColor Green

Get-Process -ErrorAction SilentlyContinue |
    Where-Object { $_.ProcessName -match '^AzurPromilia(JP)?$' } |
    ForEach-Object {
        try {
            $_.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::Normal
            Write-Host ($(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "{0}（PID {1}）の優先度を「通常」に戻しました。" } else { "{0} (PID {1}) priority reset to Normal" }) -f $_.ProcessName, $_.Id) -ForegroundColor DarkGray
        } catch { Write-Warning $_.Exception.Message }
    }

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { "完了しました。" } else { "Done." })

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAbFlfFscHtuNTa
# 9iUupxFK0gqgKuPeoIZfmmKZXuTL4aCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCCucMNRVzHTnwOktlYlsAP0
# +jyyyArP6d3WPn8HO9yHoDANBgkqhkiG9w0BAQEFAASCAYAi2IrbCyCoWwyqpPoS
# 4H6b3WiawPhNb1axnKuOtW89upI9I9MpnLKnPIqW+BNSpAmkLMvYL+iay+VnhR2Y
# WPvdtkkto0JrneGduGs9Jksl4h6FRVEWAmP7Y3spAmPYqiLHDpnAO9n9KaQaaXgh
# ly7mb3zP+yr3jfa77yTU3iDThzIS6NAIAGvw6nmvS5zrCpc7BXrw2eQ+36BgqX+2
# /tNmDZAq9WexxMnwQ6ioGXdSDiKGc6MX7lTaDzN6DNsUxb1nDTmgZ2X3rKAMNO0J
# 1TezD62uyopAGzChUAj+8VnCt0sOdHjN9HwO/RYqbDawwpeyuLz1sHjkHPNCepKd
# Q2Em5fHPAF3I1sFj1ZBt00MZr0ZxwOaSTDl0yLgA8Yhpp9RDfR3UZY69QxN65p+7
# ipfLlemnxAnzWN9h3NaN2sLZRtWpVwPvR9YBHvD7JjpLS1IMctiHY3XxeKzr6gKh
# GN/ABNS1ZaNj6dbjsDqXYisze4Mlct4HUVs40Cxd9tDLlU0=
# SIG # End signature block
