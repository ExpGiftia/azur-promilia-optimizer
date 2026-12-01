[CmdletBinding(SupportsShouldProcess)]
param([switch]$ConfirmReset)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -ErrorAction Stop

$links = @(Get-AzurCachePaths | ForEach-Object {
    Get-Item -LiteralPath $_ -Force -ErrorAction SilentlyContinue
} | Where-Object { $_.LinkType -eq 'Junction' })

$taskNames = @('AzurPromilia-CacheJunctionHeal', 'AzurPromilia-CN-CacheJunctionHeal', 'AzurPromilia-EN-CacheJunctionHeal')
$tasks = @(Get-ScheduledTask | Where-Object { $_.TaskPath -eq '\' -and $_.TaskName -in $taskNames })

if (!$links.Count -and !$tasks.Count) {
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'キャッシュのジャンクションとログオン時の自動修復タスクは見つかりませんでした。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '找不到快取目錄聯結或登入自動修復工作。' } else { 'No cache junctions or logon repair tasks found.' }) })
    return
}

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '削除するキャッシュのジャンクション' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '即將移除的快取目錄聯結：' } else { 'Cache junctions to remove:' }) })
$links | ForEach-Object { Write-Host "  $($_.FullName)" }
Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '解除するログオン時の自動修復タスク' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '即將移除的登入自動修復工作：' } else { 'Logon repair tasks to remove:' }) })
$tasks | ForEach-Object { Write-Host "  $($_.TaskName)" }
Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '移行先ドライブのファイルはそのまま残ります。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '移轉目的地上的既有檔案會保留。' } else { 'Existing files on the destination drive will be kept.' }) })
if (!$PSCmdlet.ShouldProcess('Azur Promilia', $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'キャッシュの保存先を復元' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '還原快取位置' } else { 'Restore local cache paths' }) }))) { return }
if (!$ConfirmReset -and (Read-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請輸入半形 YES 繼續' } else { 'Type YES to continue' })) -cne 'YES') { return }

if (@(Get-RunningGameProcesses).Count) {
    throw $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームとランチャーを終了してから、もう一度実行してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請先關閉遊戲和啟動器，再還原快取位置。' } else { 'Close Azur Promilia and its launchers before restoring cache paths.' }) })
}

foreach ($task in $tasks) {
    Disable-ScheduledTask -InputObject $task | Out-Null
    if ($task.State -eq 'Running') { Stop-ScheduledTask -InputObject $task }
    Unregister-ScheduledTask -InputObject $task -Confirm:$false
}

foreach ($link in $links) {
    $current = Get-Item -LiteralPath $link.FullName -Force
    if ($current.LinkType -ne 'Junction') {
        throw "Expected a junction at $($link.FullName)."
    }
    [IO.Directory]::Delete($current.FullName, $false)
    Write-Host "Removed junction: $($current.FullName)"
}

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '次回のゲーム起動時に、%TEMP% にキャッシュが作成されます。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '下次啟動遊戲時，會在 %TEMP% 重新建立快取。' } else { 'The game will recreate its cache under %TEMP% on the next launch.' }) })

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCB32IQf4ITPbtRv
# 85y7aAM7pVSDFLefsBQ/SCH+ixg9tKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCAb+rSCE5V/s7B7lti4zY6W
# LwEc6EwkLBIYdZOIeKPZPDANBgkqhkiG9w0BAQEFAASCAYDRyeSoWoo3I72naSjG
# v0s8vXL86u+N/OXa9DIyPrt6PUNCeqY6B9wLkzEKzXdLC8zq7wPjVo/iPt2NYo/k
# feBQla9FnRF75kurDau4Qelg4OvoFbqIVLVBYQ98u9hwHDJ/CAy00TJS1TkaJy2J
# gYJjQx5PEvCJWyAXPRQVkcHQq/tVeO5yCRTdfTrOqzoJHDTHzZrw6rB4TKKN2lP8
# GLDUkyv70Oz1SoaReBA+Tz7qQlm6ggrlUi8CGTDzFEIqHMv0pOYyLXyk2m9vx8C0
# fsxLrWjr0SIs77ZduYsThksV2Qa0iyHI1KMDZSSni3rQRnYyP5wwOkSPIgRsQGzg
# blEpqWiNNErUYs+uMwgUoiGEPgkN1nUo986zyDmuzEmtwQwuNO7S2gktSuBHVFqF
# KWle6liIJOe4ujsmg4mjphrXKu8TWPy6O3x75jmJZGNHY0kdmvGl+REpH05qO7Yk
# o7X8NEsl+/nnUqL3gtwAkzsq2B/ZP2zNyaXN077Rd5QXb5M=
# SIG # End signature block
