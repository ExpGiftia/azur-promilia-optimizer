<#
.SYNOPSIS
  Shared function library for the Azur Promilia PC optimizer (international servers).
  All scripts load it via: Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1')

.DESCRIPTION
  No hardcoded user paths. Everything is auto-detected.
  Scope: international servers published outside mainland China -
    JP (Yostar), TW (JIMI), KR (Nexon). The mainland-CN client (蓝色星原：旅谣)
    is deliberately excluded where it can be identified.
  Global/EN server is planned for 2027 and will need verification when it ships.
#>
Set-StrictMode -Off
$ErrorActionPreference = 'SilentlyContinue'

# ---------- Generic helpers ----------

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

function Find-ExePatternUnder {
    <# Like Find-ExeUnder but with a wildcard name, e.g. 'AzurPromilia*.exe' #>
    param([string]$Root, [string]$Pattern, [int]$MaxDepth = 4)
    if (-not $Root -or -not (Test-Path -LiteralPath $Root)) { return $null }
    $f = Get-ChildItem -LiteralPath $Root -Recurse -Depth $MaxDepth -Filter $Pattern -File -ErrorAction SilentlyContinue |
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
    if ($global:AzurGuiSelectedClient) { return $global:AzurGuiSelectedClient }
    $clients = New-Object System.Collections.Generic.List[object]
    $seen = @{}
    $cnInstallDirs = @()

    function Add-Client {
        param([string]$Key, [string]$Label, [string]$Dir, [string]$Exe, [string]$Launcher)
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

    # 1) Registry
    $uninstallKeys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $entries = Get-ItemProperty -Path $uninstallKeys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName }

    # remember CN install dirs (simplified-Chinese name) so the drive scan can exclude them
    $cnInstallDirs = @($entries | Where-Object { $_.DisplayName -match '蓝色星原' } | ForEach-Object { [string]$_.InstallLocation } | Where-Object { $_ })

    $entries |
        Where-Object {
            $_.DisplayName -notmatch '蓝色星原' -and
            $_.DisplayName -match '藍色星原|アズールプロミリア|아주르 프로밀리아|AZUPRO|AzurPromilia|Azur Promilia'
        } |
        ForEach-Object {
            $dir = [string]$_.InstallLocation
            if ($_.DisplayName -match 'アズールプロミリア|AZUPRO' -or $dir -match 'Yostar') {
                Add-Client 'JP' 'Azur Promilia JP (Yostar)' $dir `
                    (Find-ExeUnder $dir 'AzurPromiliaJP.exe') `
                    (Find-ExeUnder $dir 'AZUPRO_JP_Gamelauncher.exe')
            } elseif ($_.DisplayName -match '아주르 프로밀리아' -or $dir -match 'Nexon') {
                Add-Client 'KR' 'Azur Promilia KR (Nexon)' $dir `
                    (Find-ExePatternUnder $dir 'AzurPromilia*.exe') `
                    (Find-ExePatternUnder $dir 'nexon*.exe')
            } else {
                Add-Client 'TW' 'Azur Promilia TW (JIMI)' $dir `
                    (Find-ExePatternUnder $dir 'AzurPromilia*.exe') `
                    (Find-ExePatternUnder $dir 'launcher*.exe')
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
        $apDir = Join-Path $r 'AzurPromilia'
        if ((Test-Path -LiteralPath $apDir) -and ($cnInstallDirs -notcontains $apDir) -and (Find-ExePatternUnder $apDir 'AzurPromiliaTW*.exe')) {
            Add-Client 'TW' 'Azur Promilia TW/other (not CN)' $apDir `
                (Find-ExePatternUnder $apDir 'AzurPromilia*.exe') `
                (Find-ExePatternUnder $apDir 'launcher*.exe')
        }
        $nxDir = Join-Path $r 'Nexon'
        if (Test-Path -LiteralPath $nxDir) {
            Add-Client 'KR' 'Azur Promilia KR (Nexon)' $nxDir `
                (Find-ExePatternUnder $nxDir 'AzurPromilia*.exe') `
                $null
        }
    }
    if ($clients.Count -gt 0) { return $clients.ToArray() }
    return @()
}

function Get-AzurCachePaths {
    <#
      Cache directories written under %TEMP% by the international servers:
        JP: %TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache
        TW: %TEMP%\manju\AzurPromilia\... or %TEMP%\manjuu\... (both variants are handled)
        KR: exact folder not publicly documented; auto-discovered under %TEMP%\nexon\
            for any AzurPromilia* child directory.
      Returns an array of paths (some may not exist yet - callers handle that).
    #>
    $paths = New-Object System.Collections.Generic.List[string]
    $paths.Add((Join-Path $env:TEMP 'YostarJP'))
    $paths.Add((Join-Path $env:TEMP 'manju'))
    $paths.Add((Join-Path $env:TEMP 'manjuu'))

    $nexon = Join-Path $env:TEMP 'nexon'
    if (Test-Path -LiteralPath $nexon) {
        Get-ChildItem -LiteralPath $nexon -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match 'AzurPromilia' } |
            ForEach-Object { $paths.Add($_.FullName) }
    }
    return $paths.ToArray()
}

function Test-IsJunction {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    return [bool]((Get-Item -LiteralPath $Path -Force).Attributes -band [System.IO.FileAttributes]::ReparsePoint)
}

function Get-JunctionTarget {
    param([string]$Path)
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType -eq 'Junction') { return @($item.Target)[0] }
}

function Get-RunningGameProcesses {
    <# Running game/launcher processes of any Azur Promilia client (JP/KR/TW) #>
    $guiPath = Join-Path (Split-Path (Split-Path $PSScriptRoot)) 'Optimizer.exe'
    Get-Process -ErrorAction SilentlyContinue | Where-Object {
        if ($_.ProcessName -eq 'Optimizer' -and $_.Path -eq $guiPath) { return $false }
        $_.ProcessName -match 'AzurPromilia|AZUPRO_JP' -or
        ($_.Path -and $_.Path -match 'AzurPromilia|YostarGames')
    }
}

function Get-AzurSuggestionTarget {
    <# Suggested migration target: existing junction target, else the fixed disk with most free space #>
    foreach ($p in (Get-AzurCachePaths)) {
        if (Test-IsJunction $p) {
            $t = Get-JunctionTarget $p
            if ($t) {
                $parent = Split-Path -Parent $t
                if ($parent) { return $parent }
            }
        }
    }
    $best = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue |
            Sort-Object FreeSpace -Descending | Select-Object -First 1
    if ($best) { return (Join-Path $best.DeviceID 'AzurPromilia_Cache') }
    return $null
}

# ---------- Cache cleanup ----------

function Invoke-AzurCacheCleanup {
    <#
      Clean the shader cache the game re-writes on every launch (~450 MB each time).
      If a dir is a junction (moved to another drive), only its contents are removed
      and the junction itself is kept, so the cache stays off the system drive.
      Returns result objects; -DryRun only reports.
    #>
    param([switch]$DryRun, [switch]$Force)

    $running = @(Get-RunningGameProcesses)
    if ($running.Count -gt 0 -and -not $Force -and -not $DryRun) {
        throw "Game/launcher is still running ($($running[0].ProcessName)). Exit the game first, or use -Force."
    }

    $results = New-Object System.Collections.Generic.List[object]
    $totalBytes = [long]0
    $totalFiles = 0

    foreach ($p in (Get-AzurCachePaths)) {
        if (-not (Test-Path -LiteralPath $p)) {
            $results.Add([pscustomobject]@{ Path = $p; Exists = $false; IsJunction = $false; Files = 0; Bytes = [long]0; Action = 'Does not exist' })
            continue
        }
        $files = @(Get-ChildItem -LiteralPath $p -File -Recurse -Force -ErrorAction SilentlyContinue)
        $bytes = [long](($files | Measure-Object -Property Length -Sum).Sum)
        $isLink = Test-IsJunction $p
        $totalFiles += $files.Count
        $totalBytes += $bytes

        $action = ''
        if ($DryRun) {
            $action = if ($isLink) { 'Preview (junction kept)' } else { 'Preview (would delete)' }
        } elseif ($isLink) {
            Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
            $action = 'Cleared (junction kept)'
        } else {
            Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue
            $action = 'Deleted'
        }
        $results.Add([pscustomobject]@{
            Path = $p; Exists = $true; IsJunction = $isLink
            Files = $files.Count; Bytes = $bytes; Action = $action
        })
    }

    $results.Add([pscustomobject]@{
        Path = '(total)'; Exists = $true; IsJunction = $false
        Files = $totalFiles; Bytes = $totalBytes; Action = ''
    })
    return $results.ToArray()
}

# ---------- Cache migration (junction) ----------

function Invoke-AzurJunctionMigrate {
    <#
      Move the %TEMP% cache dirs to $TargetDir using directory junctions (idempotent).
      Good junction -> skip; missing/broken -> rebuild; game running -> skip.
      The target leaf name is derived from the path relative to %TEMP%
      (e.g. YostarJP, manju, manjuu, nexon-AzurPromilia).
    #>
    param([string]$TargetDir, [switch]$Force)

    if (-not $TargetDir) { $TargetDir = Get-AzurSuggestionTarget }
    if (-not $TargetDir) { throw 'Cannot determine a migration target. Please pass -TargetDir.' }
    $TargetDir = [System.IO.Path]::GetFullPath($TargetDir)
    $tempRoot = [IO.Path]::GetFullPath($env:TEMP).TrimEnd('\') + '\'
    if (($TargetDir.TrimEnd('\') + '\').StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Choose a destination outside TEMP.'
    }

    $running = @(Get-RunningGameProcesses)
    $results = New-Object System.Collections.Generic.List[object]

    # A destination below another junction can point back into the cache tree.
    $ancestor = [IO.DirectoryInfo]::new($TargetDir)
    while ($ancestor) {
        if ($ancestor.Exists -and ($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Choose a physical destination: $ancestor" }
        $ancestor = $ancestor.Parent
    }
    [IO.Directory]::CreateDirectory($TargetDir) | Out-Null

    foreach ($cachePath in (Get-AzurCachePaths)) {
        $rel = $cachePath.Substring($env:TEMP.TrimEnd('\').Length).TrimStart('\')
        $name = $rel -replace '\\', '-'
        if (-not $name) { $name = Split-Path -Leaf $cachePath }
        $target = Join-Path $TargetDir $name

        if (Test-IsJunction $cachePath) {
            $cur = Get-JunctionTarget $cachePath
            if ($cur -and $cur.TrimEnd('\') -ieq $target.TrimEnd('\')) {
                $results.Add([pscustomobject]@{ Path = $cachePath; Target = $target; State = 'OK (junction intact)' })
                continue
            }
        }
        if ($running.Count -gt 0 -and -not $Force) {
            $results.Add([pscustomobject]@{ Path = $cachePath; Target = $target; State = 'Game running, skipped (run again after exit)' })
            continue
        }

        if (Test-IsJunction $cachePath) { throw "Restore the existing junction before changing its destination: $cachePath" }
        $movedMB = 0
        if (Test-IsJunction $target) { throw "Destination is a link: $target" }
        [IO.Directory]::CreateDirectory($target) | Out-Null
        if (Test-Path -LiteralPath $cachePath) {
            $files = @(Get-ChildItem -LiteralPath $cachePath -File -Recurse -Force -ErrorAction SilentlyContinue)
            $movedMB = [math]::Round((($files | Measure-Object Length -Sum).Sum) / 1MB, 1)
            Get-ChildItem -LiteralPath $cachePath -Force -ErrorAction SilentlyContinue |
                ForEach-Object {
                    if (Test-Path -LiteralPath (Join-Path $target $_.Name)) { throw "Destination already contains $($_.Name)" }
                    Move-Item -LiteralPath $_.FullName -Destination $target -ErrorAction Stop
                }
            [IO.Directory]::Delete($cachePath, $false)
        }
        New-Item -ItemType Junction -Path $cachePath -Target $target -ErrorAction Stop | Out-Null
        if (Test-IsJunction $cachePath) {
            $state = if ($movedMB -gt 0) { "Moved $movedMB MB and linked" } else { 'Junction created' }
        } else {
            $state = 'Junction creation failed'
        }
        $results.Add([pscustomobject]@{ Path = $cachePath; Target = $target; State = $state })
    }
    return $results.ToArray()
}

# ---------- Power plan ----------

function Get-AzurActiveScheme {
    $out = powercfg /getactivescheme 2>$null
    $line = $out | Where-Object { $_ -match 'GUID' } | Select-Object -First 1
    $m = [regex]::Match([string]$line, '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

function Set-AzurHighPerformancePowerPlan {
    <#
      Switch to High performance; record the current scheme GUID to $StateFile.
      Windows 11 compatibility: on Modern Standby (S0) devices the High performance
      scheme may be missing - fall back to Ultimate performance if present, then try
      creating a copy of the High performance scheme (needs admin). Locale-independent:
      success is verified by reading back the active scheme GUID.
      Returns $true on success.
    #>
    param([string]$StateFile)
    $hp  = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'   # High performance
    $ult = 'e9a42b02-d5df-448d-aa00-03f14749eb61'   # Ultimate performance
    $cur = Get-AzurActiveScheme
    if ($cur -and $StateFile -and !(Test-Path -LiteralPath $StateFile)) {
        Set-Content -LiteralPath $StateFile -Value $cur -Encoding UTF8
    }

    $null = powercfg /setactive $hp 2>&1
    if ((Get-AzurActiveScheme) -ieq $hp) { return $true }

    # Windows 11 Modern Standby devices may not have the High performance scheme.
    $list = powercfg /list 2>$null | Out-String
    if ($list -match $ult) {
        $null = powercfg /setactive $ult 2>&1
        if ((Get-AzurActiveScheme) -ieq $ult) { return $true }
    }

    # Last resort: duplicate the High performance scheme (requires admin rights).
    $res = powercfg /duplicatescheme $hp 2>&1 | Out-String
    $m = [regex]::Match($res, '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})')
    if ($m.Success) {
        $null = powercfg /setactive $m.Groups[1].Value 2>&1
        if ((Get-AzurActiveScheme) -ieq $m.Groups[1].Value) { return $true }
    }
    return $false
}

function Restore-AzurPowerPlan {
    <# Restore power plan: state file first, otherwise Balanced #>
    param([string]$StateFile)
    $target = $null
    if ($StateFile -and (Test-Path -LiteralPath $StateFile)) {
        $raw = (Get-Content -LiteralPath $StateFile -Raw -ErrorAction SilentlyContinue).Trim()
        $target = ([regex]::Match($raw, '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})')).Groups[1].Value
    }
    if (-not $target) { $target = '381b4222-f694-41f0-9685-ff5bb260df2e' }
    $null = powercfg /setactive $target 2>&1
    $active = Get-AzurActiveScheme
    if ($LASTEXITCODE -ne 0 -or $active -ine $target) { throw "Unable to restore power plan $target" }
    if ($StateFile -and (Test-Path -LiteralPath $StateFile)) { Remove-Item -LiteralPath $StateFile -ErrorAction Stop }
    return $active
}

Export-ModuleMember -Function *

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAGiHUkvWWJlDwM
# UZx3uefiFieFfDHPnPvgS8lULXm8RaCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDzamLH8jOeFRzu9BHEgqWt
# WJlREAIcfp86oK23tE2IDTANBgkqhkiG9w0BAQEFAASCAYAEuQwuX8cdmHnlAYoP
# aZBSAtf1od1xz/honKErdfxsyaF4i7ZgDcNKLUDz0JIJupTuWwO55nE1P5VHTnk+
# Bmx6GLD4isv2EwPz3rAkoTNKzq9qOdSSnjNtMkZw0VcTX7N+ogZrvXPAwbqMPFkO
# eSy+UVMPZJ6+DkFFditPnnIa84LBaeiSXnfoS1MmG+AQWhXW+BhSyHfGflH+anbw
# gwQcI9g1nvtqIZULqB5XojrFqlGKaA0+CmBnmoZGfk0xEbzRss8JBsTSZLRUz790
# P3ofaSE27yFMv4hE71CErXOx2NuJba7lmFex7KdU/Dc55ZLWFVe69Q1R2YX6gvZT
# pwYcLumleWXXWYlNS0g41qgwrs2s90MjrfNCBaD0Fsf+mty08JLs1PAW7VPDnIsk
# NgKozYVnI5JnuglmjcCY2FKK0mjyCg9jSeblwGRTL0O0ZVU1TgBqKX688DnNQLVf
# qmXx47TNWu5HGinuCGWCMdU9uPo3yJuOxh4/aPwPGbyAtbI=
# SIG # End signature block
