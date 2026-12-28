#Requires -Version 7.2
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('windows-x64','mac-arm64','distribution')][string]$Platform,
      [Parameter(Mandatory)][string]$Root,
      [Parameter(Mandatory)][ValidateSet('en','ja','zh-TW','jp','all')][string]$Language)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$source=(Resolve-Path -LiteralPath "$PSScriptRoot/../..").Path
$utf8=[Text.UTF8Encoding]::new($false,$true)
switch($Platform) {
    'windows-x64' {
        if($Language -notin @('en','ja','zh-TW')){throw 'Windows locale'}
        $items=[IO.File]::ReadAllLines("$source/gui/native/intl-files.inc") | ForEach-Object {
            if ($_ -cnotmatch '^"([A-Za-z0-9_./-]+)",$') {throw 'Invalid file list'}
            $Matches[1]
        }
        $target=$Root
    }
    'mac-arm64' {
        if($Language -ne 'jp'){throw 'Mac profile'}
        $items=[IO.File]::ReadAllLines("$source/tools/mac-test-kit/ReleaseFiles.txt")
        $target="$Root/Resources"
    }
    'distribution' {
        if($Language -ne 'all'){throw 'Distribution profile'}
        $items=@("Azur-Promilia-JP-v2.3.2-mac-arm64.zip","AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip",
            "AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip","AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip","SHA256SUMS.txt")
        $target=$Root
    }
}
$seen=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$revision=if($Platform -eq 'mac-arm64'){14}else{15}
$rows=@("AP-INTL-ES256-V1`t2.3.2`t$revision`t$Platform`t$Language")
foreach($rel in $items){
    if($rel -cnotmatch '^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*$' -or $rel -match '(^|/)\.{1,2}(/|$)' -or !$seen.Add($rel)){throw "Invalid path: $rel"}
    $path=$Root
    foreach($part in $rel.Split('/')){
        $path=Join-Path $path $part
        $file=Get-Item -LiteralPath $path -Force
        if($file.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Link: $rel"}
    }
    if($file.PSIsContainer -or $file.Length -gt 128MB){throw "Invalid file: $rel"}
    $hash=(Get-FileHash -Algorithm SHA256 -LiteralPath $file.FullName).Hash.ToLowerInvariant()
    $rows+=$rel+"`t"+$file.Length+"`t"+$hash
}
$data=$utf8.GetBytes(($rows -join "`n")+"`n")
if($data.Length -gt 32768){throw 'Manifest too large'}
$key=[Security.Cryptography.CngKey]::Open('ExpGiftia.AzurPromilia.International.Release.v1')
try{
    if($key.ExportPolicy -ne [Security.Cryptography.CngExportPolicies]::None){throw 'Unexpected key policy'}
    $blob=$key.Export([Security.Cryptography.CngKeyBlobFormat]::EccPublicBlob)
    $pin=[IO.File]::ReadAllText("$PSScriptRoot/intl-v1.pub").Trim()
    if($blob.Length -ne 72 -or [Convert]::ToBase64String([byte[]](@(4)+$blob[8..71])) -cne $pin){throw 'Publisher key mismatch'}
    $signer=[Security.Cryptography.ECDsaCng]::new($key)
    $hash=[Security.Cryptography.HashAlgorithmName]::SHA256
    $format=[Security.Cryptography.DSASignatureFormat]::IeeeP1363FixedFieldConcatenation
    $sig=$signer.SignData($data,$hash,$format)
    if($sig.Length -ne 64 -or !$signer.VerifyData($data,$sig,$hash,$format)){throw 'Failed to sign'}
    [IO.File]::WriteAllBytes("$target/Release.manifest",$data)
    [IO.File]::WriteAllBytes("$target/Release.manifest.sig",$sig)
    "Signed $Platform $Language $($items.Count) entries"
}finally{if($signer){$signer.Dispose()};$key.Dispose()}
