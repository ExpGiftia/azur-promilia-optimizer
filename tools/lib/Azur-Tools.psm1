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

. (Join-Path $PSScriptRoot 'Azur-Launch.ps1')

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
                $registeredGame = Get-AzurRegisteredJpGameDir $_.DisplayIcon
                if ($registeredGame) {
                    $publisherRoot = [IO.Path]::GetDirectoryName($registeredGame)
                    Add-Client 'JP' 'Azur Promilia JP (Yostar)' $registeredGame (Join-Path $registeredGame 'AzurPromiliaJP.exe') (Join-Path $publisherRoot 'AZUPRO_JP_Gamelauncher\AZUPRO_JP_Gamelauncher.exe')
                }
                Add-Client 'JP' 'Azur Promilia JP (Yostar)' $dir `
                    (Find-ExeUnder $dir 'AzurPromiliaJP.exe') `
                    (Find-ExeUnder $dir 'AZUPRO_JP_Gamelauncher.exe')
            } elseif ($_.DisplayName -match '아주르 프로밀리아' -or $dir -match 'Nexon') {
                Add-Client 'KR' 'Azur Promilia KR (Nexon)' $dir `
                    (Find-ExePatternUnder $dir 'AzurPromilia*.exe') `
                    (Find-ExePatternUnder $dir 'nexon*.exe')
            } else {
                Add-TaiwanClient $dir $true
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
        Add-TaiwanClient $apDir $false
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

. (Join-Path $PSScriptRoot 'Azur-Cache.ps1')
. (Join-Path $PSScriptRoot 'Azur-Process.ps1')

function Get-AzurCachePaths {
    Get-AzurGameRoots $true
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
    $existing = Get-AzurExistingBase @(Get-AzurCachePaths)
    if ($existing) { return $existing }
    $best = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue |
            Sort-Object FreeSpace -Descending | Select-Object -First 1
    if ($best) { return (Join-Path $best.DeviceID 'AzurPromilia_Cache') }
    return $null
}

# ---------- Cache cleanup ----------

function Invoke-AzurCacheCleanup {
    param([switch]$DryRun, [switch]$Force)
    Invoke-AzurCacheLocked {
        if (!$DryRun -and !$Force -and @(Get-RunningGameProcesses).Count) { throw (Get-AzurText 'Close the game and launcher before continuing.' 'ゲームとランチャーを終了してから、もう一度お試しください。' '請先關閉遊戲和啟動器，再繼續操作。') }
        Invoke-AzurCleanFiles @(Get-AzurCachePaths) ([bool]$DryRun) $false
    }
}

# ---------- Cache migration (junction) ----------

function Invoke-AzurJunctionMigrate {
    param([string]$TargetDir, [switch]$Force)
    if (!$TargetDir) { $TargetDir = Get-AzurSuggestionTarget }
    if (!$TargetDir) { throw (Get-AzurText 'Specify -TargetDir.' '-TargetDir で移行先のフォルダーを指定してください。' '請使用 -TargetDir 指定目的資料夾。') }
    Invoke-AzurCacheLocked {
        if (!$Force -and @(Get-RunningGameProcesses).Count) { throw (Get-AzurText 'Close the game and launcher before continuing.' 'ゲームとランチャーを終了してから、もう一度お試しください。' '請先關閉遊戲和啟動器，再繼續操作。') }
        Invoke-AzurMoveGameRoots @(Get-AzurCachePaths) $TargetDir
    }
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
    if ($LASTEXITCODE -ne 0 -or $active -ine $target) { throw (Get-AzurText "Unable to restore power plan $target" "電源プラン $target を復元できませんでした。" "無法還原電源計畫：$target") }
    if ($StateFile -and (Test-Path -LiteralPath $StateFile)) { Remove-Item -LiteralPath $StateFile -ErrorAction Stop }
    return $active
}

Export-ModuleMember -Function *

# SIG # Begin signature block
# MIIHbwYJKoZIhvcNAQcCoIIHYDCCB1wCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCDg++8B4MLM5YaU
# sSBxEppOXLrDF+NJcN0/hV/hDY3cuKCCBEYwggRCMIICqqADAgECAhAkrpYa0MrH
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
# DjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCDrIqgNfiWuoqSeJTXe2Oe2
# DeWFlv+FtPQK5bQ5Xlh+kjANBgkqhkiG9w0BAQEFAASCAYDs9SoWBVARrOvwWMFt
# zTBMA6LUbzqn24X5p8oP0uXTenv6bVqDCA6tLoAeuR35g0c4SHqYmRvBEaKIe7Qu
# RG9rTbVQTo3I1YYMJgBcsiNIMoXXo45SJhGAnSBYwsugEfon4geTr6hW0/1H2Lm0
# uKXIoNpw9KgjBR0nNnzJoGXQthI/1cQl1k78rE3mPHJOd27dOm/5Cm/XWtfIHN6U
# AuFPyxqqRp9ky6WAy5rFAUCYDOzpEZ/qAUADAj0jVoojNW1w0LfhRgdSvJvsDDB7
# 5XUWaACHzVWIPMhp23NRmfRSas6LMJZ8TXzQOIzJV2HA5zg23yRgYqiyZpjxe95Y
# KFDoYl+2LUcRuaZek3kV+0WIl8n67aHZbR521gidvzGatrFLktO5HE+69IeYNg+5
# eu/M5eTMRoh6bMBMdeBvyViC9uBVi9OQjxecXCWaMdvxhFC89CpEBe8kUGMdfC+z
# Wich/kg4HTvcI4uPUT71s1GLxxD8Arown70+8aY3B3iUmD0=
# SIG # End signature block
