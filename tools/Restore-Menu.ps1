[CmdletBinding()]
param([ValidateSet(0, 1, 2, 3)][int]$Mode, [switch]$WhatIf)

. (Join-Path $PSScriptRoot 'lib\Azur-Language.ps1')

$ErrorActionPreference = 'Stop'
function Invoke-RestoreMode {
    param([int]$Mode)

    if ($Mode -in 1, 3) {
        $restoreCache = Join-Path $PSScriptRoot 'Restore-Cache-to-System-Drive.ps1'
        & $restoreCache -WhatIf
        if (!$WhatIf) {
            if ((Read-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '復元するには半角で YES と入力してください。中止する場合は Enter キーを押してください' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請輸入半形 YES 確認還原，或按 Enter 取消' } else { 'Type YES to confirm the selected restore operation' }) })) -cne 'YES') { return }
            & $restoreCache -ConfirmReset
        }
    }

    if ($Mode -in 1, 2) {
        $options = @{ WhatIf = $WhatIf }

        & (Join-Path $PSScriptRoot 'Restore-Performance.ps1') @options
    }
}

if ($PSBoundParameters.ContainsKey('Mode')) {
    if ($Mode -ne 0) { Invoke-RestoreMode -Mode $Mode }
    return
}

while ($true) {
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[1] すべて復元する（既定）' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '[1] 全部還原（預設）' } else { '[1] Restore everything (default)' }) })
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[2] パフォーマンス設定のみ復元する' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '[2] 僅還原效能設定' } else { '[2] Restore performance only' }) })
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[3] キャッシュの保存先のみ復元する' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '[3] 僅還原快取位置' } else { '[3] Restore cache location only' }) })
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[0] 終了' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '[0] 離開還原選單' } else { '[0] Exit' }) })
    $choice = Read-AzurMenuNumber $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '番号を入力してください。Enter キーのみで、すべて復元します' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請輸入選項編號，直接按 Enter 會選擇全部還原' } else { 'Enter a number, or press Enter for everything' }) })
    if ($null -eq $choice) { return }
    if ($choice -eq '') { $choice = '1' }
    if ($choice -notmatch '^[0-3]$') { Write-Warning $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '選択できる番号を入力してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '選項無效，請重新輸入。' } else { 'Invalid selection. Please try again.' }) }); continue }
    $Mode = [int]$choice
    if ($Mode -eq 0) { return }
    try {
        Invoke-RestoreMode -Mode $Mode
    } catch {
        Write-Warning $_.Exception.Message
    }
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCCa+zpzaISo9DvJ
# vdBUsROfeQSDeAOM0cdFRKqwD1P5VaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCA2NPRu+5zZFmKUxpOQfdLe
# NePvEamKzZAtzrKoalKJTjANBgkqhkiG9w0BAQEFAASCAYDQ8lN1zhwN3KW8bS3l
# d5HyOD1ia8VivvQSRgYYpf6Cl0ooDfJk1hhpCKP3EcvhArCUrKkvLg4ngllKPjzl
# lmLeZ6pbvlmnGbNkJAYkT66fIlvZnR3oXDww7An/1E8F9Pw/aYF5m4WwjXh3hi6p
# /pBTNGml5pOI7N7aIvCVeYYa0R50fo95WmVawnEfeNIIws8vB2NLpaqCul8LLfjj
# FOMGkd0ea3jcsc+cH5Qhlw7e2YHK6yfnFtRJu+I3cgkiVzyj1SbTxXNzlavvcG1Y
# hk7odmSe9vEtiaaaOm3qebvsm1h6HgLjVVoyENwvC00yQFtYRgQmO95ekdYOaRCX
# Nj3r+MNhkfZZaxCZcB5zxIbUh5t/MV9lJVgCkZNTfKqUy6yIXCCxclyp6BZUuwL4
# 0TORI4fZLV5xIS5W0cfF+vWQtX8cc6P6mFJYlOq3P4dYvikmOtLlWmRJK37J+2Md
# 9/7pN0aT6KtGA74v7lOTgwmgQBsmOEy+NxFe4slSGKyaAnk=
# SIG # End signature block
