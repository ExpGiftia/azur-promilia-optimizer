# Check every shipped Get-AzurText call, including interpolated messages.
$ErrorActionPreference = 'Stop'
$tools = (Resolve-Path (Join-Path $PSScriptRoot '..\..\tools')).Path
$count = 0
foreach ($file in Get-ChildItem -LiteralPath $tools -Recurse -File | Where-Object Extension -in '.ps1','.psm1') {
    $errors = $null; $tokens = $null
    $tree = [Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
    if ($errors) { throw $errors[0] }
    $calls = $tree.FindAll({param($n)
        $n -is [Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Get-AzurText'
    },$true)
    foreach ($call in $calls) {
        $argsText = @($call.CommandElements | Select-Object -Skip 1)
        $line = "$($file.Name):$($call.Extent.StartLineNumber)"
        if ($argsText.Count -ne 3 -or !$argsText[2].Value.Trim() -or $argsText[0].Value -eq $argsText[2].Value) {
            throw "Missing Traditional Chinese text at $line"
        }
        $en = $argsText[0]; $tw = $argsText[2]
        $pattern = '\{\d+(?:[^{}]*)\}'
        $formats = @([regex]::Matches($en.Value,$pattern) | ForEach-Object Value | Sort-Object)
        $translated = @([regex]::Matches($tw.Value,$pattern) | ForEach-Object Value | Sort-Object)
        if (($formats -join '|') -ne ($translated -join '|')) { throw "Format mismatch at $line" }
        $expressions = @($en.NestedExpressions | Where-Object { $_ } | ForEach-Object { $_.Extent.Text } | Sort-Object)
        $twExpressions = @($tw.NestedExpressions | Where-Object { $_ } | ForEach-Object { $_.Extent.Text } | Sort-Object)
        if (($expressions -join '|') -ne ($twExpressions -join '|')) { throw "Interpolation mismatch at $line" }
        $count++
    }
}
if (!$count) { throw 'No messages found' }
"PASS $count localized calls, Traditional Chinese strings, format fields and substitutions"

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAkZ1ZCFrOvvCQO
# UeY/jcwH+nWMAovbjvD7YGO01HCo0aCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDYpbq2B/Lq7y7rqJwiC9Yl
# pCgvYlNvHzME2ZfFBAsCQDANBgkqhkiG9w0BAQEFAASCAYAYOr/hPd8Hh0zIhDXE
# euBac7QS0twY9kArC50pvS8ERjYxswMaFQM7O9j0Q2WO59LOE/8bw5emQcjtWctv
# HoccrRTWznkF+icbfFhS/zcnycBZa1Rixrxj6FUb3NyzGcNBnBfGZOgmMKOF638w
# aT65yEvdYc/6oH8j4C0QLyS2vuA+mlTntLHF4FgvgZnVDgFlxyPVZ3x2ER0D0/7J
# EcjxOEH+tiSufTtPN0hXC0fcqsjoVOCQVZml/3sOFYOdlNQRk7YcMPi0jm06vUt8
# 6911cyOI7izoGBHMFPA9NEQG0sICh6/WPV/PKNCDhklTN/fM6Lv8abQ39av1YvqQ
# UzZYy5CfmBUEiCt/a7R5UTxbV1AWSu+pIsBVhVQeSkwbI2hAa78hJ8nj36a7VegH
# oaTljB5CfMz+5MeAM6f2qUc3MxA3TNQO9njrWxW9g4Nj6mtIjVFtodmYNZnidi5c
# nvg/omLNWSi7+wvGV/iwAv85go9cYwVwJxHbiYHy+JG7g0M=
# SIG # End signature block
