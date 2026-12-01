$traditionalChinese = $env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW'
$japanese = $env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP'
$labels = @('ゲームの起動・最適化','キャッシュ書き込みの監視','キャッシュの削除','ログオン時の自動修復','キャッシュの移行','パフォーマンスの最適化','パフォーマンス診断','設定の復元','Windows の設定')
$traditionalLabels = @('啟動遊戲與效能最佳化','監控快取寫入量','清理快取','登入時自動修復','移轉快取','效能最佳化','效能診斷','還原設定','Windows 系統設定')
$tools = @('Start-Optimized', 'Cache-Monitor', 'Clean-Cache', 'Login-Healer', 'Move-Cache-to-Other-Drive', 'Optimize-Performance', 'Performance-Diagnostics', 'Restore-Performance', 'System-Setup')

function Start-Tool($name, $options) {
    $file = Join-Path $PSScriptRoot ($name + '.ps1')
    & "$PSHOME\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $file @options
}

if ($args.Count) {
    $name = $tools[0]
    $options = @($args)
    if ($args[0] -in $tools) {
        $name = $args[0]
        $options = @($args | Select-Object -Skip 1)
    } elseif ($args[0] -notlike '-*') {
        Write-Error "Unknown tool: $($args[0])"
        exit 2
    }
    Start-Tool $name $options
    exit $LASTEXITCODE
}

while ($true) {
    for ($i = 0; $i -lt $tools.Count; $i++) {
        $label = if ($traditionalChinese) { $traditionalLabels[$i] } elseif ($japanese) { $labels[$i] } else { $tools[$i] }
        Write-Host ("[{0}] {1}" -f ($i + 1), $label)
    }
    Write-Host $(if ($traditionalChinese) { '[0] 離開' } elseif ($japanese) { '[0] 終了' } else { '[0] Exit' })
    $pick = Read-Host $(if ($traditionalChinese) { '請輸入選項編號' } elseif ($japanese) { '番号を入力してください' } else { 'Select a number' })
    if ($null -ne $pick -and $traditionalChinese) { $pick = $pick.Trim().Normalize([Text.NormalizationForm]::FormKC) }
    if ($null -eq $pick -or $pick -eq '0') { return }
    $index = 0
    if (![int]::TryParse($pick,[ref]$index) -or $index -lt 1 -or $index -gt $tools.Count) {
        if ($traditionalChinese) { Write-Warning '選項無效，請重新輸入。' }
        continue
    }
    $name = $tools[$index - 1]
    $options = @()
    if (($traditionalChinese -or $japanese) -and $name -eq 'Restore-Performance') {
        & (Join-Path $PSScriptRoot 'Restore-Menu.ps1')
        continue
    }
    if ($name -eq 'Login-Healer') {
        Write-Host $(if ($traditionalChinese) { '[1] 查看狀態  [2] 安裝  [3] 立即修復  [4] 解除安裝  [0] 返回' } elseif ($japanese) { '[1] 状態の確認  [2] 登録  [3] 今すぐ修復  [4] 登録の解除  [0] 戻る' } else { '[1] Status  [2] Install  [3] Repair now  [4] Uninstall  [0] Back' })
        $pick = Read-Host $(if ($traditionalChinese) { '請輸入選項編號' } elseif ($japanese) { '番号を入力してください' } else { 'Select a number' })
        if ($null -ne $pick -and $traditionalChinese) { $pick = $pick.Trim().Normalize([Text.NormalizationForm]::FormKC) }
        if ($pick -notmatch '^[1-4]$') { continue }
        $options = @(@('-Status','-Install','-Heal','-Uninstall')[[int]$pick - 1])
    }
    Start-Tool $name $options
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAzWFjjSoMeQ7sN
# xwWksAIsMuok8eF/GgYGkWx64hAZ3qCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDCk3PX2ozrgrl86KXRJez7
# o7imNW9A72TWcWX4jLzK4zANBgkqhkiG9w0BAQEFAASCAYAj8yFXfl7FzW7eHRwH
# iBdryh+wnqerSvLxIaLVvrxxi8HkB5GFPcXAtLtKEp7S1dwxx25sg02aIOpK1zg5
# /tsZWyoywZLQJv7c3fArgG1Wk0GlEobZIOXgi2rEyNvX0t+pF64x8a2jpmMoyhuz
# Ak6/F3g7BQIaeUASrzJMxkQHey3aEo3Q0RwYsI6p49ByJkDsdiTuN7dTpkSXGdgl
# JmxqN0T1nid2/LwNqTsMTSabr5OCqAPX0ZN7oVTJ/QwUYDpyMP/ttuOUc1bMCH/I
# k2uKPCDcX8sQXr7WjPlKVpngPMYnXiMZ2FlbLc/jh94kYqdHW7B2VwZTdxG51wyk
# V6g1YCRnTnpxfIKrVqqhsIrc0OLXl1t+osxP0c7d5LEsp9x+w3DcK070w6tpG9TA
# XVYjWgMTOZwzqmX4PvuK6MiQINfpcJe3YTFe9trJ6qYXXxex1GvBFYNNyqhPqRFh
# DJIoKnlGP+7/+zKsGesI0cgIGpR52vXKTRvKPfV/k4fMpAw=
# SIG # End signature block
