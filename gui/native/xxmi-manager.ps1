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
