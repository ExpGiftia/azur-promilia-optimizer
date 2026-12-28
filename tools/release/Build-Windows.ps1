#Requires -Version 7.2
# Local publisher job only. The normal source build and CI do not access the signing key.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Output)
$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath "$PSScriptRoot/../..").Path
if(Test-Path -LiteralPath $Output){throw 'Use a new output directory.'}
$dir=[IO.Directory]::CreateDirectory($Output).FullName
$thumb='5363DEB7FEFA6A34F4354A020887521F16FCDF34'
$cert=Get-Item -LiteralPath "Cert:/CurrentUser/My/$thumb"
if(!$cert.HasPrivateKey -or (Get-PfxCertificate "$root/AzurPromilia-CodeSigning.cer").Thumbprint -ne $thumb){throw 'Publisher mismatch'}
$tool=(Get-ChildItem 'C:/Program Files (x86)/Windows Kits/10/bin/*/x64/signtool.exe' | Sort-Object FullName | Select-Object -Last 1).FullName
if(!$tool){throw 'Missing SignTool'}
$files=Get-Content -LiteralPath "$root/gui/native/intl-files.inc" | ForEach-Object{
    if($_ -cnotmatch '^"([A-Za-z0-9_./-]+)",$' -or $Matches[1].Contains('..')){throw 'Unexpected path'}
    $Matches[1]
}
if($files.Count -ne 56){throw 'Unexpected package layout'}
$before=$env:CL
try {
  $env:CL='/DAP_SIGNED_RELEASE=1'
  foreach($lang in 'en','ja','zh-TW'){
    $stage=[IO.Directory]::CreateDirectory("$dir/stage/$lang").FullName
    & pwsh -NoProfile -ExecutionPolicy RemoteSigned -File "$root/gui/Build.ps1" -Language $lang -OutputDir $stage
    if($LASTEXITCODE){throw "Build $lang"}
    $exe="$stage/Optimizer.exe"
    if(![Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($exe)).Contains('AP-INTL-ES256-V1')){throw 'Development binary'}
    & $tool sign /sha1 $thumb /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 $exe
    if($LASTEXITCODE){throw 'EXE signing failed'}
    $pe=Get-AuthenticodeSignature -LiteralPath $exe
    # This cert is self-signed. Check the pinned signer without changing Windows trust.
    if($pe.SignerCertificate.GetCertHashString('SHA256') -cne '281E42AD58BAC17DAD58DDD3B3B2CD06DCFF8AC18C953733686CC77A1021CE82' -or !$pe.TimeStamperCertificate -or $pe.Status -notin 'Valid','UnknownError','NotTrusted'){throw 'Unexpected EXE signer or missing timestamp'}
    & "$PSScriptRoot/Test-PE.ps1" -Path $exe
    $lines=foreach($file in $files){
        if($file -in 'SHA256SUMS.txt','SHA256SUMS.txt.p7s'){continue}
        $path=Join-Path $stage $file
        if($file -ne 'Optimizer.exe'){
            $source=if($file.StartsWith('ram/')){"$root/gui/$file"}elseif($file.StartsWith('README')){"$root/"+$file.Replace('README','RELEASE-NOTES')}else{"$root/$file"}
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
            [IO.File]::Copy($source,$path,$false)
        }
        (Get-FileHash -LiteralPath $path).Hash.ToLowerInvariant()+'  '+$file
    }
    $cat="$stage/SHA256SUMS.txt"
    [IO.File]::WriteAllLines($cat,[string[]]$lines,[Text.UTF8Encoding]::new($false))
    $payload=[Security.Cryptography.Pkcs.ContentInfo]::new([IO.File]::ReadAllBytes($cat))
    $cms=[Security.Cryptography.Pkcs.SignedCms]::new($payload,$true)
    $signer=[Security.Cryptography.Pkcs.CmsSigner]::new($cert)
    $signer.DigestAlgorithm=[Security.Cryptography.Oid]::new('2.16.840.1.101.3.4.2.1')
    $cms.ComputeSignature($signer)
    $cms.CheckSignature($true)
    [IO.File]::WriteAllBytes("$cat.p7s",$cms.Encode())
    & "$PSScriptRoot/Sign-Release.ps1" -Root $stage -Platform windows-x64 -Language $lang
    $zip="$dir/AzurPromilia-PC-Optimizer-GUI-v2.3.2-$lang.zip"
    [IO.Compression.ZipFile]::CreateFromDirectory($stage,$zip)
    $check="$dir/extracted/$lang"
    [IO.Compression.ZipFile]::ExtractToDirectory($zip,$check)
    foreach ($flag in '--self-check','--verify-package','--ram-cache-smoke'){
        $proc=Start-Process -FilePath "$check/Optimizer.exe" -ArgumentList $flag -WindowStyle Hidden -PassThru
        if(!$proc.WaitForExit(30000)){ $proc.Kill();throw "Timeout $lang $flag" }
        if($proc.ExitCode -ne 0){throw "Failed $lang $flag exit $($proc.ExitCode)"}
        "PASS $lang $flag"
    }
  }
  foreach($lang in 'en','ja','zh-TW'){
    $other=if($lang -eq 'en'){'ja'}else{'en'}
    python -X utf8 "$PSScriptRoot/test_integrity.py" "$dir/extracted/$lang" --foreign "$dir/extracted/$other"
    if($LASTEXITCODE){throw "Regression $lang"}
  }
  'PASS Windows release packages'
}finally{$env:CL=$before}
