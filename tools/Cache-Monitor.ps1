<#
.SYNOPSIS
  Cache write monitor for Azur Promilia: measures how many MB each session writes.

.DESCRIPTION
  Scans the auto-detected cache directory (%TEMP%\YostarJP) every N seconds and logs
  file count / total size / new files, to the console and a CSV.
  Start it before launching the game to see how much gets written per session.
  If the cache dir is a junction (moved to another drive), the real files behind it are counted.

  powershell -ExecutionPolicy Bypass -File .\Cache-Monitor.ps1 -DurationMinutes 30

  -DurationMinutes  how long to monitor (default 15)
  -IntervalSeconds  sampling interval in seconds (default 5)
  -OutCsv           output CSV (default: cache-write-log.csv next to this script)
#>
[CmdletBinding()]
param(
    [int]$DurationMinutes = 15,
    [int]$IntervalSeconds = 5,
    [string]$OutCsv = ''
)

$ErrorActionPreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -Force
if (-not $OutCsv) { $OutCsv = Join-Path $PSScriptRoot 'cache-write-log.csv' }

$roots = @(Get-AzurCachePaths) | Where-Object { Test-Path -LiteralPath $_ }

function Get-DirStats {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        return [pscustomobject]@{ Exists = $false; Count = 0; Bytes = [long]0; Newest = $null }
    }
    $files = @(Get-AzurShaderFiles $Path)
    [pscustomobject]@{
        Exists = $true
        Count  = $files.Count
        Bytes  = [long](($files | Measure-Object -Property Length -Sum).Sum)
        Newest = if ($files) { ($files | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } else { $null }
    }
}

function Format-MB([long]$Bytes) { '{0:N1} MB' -f ($Bytes / 1MB) }

$start = Get-Date
$end = $start.AddMinutes($DurationMinutes)
$baseline = @{}
$seen = @{}
$rows = New-Object System.Collections.Generic.List[object]

Write-Host (Get-AzurText "Monitoring started: $($start.ToString('HH:mm:ss')), $DurationMinutes min, every $IntervalSeconds s." "$($start.ToString('HH:mm:ss')) に監視を開始しました。$DurationMinutes 分間、$IntervalSeconds 秒ごとに記録します。" "開始監控：$($start.ToString('HH:mm:ss'))，共 $DurationMinutes 分鐘，每 $IntervalSeconds 秒記錄一次。") -ForegroundColor Yellow
Write-Host (Get-AzurText "Launch the game now to observe the write volume. Ctrl+C to stop early.`n" "ゲームを起動するとキャッシュの書き込み量を確認できます。途中で終了するには Ctrl+C を押してください。`n" "現在可以啟動遊戲，觀察快取寫入量。按 Ctrl+C 可提前結束。`n")

foreach ($p in $roots) {
    $key = $p.Substring($env:TEMP.TrimEnd('\').Length+1)
    $baseline[$key] = Get-DirStats $p
    $seen[$key] = @{}
    Get-AzurShaderFiles $p |
        ForEach-Object { $seen[$key][$_.FullName] = $true }
    if (Test-IsJunction $p) {
        Write-Host ((Get-AzurText '[{0}] {1} -> {2} (junction) {3} files, {4}' '[{0}] {1} → {2}（ジャンクション）{3} ファイル / {4}' '[{0}] {1} → {2}（目錄連接點），共 {3} 個檔案，{4}') -f $key, $p, (Get-JunctionTarget $p), $baseline[$key].Count, (Format-MB $baseline[$key].Bytes)) -ForegroundColor Cyan
    } else {
        Write-Host ((Get-AzurText '[{0}] {1} : {2} files, {3}' '[{0}] {1}：{2} ファイル / {3}' '[{0}] {1}：{2} 個檔案，{3}') -f $key, $p, $baseline[$key].Count, (Format-MB $baseline[$key].Bytes)) -ForegroundColor Cyan
    }
}

while ((Get-Date) -lt $end) {
    Start-Sleep -Seconds $IntervalSeconds
    foreach ($p in $roots) {
        $key = $p.Substring($env:TEMP.TrimEnd('\').Length+1)
        $s = Get-DirStats $p
        if (-not $s.Exists) { continue }

        $new = @(Get-AzurShaderFiles $p |
                 Where-Object { -not $seen[$key].ContainsKey($_.FullName) })
        foreach ($n in $new) { $seen[$key][$n.FullName] = $true }

        $row = [pscustomobject]@{
            Time            = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
            Dir             = $key
            Path            = $p
            FileCount       = $s.Count
            TotalMB         = [math]::Round($s.Bytes / 1MB, 2)
            NewFiles        = $new.Count
            NewMB           = if ($new.Count) { [math]::Round((($new | Measure-Object -Property Length -Sum).Sum) / 1MB, 2) } else { 0 }
            DeltaFromStartMB = [math]::Round(($s.Bytes - $baseline[$key].Bytes) / 1MB, 2)
        }
        $rows.Add($row) | Out-Null

        if ($new.Count -gt 0) {
            Write-Host ((Get-AzurText '{0}  [{1}] {2} files / {3} MB, new {4} / {5} MB' '{0}  [{1}] {2} ファイル / {3} MB、新規 {4} ファイル / {5} MB' '{0}  [{1}] 共 {2} 個檔案／{3} MB，新增 {4} 個／{5} MB') -f `
                $row.Time, $key, $row.FileCount, $row.TotalMB, $row.NewFiles, $row.NewMB) -ForegroundColor Green
            $new | Sort-Object Length -Descending | Select-Object -First 3 |
                ForEach-Object { Write-Host ("        + {0}  {1:N2} MB" -f $_.Name, ($_.Length / 1MB)) -ForegroundColor DarkGray }
        }
    }
}

if ($rows.Count -gt 0) {
    $rows | Export-Csv -LiteralPath $OutCsv -NoTypeInformation -Encoding UTF8
    Write-Host (Get-AzurText "`nDetails saved to: $OutCsv" "`n記録の保存先：$OutCsv" "`n詳細記錄已儲存至 $OutCsv") -ForegroundColor Cyan
}

Write-Host (Get-AzurText "`n===== Summary =====" "`n===== 集計結果 =====" "`n===== 監控摘要 =====") -ForegroundColor Yellow
foreach ($p in $roots) {
    $key = $p.Substring($env:TEMP.TrimEnd('\').Length+1)
    $s = Get-DirStats $p
    $d = $s.Bytes - $baseline[$key].Bytes
    Write-Host ((Get-AzurText '[{0}] start {1} -> end {2}, new writes {3}, currently {4} files' '[{0}] 開始時 {1} → 終了時 {2}、増減 {3}、現在 {4} ファイル' '[{0}] 開始時 {1}，結束時 {2}，新增寫入量 {3}，目前有 {4} 個檔案') -f `
        $key, (Format-MB $baseline[$key].Bytes), (Format-MB $s.Bytes), (Format-MB $d), $s.Count)
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCByNbE6bEflCZtr
# 5sZSfDv1xcVfK6+nipRUspi/7YyNlaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCAAKbu2ls3daEm6Z9yFQHJa
# HLeOXvVwhEbjGs/FVV1X2TANBgkqhkiG9w0BAQEFAASCAYC4UNwnKHHF2X7UU1Lf
# 3sjPJQg1d8Aseel0lPZ8+TodfJSbifpNW8fFJWESynZltXUnnOx/oikiRy5P2+Qb
# TYO22S7l3PpVksyMNIVC/Eo8mtlmLMY2agKefB/maq30ajxKKRBo9I2ifcahxuRY
# mq5GB0bW5YBGMvy+p6Ni8CB17uNHXjc+TSbgIkf1IwmbiluVR0O/7RPksTy2yYxi
# qdTYXPEP3r18ZfcCWxTGNZe3kgMfHtgTc69efmHbaQcmUxvtM8XMfPfm4RCK7zgP
# W2STLN2fASDcXJFDh2CFOPPb0f1Yxl46OuFpNiy3hrzIC6tD4hdcpMWfLAdGu308
# 8vNktNM0gz9+DvovMHTo22mDstyHNSfp8JbB97UdY+xEekpBrBFfMtdWAGfNBhqt
# MfPCUfKUM2+/hLyUyB5Q/QrdWiCIfEQYTyvhM2fELc4Co/stvZOrKV141GNbePhg
# nI5tNw10g/LmesucXBU6y542akSTQCaYA4hSKtQaNJ/YLg8=
# SIG # End signature block
