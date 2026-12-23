# Embedded in the Windows GUI. Never pass paths from the selected client to XXMI.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = [IO.Path]::Combine([Environment]::GetFolderPath('LocalApplicationData'), 'ExpGiftia')
$dest = Join-Path $root 'XXMI-2.5.0'
$archive = 'XXMI-Launcher-Portable-v2.5.0.zip'
$digest = 'b519f223c8fa9493ecfae0661524d281d8086041d4413fcef0223dfb80d30493'
$program = 'aafedbcffee9d24966abbd042b6fef980a9142e5c6821b176f524503fbf11c09'
$url = 'https://github.com/SpectrumQT/XXMI-Launcher/releases/download/v2.5.0/' + $archive
function Get-ManagerDigest([string]$Path) {
    $file = [IO.File]::OpenRead($Path)
    try {
        $hash = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($hash.ComputeHash($file)).Replace('-', '') }
        finally { $hash.Dispose() }
    } finally { $file.Dispose() }
}
$stage = $null
try {
    if ((New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { exit 15 }
    if (Get-Process -Name 'XXMI Launcher' -ErrorAction SilentlyContinue) { exit 14 }
    [void][IO.Directory]::CreateDirectory($root)
    if ((Get-Item -LiteralPath $root).Attributes -band [IO.FileAttributes]::ReparsePoint) { exit 11 }
    if (!(Test-Path -LiteralPath $dest)) {
        $stage = Join-Path $root ('stage-' + [Guid]::NewGuid().ToString('N'))
        [void][IO.Directory]::CreateDirectory($stage)
        $zip = Join-Path $stage $archive
        $offline = Join-Path (Get-Location).Path $archive
        if (Test-Path -LiteralPath $offline -PathType Leaf) {
            [IO.File]::Copy($offline, $zip)
        } else {
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -TimeoutSec 150
        }
        if ((Get-ManagerDigest $zip) -ne $digest) { exit 11 }
        $tree = Join-Path $stage 'XXMI'
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $tree)
        [IO.Directory]::Move($tree, $dest)
    }
    $bin = Join-Path $dest 'Resources\Bin'
    $exe = Join-Path $bin 'XXMI Launcher.exe'
    foreach ($item in @($dest, (Join-Path $dest 'Resources'), $bin, $exe)) {
        if ((Get-Item -LiteralPath $item).Attributes -band [IO.FileAttributes]::ReparsePoint) { exit 11 }
    }
    if ((Get-ManagerDigest $exe) -ne $program) { exit 11 }
    $config = Join-Path $dest 'XXMI Launcher Config.json'
    if (Test-Path -LiteralPath $config) {
        try {
            $json = [IO.File]::ReadAllText($config) | ConvertFrom-Json
            if ($null -eq $json -or ($json | ConvertTo-Json -Depth 80 -Compress) -match '\x22interrupted\x22\s*:\s*true') { exit 12 }
        } catch { exit 12 }
    }
    if (Get-Process -Name 'XXMI Launcher' -ErrorAction SilentlyContinue) { exit 14 }
    # The official EXE requests elevation. Let Windows present its own prompt.
    try {
        $p = Start-Process -FilePath $exe -WorkingDirectory $bin -ArgumentList '--' -Verb Open -PassThru
    } catch { exit 16 }
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Milliseconds 500
        $current = Get-Process -Id $p.Id -ErrorAction SilentlyContinue
        if (!$current) { exit 13 }
        if ($current.MainWindowHandle -ne 0) { exit 0 }
    }
    exit 13
} catch {
    exit 10
} finally {
    if ($stage -and [IO.Directory]::Exists($stage)) {
        [IO.Directory]::Delete($stage, $true)
    }
}

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBOuEUwBoWYxTuf
# wBOzCbcy3jUrGbjp8Nwbi1UTFMss2aCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCCUAJA6IHioeIoki0ME4lDi
# +WU9ugrtWvWwIxVlZonGpjANBgkqhkiG9w0BAQEFAASCAYAg8RAChPY8fz8HCqZq
# sv6ali+p3kBri8LGahOFfNAELRX9Neib9FxJzhqB0m85dKANhXtsOKYR5zMnUAqP
# 5vX02c/4mUk7fKRUBKPN72XSN5BNyxG2C3tb29XB9wxvEt/13cW0vowUrBvn2+YW
# 1e4o6akqcYp0PcL32kZyCfXcsAsn7JfEi6rBgDOVX3z0RHZCthhn7lC8NcYB0+ir
# HgyKdFokXJkwqKIMalk/kcvJybwkc+/IURybPzkIw50S56ct5OBurChaxUpUjrLo
# Du74gcRhOwQpi1a2/Xp8qechSBlkiNFJPzj1rfQtrmwhvZXaJXLq/8DXHV1nVp3v
# w33Ve3TZyVGL3ftnRNhOu7z+ps88B/L+HCKxkCX9+p3Zc99uSvZm84eCQmvA845s
# jSSfy8gYymvFlKc2LT9be5dcWqs81oxGikPM2XSlIzmV0vKevgAdVW4mqsjW5lEm
# AcaIsRve23++E20usN3DH2GmDUbQsghV7F+yB4QzmimY3xc=
# SIG # End signature block
