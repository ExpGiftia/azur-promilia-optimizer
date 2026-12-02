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
      contents are cleared and the junction is kept;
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

Write-Host (Get-AzurText '===== Azur Promilia (JP / KR / TW) - Cache Cleaner =====' '===== アズールプロミリア（日本・韓国・台湾版）キャッシュの削除 =====' '===== 藍色星原：旅謠（日服／韓服／台服）快取清理 =====') -ForegroundColor Cyan

# ---------- Detect client (display only) ----------
$clients = @(Get-AzurClients)
if ($clients.Count -gt 0) {
    Write-Host (Get-AzurText "`nDetected game client:" "`n検出したゲームクライアント：" "`n偵測到的遊戲用戶端：") -ForegroundColor Cyan
    foreach ($c in $clients) {
        Write-Host ("  [{0}] {1}" -f $c.Label, $c.InstallDir)
        if ($c.ExePath)      { Write-Host ((Get-AzurText '       game:    {0}' '       ゲーム：{0}' '       遊戲：{0}') -f $c.ExePath) }
        if ($c.LauncherPath) { Write-Host ((Get-AzurText '       launcher:{0}' '       ランチャー：{0}' '       啟動器：{0}') -f $c.LauncherPath) }
    }
} else {
    Write-Host (Get-AzurText "`nClient not detected in registry/common locations (cleaning is unaffected - it only targets the %TEMP% cache dir)." "`nクライアントは見つかりませんでした。%TEMP% 内の対象キャッシュは引き続き確認できます。" "`n在登錄檔和常見安裝位置找不到用戶端。仍可清理 %TEMP% 下的遊戲快取。") -ForegroundColor DarkYellow
}

# ---------- Running check ----------
$running = @(Get-RunningGameProcesses)
if ($running.Count -gt 0) {
    $running | Select-Object -First 3 Id, ProcessName, Path | Format-Table -AutoSize | Out-Host
    if (-not $Force -and -not $DryRun) {
        Write-Host (Get-AzurText 'Game/launcher is still running. Exit the game first (or use -Force).' 'ゲームとランチャーを終了してください。強制的に続行する場合は -Force を指定します。' '遊戲或啟動器仍在執行。請先關閉，或使用 -Force 強制清理。') -ForegroundColor Red
        exit 1
    }
    if (-not $Force) {
        Write-Host (Get-AzurText 'Game is running - preview only, nothing will be deleted.' 'ゲームを検出しました。プレビューではファイルは削除されません。' '遊戲仍在執行。目前只會預覽，檔案會保留。') -ForegroundColor Yellow
    } else {
        Write-Host (Get-AzurText 'Game is running and -Force was given, attempting cleanup anyway...' '-Force が指定されたため、ゲームの起動中にキャッシュの削除を試みます。' '遊戲仍在執行，已指定 -Force，將嘗試清理快取。') -ForegroundColor Yellow
    }
}

# ---------- Clean ----------
Write-Host (Get-AzurText "`nCache directory (auto-detected):" "`n検出したキャッシュの保存先：" "`n自動偵測到的快取資料夾：") -ForegroundColor Cyan
$rows = @(Invoke-AzurCacheCleanup -DryRun:$DryRun -Force:$Force)
$total = $rows | Where-Object { $_.Path -eq '(total)' } | Select-Object -First 1

foreach ($r in $rows) {
    if ($r.Path -eq '(total)') { continue }
    $mb = [math]::Round($r.Bytes / 1MB, 1)
    if (-not $r.Exists) {
        Write-Host ((Get-AzurText '  [skip] {0} (does not exist)' '  [対象なし] {0}' '  [略過] {0}（資料夾不存在）') -f $r.Path) -ForegroundColor DarkGray
    } else {
        $color = if ($r.Action -like '*junction kept*') { 'Green' } else { 'Yellow' }
        Write-Host ((Get-AzurText '  [{0}] {1} -> {2} files / {3} MB' '  [{0}] {1} → {2} ファイル / {3} MB' '  [{0}] {1}：{2} 個檔案／{3} MB') -f $r.Action, $r.Path, $r.Files, $mb) -ForegroundColor $color
    }
}

Write-Host ""
if ($DryRun) {
    Write-Host ((Get-AzurText 'Preview total: {0} files / {1:N1} MB (nothing deleted)' '削除対象：{0} ファイル / {1:N1} MB（プレビューのみ）' '預覽結果：共 {0} 個檔案／{1:N1} MB，未刪除任何檔案。') -f $total.Files, ($total.Bytes / 1MB)) -ForegroundColor Yellow
} else {
    Write-Host ((Get-AzurText 'Cleanup finished: {0} files / {1:N1} MB processed.' '削除が完了しました：{0} ファイル / {1:N1} MB' '清理完成，共處理 {0} 個檔案／{1:N1} MB。') -f $total.Files, ($total.Bytes / 1MB)) -ForegroundColor Green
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
    if ($ps) { Write-Host ((Get-AzurText '{0} drive free space: {1:N1} GB' '{0} ドライブの空き容量：{1:N1} GB' '{0} 磁碟機的可用空間：{1:N1} GB') -f $d, ($ps.Free / 1GB)) -ForegroundColor DarkGray }
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCCssy3kfoQ+PbUo
# uKk7ELy3ov82Oe/uIMWl88+CNZcTBaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCBEhAnk8udEPWHZ5Vw3cpxo
# gR6auMSt5tys78KVgMBzyTANBgkqhkiG9w0BAQEFAASCAYB5PsF4MP2Qfly0jr5g
# cCzfMSITIRCiV/KNBBWdmmS3Z92Wi/v4AoEreloJ5tcbZAsnVbR+37UBiiuY1WRw
# cwH7auc7SfvLlObP1Osg41rlTIPSc7kEQNPOUWHbpt9dhFhL69g9fM6wsOQKl2qn
# n71Pj5jIteWPT8z239DNlcoUIbKffEavxXWDKnt/vFFwCwO+zaolfCuLfSAfzjWh
# QUBRPlsWia2+ijPA/4TFjV2r84TD12RnpVh5X8wWwISHxnar8m9tQVBjGCvyvR/9
# trdVdhpUj4Ekg+HBNufsarwkgaghQPoB5wAQLVk8TqB8zs5IdwZ4NN6p2gKtUeNZ
# aKxSpQwwI5pc7H5rAzHvhfC+TbTwIVCsXHp8Hbt1o29rNYvEmsO5FEq0v41w+xSc
# PSzLiOnp8ieFUFB0bFmZc51fD4/qWrxpdXZT8opzginNj0PiCNtMBW7MxKO1LD6w
# LUNVXkB/JJf3ONKPOoSnXO4rPLHhKD6TtVkxOhwQeq5P9qY=
# SIG # End signature block
