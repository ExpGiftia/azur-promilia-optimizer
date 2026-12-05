# Boot Camp Windows evidence collector (read-only)
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\bootcamp-capture.ps1
#   powershell -ExecutionPolicy Bypass -File .\bootcamp-capture.ps1 -WatchMinutes 10 -Screenshot
# Output: Desktop\promilia-bootcamp-<timestamp>\

param(
    [string]$OutDir = "",
    [int]$WatchMinutes = 0,
    [switch]$Screenshot
)

$ErrorActionPreference = "Continue"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path ([Environment]::GetFolderPath("Desktop")) "promilia-bootcamp-$stamp"
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$log = Join-Path $OutDir "capture.log"

function Say($msg) {
    $line = "{0} {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $msg
    $line | Tee-Object -FilePath $log -Append
}
function Dump($name, $script) {
    $path = Join-Path $OutDir $name
    try { & $script *>&1 | Out-File -FilePath $path -Encoding utf8 } catch { "ERROR: $_" | Out-File $path -Encoding utf8 }
}

Say "evidence dir: $OutDir"

# ---------- System and hardware ----------
Dump "systeminfo.txt" { systeminfo }
Dump "computer.json" {
    Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model,SystemFamily,TotalPhysicalMemory |
        ConvertTo-Json -Depth 3
    Get-CimInstance Win32_BIOS | Select-Object Manufacturer,SMBIOSBIOSVersion,ReleaseDate | ConvertTo-Json -Depth 3
    Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed | ConvertTo-Json -Depth 3
    Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,OSArchitecture,InstallDate | ConvertTo-Json -Depth 3
    Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion,DriverDate,AdapterRAM,VideoProcessor |
        ConvertTo-Json -Depth 3
}
Dump "boot-and-security.txt" {
    "== bcdedit =="; bcdedit /enum firmware 2>&1
    "== device guard / core isolation =="
    Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard -ErrorAction SilentlyContinue |
        Select-Object VirtualizationBasedSecurityStatus,SecurityServicesRunning,SecurityServicesConfigured | Format-List
    "== hypervisor =="
    Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent | Format-List
    "== defender =="
    Get-MpComputerStatus -ErrorAction SilentlyContinue |
        Select-Object AntivirusEnabled,RealTimeProtectionEnabled,AMServiceEnabled,IsTamperProtected | Format-List
    "== power =="; powercfg /getactivescheme
}
Dump "drivers.csv" { driverquery /v /fo csv }
Dump "signed-drivers-gpu.csv" {
    Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue |
        Where-Object { $_.DeviceName -match "AMD|Radeon|NVIDIA|Intel.*Graphics|Apple" } |
        Select-Object DeviceName,DriverVersion,DriverDate,Manufacturer,InfName | ConvertTo-Csv -NoTypeInformation
}

# ---------- ACE ----------
Dump "ace.json" {
    $roots = @("$env:ProgramFiles\AntiCheatExpert", "${env:ProgramFiles(x86)}\AntiCheatExpert",
               "$env:ProgramData\AntiCheatExpert", "$env:SystemRoot\System32\drivers")
    $items = @()
    foreach ($r in $roots) {
        if (Test-Path $r) {
            Get-ChildItem $r -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match "ACE|AntiCheat" } |
                ForEach-Object {
                    $h = $null
                    try { $h = (Get-FileHash $_.FullName -Algorithm SHA256).Hash } catch {}
                    $items += [pscustomobject]@{
                        Path = $_.FullName
                        Size = $_.Length
                        FileVersion = $_.VersionInfo.FileVersion
                        ProductVersion = $_.VersionInfo.ProductVersion
                        SHA256 = $h
                    }
                }
        }
    }
    $items | ConvertTo-Json -Depth 4
}
Dump "ace-services.txt" {
    Get-Service -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "ACE|AntiCheat" } |
        Select-Object Name,Status,StartType,DisplayName | Format-Table -AutoSize
    foreach ($s in @("ACE-BASE", "ACE-CORE", "ACE-Service64", "AntiCheatExpert Service")) {
        "== sc query $s =="
        sc.exe query $s 2>&1
    }
}

# ---------- Game ----------
function Get-AzurRegisteredJpGameDir([string]$DisplayIcon) {
    if (!$DisplayIcon) { return }
    $path = ($DisplayIcon -replace ',\s*-?\d+\s*$','').Trim().Trim('"')
    if ($path -notmatch '^[A-Za-z]:[\\/]' -or [IO.Path]::GetFileName($path) -ine 'AZUPRO_JP_Gamelauncher.exe' -or
        !(Test-Path -LiteralPath $path -PathType Leaf)) { return }
    $launcherDir = [IO.Path]::GetDirectoryName($path)
    if ([IO.Path]::GetFileName($launcherDir) -ine 'AZUPRO_JP_Gamelauncher') { return }
    $gameDir = Join-Path ([IO.Path]::GetDirectoryName($launcherDir)) 'AZUPRO_JP'
    if ((Test-Path -LiteralPath (Join-Path $gameDir 'AzurPromiliaJP.exe') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $gameDir 'AzurPromiliaJP_Data') -PathType Container)) { return $gameDir }
}

function Find-ExeUnder {
    <# Find an exe under a directory (depth-limited), skipping anti-cheat/uninstaller files #>
    param([string]$Root, [string]$Name, [int]$MaxDepth = 4)
    if (-not $Root -or -not (Test-Path -LiteralPath $Root)) { return $null }
    $f = Get-ChildItem -LiteralPath $Root -Recurse -Depth $MaxDepth -Filter $Name -File -ErrorAction SilentlyContinue |
         Where-Object { $_.FullName -notmatch 'AntiCheatExpert|uninstall' } |
         Select-Object -First 1
    if ($f) { return $f.FullName }
    return $null
}

function Get-FixedDriveRoots {
    <# Root paths of all fixed local disks, e.g. C:\ D:\ H:\ #>
    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue |
        ForEach-Object { $_.DeviceID } | Where-Object { $_ -match '^[A-Za-z]:\\?$' } |
        ForEach-Object { if ($_ -match '\\$') { $_ } else { $_ + '\' } }
}

function Get-AzurClients {
    <#
      Auto-detect installed Azur Promilia clients (international servers).
      Returns PSCustomObject array: Key, Label, InstallDir, ExePath, LauncherPath

      Detection sources:
        1) Registry uninstall entries:
           - JP (Yostar):  DisplayName アズールプロミリア / AZUPRO, exe AzurPromiliaJP.exe,
                           launcher AZUPRO_JP_Gamelauncher.exe
           - KR (Nexon):   DisplayName 아주르 프로밀리아 / Azur Promilia, exe AzurPromilia*.exe
           - TW (JIMI):    DisplayName 藍色星原 / Azur Promilia, exe AzurPromilia*.exe, launcher launcher*.exe
           The mainland-CN client (DisplayName 蓝色星原：旅谣, simplified Chinese) is excluded.
        2) Fixed-disk scan: <drive>:\YostarGames (JP), <drive>:\AzurPromilia (TW/other),
           <drive>:\Nexon with AzurPromilia*.exe inside (KR).
    #>

    $clients = New-Object System.Collections.Generic.List[object]
    $seen = @{}

    function Add-Client {
        param([string]$Key, [string]$Label, [string]$Dir, [string]$Exe, [string]$Launcher)
        if ($Key -eq 'KR' -and $Exe -and !$Launcher) {
            $candidate = Join-Path ([IO.Path]::GetDirectoryName($Exe)) 'NexonLauncher.exe'
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $Launcher = $candidate }
        }
        if (-not $Exe -and -not $Launcher) { return }
        $id = "$Key|$Exe|$Launcher"
        if ($seen.ContainsKey($id)) { return }
        $seen[$id] = $true
        $clients.Add([pscustomobject]@{
            Key          = $Key
            Label        = $Label
            InstallDir   = $Dir
            ExePath      = $Exe
            LauncherPath = $Launcher
        })
    }

    function Add-TaiwanClient([string]$Dir, [bool]$AllowGeneric) {
        if (!$Dir -or !(Test-Path -LiteralPath $Dir -PathType Container)) { return }
        $allGames = @(Get-ChildItem -LiteralPath $Dir -Filter 'AzurPromilia*.exe' -File -Recurse -Depth 4 -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -notmatch 'AntiCheatExpert|uninstall' -and $_.BaseName -notmatch 'launcher|crash' })
        $games = @($allGames | Where-Object BaseName -like 'AzurPromiliaTW*')
        if (!$games.Count -and $AllowGeneric) {
            $games = @($allGames | Where-Object Name -eq 'AzurPromilia.exe')
        }
        $launchers = @(Get-ChildItem -LiteralPath $Dir -Filter 'launcher*.exe' -File -Recurse -Depth 4 -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -notmatch 'AntiCheatExpert|uninstall' } | Sort-Object FullName)
        if (!$allGames.Count -and $AllowGeneric -and $launchers.Count -eq 1) {
            Add-Client 'TW' 'Azur Promilia TW (JIMI)' $Dir $null $launchers[0].FullName
        }
        foreach ($game in $games) {
            if (@($clients | Where-Object { $_.Key -eq 'TW' -and $_.ExePath -eq $game.FullName -and $_.LauncherPath }).Count) { continue }
            $folder = $game.DirectoryName.TrimEnd('\') + '\'
            # Another game may be installed below this game's directory.
            $nested = @($allGames | Where-Object {
                $_.DirectoryName.StartsWith($folder, [StringComparison]::OrdinalIgnoreCase)
            } | ForEach-Object { $_.DirectoryName + '\' })
            $local = @($launchers | Where-Object {
                $path = $_.FullName
                if (!$path.StartsWith($folder, [StringComparison]::OrdinalIgnoreCase)) { return $false }
                foreach ($other in $nested) {
                    if ($path.StartsWith($other, [StringComparison]::OrdinalIgnoreCase)) { return $false }
                }
                return $true
            })
            $launcher = $null
            if ($local.Count -eq 1) {
                $launcher = $local[0].FullName
            } elseif (!$local.Count -and $allGames.Count -eq 1 -and $launchers.Count -eq 1 -and
                      ($AllowGeneric -or $launchers[0].BaseName -like 'launcherTW*')) {
                $launcher = $launchers[0].FullName
            }
            Add-Client 'TW' 'Azur Promilia TW (JIMI)' $Dir $game.FullName $launcher
        }
    }

    # 1) Registry
    $uninstallKeys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $entries = Get-ItemProperty -Path $uninstallKeys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName }

    $entries |
        Where-Object {
            $_.DisplayName -notmatch '蓝色星原' -and
            $_.DisplayName -match '藍色星原|アズールプロミリア|아주르 프로밀리아|AZUPRO|AzurPromilia|Azur Promilia'
        } |
        ForEach-Object {
            $dir = [string]$_.InstallLocation
            if ($_.DisplayName -match 'アズールプロミリア|AZUPRO' -or $dir -match 'Yostar' -or $_.Publisher -match 'Yostar') {
                $registeredGame = Get-AzurRegisteredJpGameDir $_.DisplayIcon
                if ($registeredGame) {
                    $publisherRoot = [IO.Path]::GetDirectoryName($registeredGame)
                    Add-Client 'JP' 'Azur Promilia JP (Yostar)' $registeredGame (Join-Path $registeredGame 'AzurPromiliaJP.exe') (Join-Path $publisherRoot 'AZUPRO_JP_Gamelauncher\AZUPRO_JP_Gamelauncher.exe')
                }
                Add-Client 'JP' 'Azur Promilia JP (Yostar)' $dir `
                    (Find-ExeUnder $dir 'AzurPromiliaJP.exe') `
                    (Find-ExeUnder $dir 'AZUPRO_JP_Gamelauncher.exe')
            } elseif ($_.DisplayName -match '아주르 프로밀리아' -or $dir -match 'Nexon' -or $_.Publisher -match 'Nexon') {
                Add-Client 'KR' 'Azur Promilia KR (Nexon)' $dir `
                    (Find-ExeUnder $dir 'AzurPromiliaKR.exe') `
                    (Find-ExeUnder $dir 'NexonLauncher.exe')
            } elseif ($_.DisplayName -match '藍色星原' -or $_.Publisher -match 'JIMI' -or $dir -match 'JIMI') {
                Add-TaiwanClient $dir $true
            } else {
                Add-TaiwanClient $dir $false
            }
        }

    # 2) Fixed-disk scan (fallback when InstallLocation is empty)
    foreach ($r in (Get-FixedDriveRoots)) {
        $ygDir = Join-Path $r 'YostarGames'
        if (Test-Path -LiteralPath $ygDir) {
            Add-Client 'JP' 'Azur Promilia JP (Yostar)' $ygDir `
                (Find-ExeUnder $ygDir 'AzurPromiliaJP.exe') `
                (Find-ExeUnder $ygDir 'AZUPRO_JP_Gamelauncher.exe')
        }
        Add-TaiwanClient (Join-Path $r 'JIMI') $true
        $apDir = Join-Path $r 'AzurPromilia'
        Add-TaiwanClient $apDir $false
        $nxDir = Join-Path $r 'Nexon'
        if (Test-Path -LiteralPath $nxDir) {
            Add-Client 'KR' 'Azur Promilia KR (Nexon)' $nxDir `
                (Find-ExeUnder $nxDir 'AzurPromiliaKR.exe') `
                $null
        }
    }
    if ($clients.Count -gt 0) { return $clients.ToArray() }
    return @()
}

$clients = @(Get-AzurClients)
$clientPaths = @{}
$logFiles = @{}
$records = foreach ($client in $clients) {
    $game = $null
    foreach ($path in @($client.ExePath, $client.LauncherPath)) {
        if (!$path -or !(Test-Path -LiteralPath $path -PathType Leaf)) { continue }
        $clientPaths[$path] = $true
        $candidate = Join-Path (Split-Path -Parent $path) 'AppData\logs\main.log'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $logFiles[$candidate] = $client.Key }
    }
    if ($client.ExePath -and $clientPaths.ContainsKey($client.ExePath)) {
        $game = Get-Item -LiteralPath $client.ExePath
    }
    [pscustomobject]@{
        Server = $client.Key
        Exe = $client.ExePath
        Launcher = $client.LauncherPath
        FileVersion = if ($game) { $game.VersionInfo.FileVersion }
        ProductVersion = if ($game) { $game.VersionInfo.ProductVersion }
        Size = if ($game) { $game.Length }
        LastWrite = if ($game) { $game.LastWriteTime }
        SHA256 = if ($game) { (Get-FileHash -LiteralPath $game.FullName -Algorithm SHA256).Hash }
    }
}
Dump "game.json" { ConvertTo-Json -InputObject @($records | Where-Object { $_ }) -Depth 3 }
$i = 0
foreach ($path in $logFiles.Keys) {
    Copy-Item -LiteralPath $path -Destination (Join-Path $OutDir ("launcher-main-{0}-{1}.log" -f $logFiles[$path], $i))
    $i++
}
if (!$logFiles.Count) {
    "No international client launcher log found." | Out-File (Join-Path $OutDir 'launcher-logs.txt') -Encoding utf8
}

# ---------- Sampling ----------
function Snapshot($tag) {
    $path = Join-Path $OutDir ("process-{0}.txt" -f $tag)
    Get-Process -ErrorAction SilentlyContinue |
        Where-Object { ($_.Path -and $clientPaths.ContainsKey($_.Path)) -or $_.ProcessName -match "^(ACE[-_]|AntiCheatExpert)" } |
        Select-Object Id,ProcessName,CPU,WorkingSet,StartTime,Path |
        Format-Table -AutoSize | Out-File $path -Encoding utf8
}
Snapshot "now"

function Grab($tag) {
    if (-not $Screenshot) { return }
    try {
        Add-Type -AssemblyName System.Windows.Forms, System.Drawing
        $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
        $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($b.Left, $b.Top, 0, 0, $bmp.Size)
        $bmp.Save((Join-Path $OutDir ("screen-{0}.png" -f $tag)), [System.Drawing.Imaging.ImageFormat]::Png)
        $g.Dispose(); $bmp.Dispose()
    } catch { Say "screenshot failed: $_" }
}
Grab "now"

if ($WatchMinutes -gt 0) {
    Say "watching for $WatchMinutes minute(s); start the game now."
    $end = (Get-Date).AddMinutes($WatchMinutes)
    $n = 0
    while ((Get-Date) -lt $end) {
        $n++
        $tag = "{0:HHmmss}-{1:d3}" -f (Get-Date), $n
        Snapshot $tag
        Grab $tag
        Start-Sleep -Seconds 5
    }
    Say "watch finished."
    Snapshot "after"
    Grab "after"
}

# ---------- Recent events ----------
Dump "events-ace.txt" {
    $since = (Get-Date).AddHours(-2)
    Get-WinEvent -FilterHashtable @{ LogName = "System"; StartTime = $since } -ErrorAction SilentlyContinue |
        Where-Object { $_.ProviderName -match "Service Control Manager|ACE|AntiCheat" -or $_.Message -match "ACE|AntiCheat" } |
        Select-Object TimeCreated,Id,LevelDisplayName,ProviderName,Message |
        Format-List
}
Dump "events-app.txt" {
    $since = (Get-Date).AddHours(-2)
    Get-WinEvent -FilterHashtable @{ LogName = "Application"; StartTime = $since } -ErrorAction SilentlyContinue |
        Where-Object { $_.Message -match "Azur|Promilia|ACE|AntiCheat" } |
        Select-Object TimeCreated,Id,LevelDisplayName,ProviderName,Message |
        Format-List
}

Say "done. evidence dir: $OutDir"
Write-Host "`nEvidence written to: $OutDir" -ForegroundColor Green
