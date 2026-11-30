[CmdletBinding(SupportsShouldProcess)]
param([switch]$ConfirmReset)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Azur-Tools.psm1') -ErrorAction Stop

$links = @(Get-AzurCachePaths | ForEach-Object {
    Get-Item -LiteralPath $_ -Force -ErrorAction SilentlyContinue
} | Where-Object { $_.LinkType -eq 'Junction' })

$taskNames = @('AzurPromilia-CacheJunctionHeal', 'AzurPromilia-CN-CacheJunctionHeal', 'AzurPromilia-EN-CacheJunctionHeal')
$tasks = @(Get-ScheduledTask | Where-Object { $_.TaskPath -eq '\' -and $_.TaskName -in $taskNames })

if (!$links.Count -and !$tasks.Count) {
    Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'キャッシュのジャンクションとログオン時の自動修復タスクは見つかりませんでした。' } else { 'No cache junctions or logon repair tasks found.' })
    return
}

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '削除するキャッシュのジャンクション' } else { 'Cache junctions to remove:' })
$links | ForEach-Object { Write-Host "  $($_.FullName)" }
Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '解除するログオン時の自動修復タスク' } else { 'Logon repair tasks to remove:' })
$tasks | ForEach-Object { Write-Host "  $($_.TaskName)" }
Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '移行先ドライブのファイルはそのまま残ります。' } else { 'Existing files on the destination drive will be kept.' })
if (!$PSCmdlet.ShouldProcess('Azur Promilia', $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'キャッシュの保存先を復元' } else { 'Restore local cache paths' }))) { return }
if (!$ConfirmReset -and (Read-Host 'Type YES to continue') -cne 'YES') { return }

if (@(Get-RunningGameProcesses).Count) {
    throw $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { 'ゲームとランチャーを終了してから、もう一度実行してください。' } else { 'Close Azur Promilia and its launchers before restoring cache paths.' })
}

foreach ($task in $tasks) {
    Disable-ScheduledTask -InputObject $task | Out-Null
    if ($task.State -eq 'Running') { Stop-ScheduledTask -InputObject $task }
    Unregister-ScheduledTask -InputObject $task -Confirm:$false
}

foreach ($link in $links) {
    $current = Get-Item -LiteralPath $link.FullName -Force
    if ($current.LinkType -ne 'Junction') {
        throw "Expected a junction at $($link.FullName)."
    }
    [IO.Directory]::Delete($current.FullName, $false)
    Write-Host "Removed junction: $($current.FullName)"
}

Write-Host $(if ($env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP') { '次回のゲーム起動時に、%TEMP% にキャッシュが作成されます。' } else { 'The game will recreate its cache under %TEMP% on the next launch.' })
