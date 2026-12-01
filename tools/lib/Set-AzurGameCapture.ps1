$path = 'Software\Microsoft\Windows\CurrentVersion\GameDVR'
$name = 'AppCaptureEnabled'
try {
    $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($path)
    try { $key.SetValue($name, 0, [Microsoft.Win32.RegistryValueKind]::DWord) }
    finally { if ($key) { $key.Dispose() } }
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($path)
    try {
        if (-not $key -or $key.GetValueKind($name) -ne [Microsoft.Win32.RegistryValueKind]::DWord -or $key.GetValue($name) -ne 0) {
            throw 'AppCaptureEnabled read-back did not match DWORD 0.'
        }
    } finally { if ($key) { $key.Dispose() } }
    $message = switch ($env:AZUR_OPTIMIZER_LANGUAGE) {
        'ja-JP' { '現在のユーザーの Game DVR 設定を確認しました（AppCaptureEnabled = 0）。' }
        'zh-TW' { '已確認目前使用者的 Game DVR 擷取設定為 AppCaptureEnabled = 0。' }
        default { 'Verified current user Game DVR setting: AppCaptureEnabled = 0.' }
    }
    Write-Host $message -ForegroundColor Green
} catch {
    $message = switch ($env:AZUR_OPTIMIZER_LANGUAGE) {
        'ja-JP' { 'Game DVR 設定を確認できませんでした' }
        'zh-TW' { '無法確認 Game DVR 擷取設定' }
        default { 'Could not verify Game DVR setting' }
    }
    Write-Warning ("{0}: {1}" -f $message, $_.Exception.Message)
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCCNUAta12iIU/Rb
# qz9RlG6JIPd58tO75tJEFuFtsrsyuaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCBsbXBeFFbvGzdKyjTwf7CH
# UGY6kwBfu0Ym+K4PWMVZ+jANBgkqhkiG9w0BAQEFAASCAYA4+gJitBc8Ws/hAs3u
# uCGejfa3bVQGhAkohlj2IRq/32xtD43D4gqlG5hjqDLzf1sX4QmntqHSH3uTR2NQ
# X6roy4zQrHCwEq4aaJsTvhRN2KNO23P7b++OJKYHl9heO6acC351VDNBBh7RfKeP
# yIPiz9DHazdsh/uLgsmGYvWZXaA8A/CjmNctXWMANrfWyQoKLHGggdS3J+llj8wk
# 3mX+W4yI7jLjmc3wqvt8wsBWg1kEQ07ncm7mwgvqkf5nchyk25TqXe1ImpUcthw7
# SGWiGPp+akr2O3DNqKjnjlThTz95UhQ/Jf43dKyiJVL3GyRy4SGRO8jRfVjh+jXd
# q8gS+dNBxzp5warN6fKBsc1O2t8HNr6DxmL3aHOPcL1T94LoC+Dwms4MolKjoVTP
# afZclrdDd05Jw2mZvFmuKocKoIhv76FURW2QWpyawVXVjKeexAvej/zOIEW3MIur
# fsCkjk3XBXG99bdmEIrzv26wjRFt5+Ouc/rJRqfezglE9UE=
# SIG # End signature block
