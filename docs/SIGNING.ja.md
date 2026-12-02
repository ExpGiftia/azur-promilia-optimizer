# 自己署名証明書の確認と信頼設定

**Windows の初期設定では、発行元が信頼されていないと表示される場合があります。** 配布ファイルには自己署名証明書を使用しています。本ツールは Windows の証明書の信頼設定を変更しません。

ご自身の Windows ユーザーアカウントでこの署名を信頼する場合は、証明書の SHA-256 を照合してから、必要に応じて手動でインポートしてください。

展開したフォルダーで PowerShell を開きます。SHA-256 が記載の値と完全に一致した場合にのみ、次に進んでください。

```powershell
Get-FileHash -LiteralPath '.\AzurPromilia-CodeSigning.cer' -Algorithm SHA256
```

**SHA-256** `281E42AD58BAC17DAD58DDD3B3B2CD06DCFF8AC18C953733686CC77A1021CE82`

この発行元を信頼する場合に限り、証明書をインポートしてください。現在のユーザーの「信頼されたルート証明機関」に追加され、同じ証明書で署名されたほかのファイルにも信頼設定が適用されます。

```powershell
Import-Certificate -FilePath '.\AzurPromilia-CodeSigning.cer' -CertStoreLocation 'Cert:\CurrentUser\Root'
```

スクリプトの署名状態を確認してください。組織のポリシーによって引き続きブロックされる場合は、管理者にお問い合わせください。

```powershell
Get-AuthenticodeSignature -LiteralPath '.\tools\Menu.ps1' | Format-List Status, StatusMessage, SignerCertificate
```

追加した信頼を取り消すには、次の拇印と一致する証明書を削除してください。

```powershell
Remove-Item -LiteralPath 'Cert:\CurrentUser\Root\5363DEB7FEFA6A34F4354A020887521F16FCDF34'
```

[Microsoft PowerShell signing documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_signing)
