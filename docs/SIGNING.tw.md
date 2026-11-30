# 驗證及信任自我簽署憑證

**Windows 預設仍可能顯示發行者不受信任。** 這是自我簽署憑證的信任限制。工具不會變更 Windows 憑證的信任設定。

若要讓目前的 Windows 使用者信任此簽章，請先核對憑證的 SHA-256，再視需要手動匯入。

在解壓縮後的資料夾開啟 PowerShell。只有 SHA-256 與下方的值完全相符時才繼續。

```powershell
Get-FileHash -LiteralPath '.\AzurPromilia-CodeSigning.cer' -Algorithm SHA256
```

**SHA-256** `281E42AD58BAC17DAD58DDD3B3B2CD06DCFF8AC18C953733686CC77A1021CE82`

只有在你決定信任此發行者時才匯入憑證。這會將憑證加入目前使用者的受信任根憑證存放區，也會影響以同一張憑證簽署的其他檔案。

```powershell
Import-Certificate -FilePath '.\AzurPromilia-CodeSigning.cer' -CertStoreLocation 'Cert:\CurrentUser\Root'
```

檢查指令碼的簽章狀態。若組織原則仍封鎖執行，請聯絡系統管理員。

```powershell
Get-AuthenticodeSignature -LiteralPath '.\tools\Menu.ps1' | Format-List Status, StatusMessage, SignerCertificate
```

若要撤銷新增的信任，請移除指紋完全相符的憑證。

```powershell
Remove-Item -LiteralPath 'Cert:\CurrentUser\Root\5363DEB7FEFA6A34F4354A020887521F16FCDF34'
```

[Microsoft PowerShell signing documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_signing)
