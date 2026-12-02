function Get-AzurCacheText($Japanese, $TraditionalChinese, $English) {
    switch ($env:AZUR_OPTIMIZER_LANGUAGE) {
        'ja-JP' { return $Japanese }
        'zh-TW' { return $TraditionalChinese }
        default { return $English }
    }
}

# Shared by the CN and all-server modules. Paths supplied here are cache roots.
function Get-AzurShaderFiles {
    param([string]$Root)
    $shader = 'ShaderProgramCodeCache'
    $games = @(Get-ChildItem -LiteralPath $Root -Directory -Filter 'AzurPromilia*' -Force -ErrorAction Stop |
        Where-Object { $_.Name -notlike '*.ram-backup*' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) })
    $paths = @((Join-Path $Root $shader)) + @($games | ForEach-Object { Join-Path $_.FullName $shader })
    $stack = [Collections.Generic.Stack[string]]::new()
    foreach ($path in $paths) {
        $dir = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
        if ($dir -and $dir.PSIsContainer -and
            (-not ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $dir.LinkType -eq 'Junction')) {
            $stack.Push($dir.FullName)
        }
    }
    while ($stack.Count) {
        foreach ($item in (Get-ChildItem -LiteralPath $stack.Pop() -Force -ErrorAction Stop)) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            if ($item.PSIsContainer) {
                if ($item.Name -notlike '*.ram-backup*') { $stack.Push($item.FullName) }
            } elseif ($item.Extension -ieq '.spcb') { $item }
        }
    }
}

function Move-AzurCacheToJunction {
    param([string]$Source, [string]$Target)
    # Preflight the entire root before moving files, including hidden files.
    $directories = [Collections.Generic.List[string]]::new()
    $files = [Collections.Generic.List[IO.FileInfo]]::new()
    $made = [Collections.Generic.List[string]]::new()
    $moved = [Collections.Generic.List[IO.FileInfo]]::new()
    $removed = [Collections.Generic.List[string]]::new()
    $bytes = [long]0
    $sourceExists = [IO.Directory]::Exists($Source)
    if ($sourceExists) { $directories.Add($Source) }
    for ($i = 0; $i -lt $directories.Count; $i++) {
        foreach ($item in (Get-ChildItem -LiteralPath $directories[$i] -Force -ErrorAction Stop)) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw ((Get-AzurCacheText '移行する前に、キャッシュ内のリンクを元に戻してください。{0}' '請先還原快取內的連結，再執行移轉。{0}' 'Restore the link inside the cache before migrating. {0}') -f $item.FullName) }
            if ($i -eq 0 -and (Test-Path -LiteralPath (Join-Path $Target $item.Name))) { throw ((Get-AzurCacheText '移行先に同名の項目があります。{0}' '目的地已有同名項目。{0}' 'An item with the same name already exists at the destination. {0}') -f $item.Name) }
            if ($item.PSIsContainer) { $directories.Add($item.FullName) }
            else { $files.Add($item); $bytes += $item.Length }
        }
    }
    try {
        if (-not [IO.Directory]::Exists($Target)) {
            [void](New-Item -ItemType Directory -Path $Target -ErrorAction Stop)
            $made.Add($Target)
        }
        foreach ($p in $directories) {
            if ($p -eq $Source) { continue }
            $dest = $Target + $p.Substring($Source.Length)
            [void](New-Item -ItemType Directory -Path $dest -ErrorAction Stop)
            $made.Add($dest)
        }
        foreach ($f in $files) {
            [IO.File]::Move($f.FullName, $Target + $f.FullName.Substring($Source.Length))
            $moved.Add($f)
        }
        for ($i = $directories.Count - 1; $i -ge 0; $i--) {
            [IO.Directory]::Delete($directories[$i], $false)
            $removed.Add($directories[$i])
        }
        [void](New-Item -ItemType Junction -Path $Source -Target $Target -ErrorAction Stop)
    } catch {
        $reason = $_.Exception.Message
        try {
            for ($i = $removed.Count - 1; $i -ge 0; $i--) {
                [void][IO.Directory]::CreateDirectory($removed[$i])
            }
            foreach ($f in $moved) {
                [IO.File]::Move($Target + $f.FullName.Substring($Source.Length), $f.FullName)
            }
            for ($i = $made.Count - 1; $i -ge 0; $i--) { [IO.Directory]::Delete($made[$i], $false) }
        } catch { throw ((Get-AzurCacheText '移行が中断され、元の状態に戻せませんでした。{0} と {1} をそのまま残してご確認ください。{2} / {3}' '移轉中斷，未能完整還原。請保留並檢查 {0} 與 {1}。{2} / {3}' 'Migration stopped and rollback was incomplete. Keep both {0} and {1} for inspection. {2} / {3}') -f $Source, $Target, $reason, $_.Exception.Message) }
        throw ((Get-AzurCacheText '移行を完了できませんでした。{0}' '無法完成移轉。{0}' 'Migration did not complete. {0}') -f $reason)
    }
    return [math]::Round($bytes / 1MB, 1)
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCB/kmjcn+ikN0Vh
# E6YqqWQ6fOYbq/LFhEPp0sAuV2vDtKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCCd2XrAx8W62t4YvGiBYeuX
# +jDID1B2kyNO10LnG98YpzANBgkqhkiG9w0BAQEFAASCAYB/T64g0IjO+pktEoaH
# 5VNgwkjOn4eo+fbXQkgGilxHESmBflvJBP8UxPlMrDLa55J29fqVddTKQWGG1MmO
# I5QjQFp9uY6vpXQ0hjnqgkE3p9/RCM0TQc5fLR9uXipZyqRxTQ8r58ckWTFNzHp/
# yqWxgXG0dcV27maC1/S2znAt748s7fzrzdJ+u43SOwtZzfcc4c3r0BC/rBPPLnul
# +jLkE7W47s/oWlxn9RH8FDyi4gGYu87RpQv/v3OVPhQIPYt2OEchEhS9U3q4w9gj
# 3V1h8xYe1mp09+ONwY9o9+tROrhTCetM6ferYNuF+UoUbmvWkYIpWKuq2PlXOzFo
# LwyTMm2JihPS0jpjw6+nG7xdvS47/GzCwXM6FV2kf7qHEmOIS3fNqupE9kJsX18L
# JH3o144rio0UvMP5l4G4uIHjx5Sidxde8lGAnxaX2feeN3TpuFwAVhXsUU2IZ6NA
# HAqrjaDiCgCEhjtNp1Nq1SlD4MBqTZsTWoxEnebijv5xzpw=
# SIG # End signature block
