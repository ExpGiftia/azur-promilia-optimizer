[CmdletBinding()]
param([ValidateSet(0, 1, 2, 3)][int]$Mode, [switch]$WhatIf)

$ErrorActionPreference = 'Stop'
function Invoke-RestoreMode {
    param([int]$Mode)

    if ($Mode -in 1, 3) {
        $restoreCache = Join-Path $PSScriptRoot 'Restore-Cache-to-System-Drive.ps1'
        & $restoreCache -WhatIf
        if (!$WhatIf) {
            if ((Read-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '復元するには半角で YES と入力してください。中止する場合は Enter キーを押してください' } else { 'Type YES to confirm the selected restore operation' })) -cne 'YES') { return }
            & $restoreCache -ConfirmReset
        }
    }

    if ($Mode -in 1, 2) {
        $options = @{ WhatIf = $WhatIf }

        & (Join-Path $PSScriptRoot 'Restore-Performance.ps1') @options
    }
}

if ($PSBoundParameters.ContainsKey('Mode')) {
    if ($Mode -ne 0) { Invoke-RestoreMode -Mode $Mode }
    return
}

while ($true) {
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[1] すべて復元する（既定）' } else { '[1] Restore everything (default)' })
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[2] パフォーマンス設定のみ復元する' } else { '[2] Restore performance only' })
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[3] キャッシュの保存先のみ復元する' } else { '[3] Restore cache location only' })
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '[0] 終了' } else { '[0] Exit' })
    $choice = Read-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '番号を入力してください。Enter キーのみで、すべて復元します' } else { 'Enter a number, or press Enter for everything' })
    if ($null -eq $choice) { return }
    if ($choice -eq '') { $choice = '1' }
    if ($choice -notmatch '^[0-3]$') { Write-Warning $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '選択できる番号を入力してください。' } else { 'Invalid selection. Please try again.' }); continue }
    $Mode = [int]$choice
    if ($Mode -eq 0) { return }
    try {
        Invoke-RestoreMode -Mode $Mode
    } catch {
        Write-Warning $_.Exception.Message
    }
}
