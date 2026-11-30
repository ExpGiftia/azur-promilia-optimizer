$japanese = $env:AZUR_OPTIMIZER_LANGUAGE -eq 'ja-JP'
$labels = @('ゲームの起動・最適化','キャッシュ書き込みの監視','キャッシュの削除','ログオン時の自動修復','キャッシュの移行','パフォーマンスの最適化','パフォーマンス診断','設定の復元','Windows の設定')
$tools = @('Start-Optimized', 'Cache-Monitor', 'Clean-Cache', 'Login-Healer', 'Move-Cache-to-Other-Drive', 'Optimize-Performance', 'Performance-Diagnostics', 'Restore-Performance', 'System-Setup')

function Start-Tool($name, $options) {
    $file = Join-Path $PSScriptRoot ($name + '.ps1')
    & "$PSHOME\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $file @options
}

if ($args.Count) {
    $name = $tools[0]
    $options = @($args)
    if ($args[0] -in $tools) {
        $name = $args[0]
        $options = @($args | Select-Object -Skip 1)
    } elseif ($args[0] -notlike '-*') {
        Write-Error "Unknown tool: $($args[0])"
        exit 2
    }
    Start-Tool $name $options
    exit $LASTEXITCODE
}

while ($true) {
    for ($i = 0; $i -lt $tools.Count; $i++) {
        $label = if ($japanese) { $labels[$i] } else { $tools[$i] }
        Write-Host ("[{0}] {1}" -f ($i + 1), $label)
    }
    Write-Host $(if ($japanese) { '[0] 終了' } else { '[0] Exit' })
    $pick = Read-Host $(if ($japanese) { '番号を入力してください' } else { 'Select a number' })
    if ($null -eq $pick -or $pick -eq '0') { return }
    $index = 0
    if (![int]::TryParse($pick,[ref]$index) -or $index -lt 1 -or $index -gt $tools.Count) { continue }
    $name = $tools[$index - 1]
    $options = @()
    if ($japanese -and $name -eq 'Restore-Performance') {
        & (Join-Path $PSScriptRoot 'Restore-Menu.ps1')
        continue
    }
    if ($name -eq 'Login-Healer') {
        Write-Host $(if ($japanese) { '[1] 状態の確認  [2] 登録  [3] 今すぐ修復  [4] 登録の解除  [0] 戻る' } else { '[1] Status  [2] Install  [3] Repair now  [4] Uninstall  [0] Back' })
        $pick = Read-Host $(if ($japanese) { '番号を入力してください' } else { 'Select a number' })
        if ($pick -notmatch '^[1-4]$') { continue }
        $options = @(@('-Status','-Install','-Heal','-Uninstall')[[int]$pick - 1])
    }
    Start-Tool $name $options
}
