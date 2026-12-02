[CmdletBinding(SupportsShouldProcess)]
param([switch]$ConfirmReset)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -ErrorAction Stop

$links = @(Get-AzurRestoreLinks @(Get-AzurCachePaths))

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
if (!$ConfirmReset -and (Read-Host (Get-AzurText 'Type YES to continue' '復元するには、半角で YES と入力してください' '請輸入半形 YES 繼續')) -cne 'YES') { return }

Invoke-AzurCacheLocked {
    if (@(Get-RunningGameProcesses).Count) {
        throw $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームとランチャーを終了してから、もう一度実行してください。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '請先關閉遊戲和啟動器，再還原快取位置。' } else { 'Close Azur Promilia and its launchers before restoring cache paths.' }) })
    }

    $currentLinks = @(Get-AzurRestoreLinks @(Get-AzurCachePaths))
    $currentTasks = @(Get-ScheduledTask | Where-Object { $_.TaskPath -eq '\' -and $_.TaskName -in $taskNames })
    # If a task or link changed after the preview, show the new plan before writing.
    $before = @(@($links | ForEach-Object { "$($_.FullName)|$($_.Target)" }) + @($tasks | ForEach-Object TaskName) | Sort-Object)
    $now = @(@($currentLinks | ForEach-Object { "$($_.FullName)|$($_.Target)" }) + @($currentTasks | ForEach-Object TaskName) | Sort-Object)
    if (($before -join [char]0) -ne ($now -join [char]0)) { throw (Get-AzurText 'Restore plan changed. Run the preview again.' '復元の対象が変わりました。もう一度プレビューをご確認ください。' '還原項目已變更，請重新預覽。') }
    $undo = [Collections.Generic.Stack[object]]::new()
    try {
        foreach ($task in $currentTasks) {
            if ($task.State -eq 'Running') { throw (Get-AzurText "Task is running: $($task.TaskName)" "実行中のタスクがあります：$($task.TaskName)" "排程工作仍在執行：$($task.TaskName)") }
            $xml = Export-ScheduledTask -TaskName $task.TaskName -TaskPath $task.TaskPath -ErrorAction Stop
            Unregister-ScheduledTask -InputObject $task -Confirm:$false -ErrorAction Stop
            $undo.Push(@('task',$task.TaskName,$xml))
        }
        foreach ($link in $currentLinks) {
            $dest = @($link.Target)[0]
            [IO.Directory]::Delete($link.FullName,$false)
            $undo.Push(@('junction',$link.FullName,$dest))
        }
    } catch {
        while ($undo.Count) {
            $op = $undo.Pop()
            try {
                if ($op[0] -eq 'task') {
                    Register-ScheduledTask -TaskName $op[1] -TaskPath '\' -Xml $op[2] -ErrorAction Stop | Out-Null
                } else {
                    New-Item -ItemType Junction -Path $op[1] -Target $op[2] -ErrorAction Stop | Out-Null
                }
            } catch { Write-Warning (Get-AzurText "Restore rollback $($op[1]): $_" "元に戻せなかった項目があります（$($op[1])）：$_" "撤銷還原操作時發生錯誤（$($op[1])）：$_") }
        }
        throw
    }
}

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '次回のゲーム起動時に、%TEMP% にキャッシュが作成されます。' } else { $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'zh-TW') { '下次啟動遊戲時，會在 %TEMP% 重新建立快取。' } else { 'The game will recreate its cache under %TEMP% on the next launch.' }) })

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBAFnPMiyLSZi8T
# 5I9JMOIfVOS89pnsOYEChxpbLBTeNKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCCO9sn7DFDjzsqciNDW5DPX
# vSNSIpx+JDyCJu/zV/D8njANBgkqhkiG9w0BAQEFAASCAYDHlLlaApyOLZDQFai2
# I0ajtrWmWnis+n75uDNC55sMAEic3zWIkmM+CGt5DWNnvUCxwJQ8fGffI5nXIj1m
# Ul6i3loCwrvMZmzLC4AE8570nf+pyXI6hlGzWPh8K6ILys+77PnpPbxM5csiq+0+
# 7OG8MmT1gOzrp29yINzgdbRs266PrOvPyWSdALqTInO7KgmV2/CFyneg9y9nTiS9
# 4UlP1RDjqAIQ2dM1cmvtzBRC91Q/cYSuvXThVHQvYHUCzTqwIYxJZe8W+/ac41BO
# BmGlKjB+Rj1sCBDBeefmo0lia2MCmlyVTOo4ev1DD75YjdTsttmJM2VOkPClUbCG
# Bbn7uZ7Y1WNPpjHgI+gKpKAUyq6dKLqV4pdvWpYcPbPOlOQSw39eT7PSss2qXwv/
# VAoFqe7m38ANWegg5sh6k2lF00PRWGNRWQRE1fta1Scv7bStcAT/ac1qBMmeLWLN
# +KSd6L2NDzFlxRT1VbUP7J9k8PynWNMwfdnubUz237VSCvE=
# SIG # End signature block
