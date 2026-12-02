function Get-AzurText([string]$English, [string]$Japanese, [string]$TraditionalChinese) {
    if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { return $Japanese }
    if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW' -and $TraditionalChinese) { return $TraditionalChinese }
    return $English
}

function Read-AzurMenuNumber([string]$Prompt) {
    $answer = Read-Host $Prompt
    if ($null -ne $answer -and $env:AZUR_OPTIMIZER_LANGUAGE -in 'ja-JP','zh-TW') {
        # Only an actual empty Enter selects a default action.
        if ($answer.Length -and !$answer.Trim().Length) { return $answer }
        return $answer.Trim().Normalize([Text.NormalizationForm]::FormKC)
    }
    return $answer
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCCwPA/mMjK52UqY
# vNfiARGwraG7HePwlSe/mc9TEToFQaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCA/uZxwOi0+wc9q192DqKgH
# /sVmY4PMyEZchsb68fE6sjANBgkqhkiG9w0BAQEFAASCAYDwkP+6pcT56i9AHSJc
# JPsRMbJvL0wR6Qo0EWpmHAokLQOyXOSdNc2WzDlbdnHAYma2bbCVTEdZrWzDoz4v
# xuJPY6nk8iIUc8OrRQvOvDvJjJfKwvqg3MQ4LgdZt+GezlDTfvq0WcT4kZ8cmxb8
# wJHE6Ifj1ouCHJWYjkZow2LY7CBkLRNEdl18Ud8RNVuTSRzMIfEQhtf7h5Goa4Yw
# i2hmA/kyRH8PpP54tk8dd+d/9xK4iQmZor+SmJLycigSQMP/+OJtRIyHrki0otaa
# MFz7HjbWr/4HJGYHdujNFYjGdYE/KvpaNeeH5Z37FMcVIm+V4dp2zDAh8xhp/+O9
# t4A/wrpUobkUW5Zvyk+po64GIyUQLDdxuSW21a4hywIJZlT8SVk4URh6X0bBGRZ3
# uppqfymXyjPt13ehqyS/5zKBl6LT8ySB9n/sv2dZZahYOLAyKLGmrpELQMZhCt2c
# iqEF8Ye78JF3JYe/k9lxAASaM91mD3m9Z3P2H8PikWxZ5v4=
# SIG # End signature block
