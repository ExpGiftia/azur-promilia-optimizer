param([string]$Path)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Security
$bytes=[IO.File]::ReadAllBytes($Path)
$pe=[BitConverter]::ToInt32($bytes,60)
$opt=$pe+24
$magic=[BitConverter]::ToUInt16($bytes,$opt)
$dirs=if($magic -eq 0x20b){$opt+112}elseif($magic -eq 0x10b){$opt+96}else{throw 'Unknown PE format'}
$security=$dirs+8*4
$offset=[BitConverter]::ToUInt32($bytes,$security);$length=[BitConverter]::ToUInt32($bytes,$security+4)
if($offset -eq 0 -or $length -lt 8 -or ($offset+$length) -gt $bytes.Length){throw 'Missing certificate table'}
$certLength=[BitConverter]::ToUInt32($bytes,[int]$offset)
if($certLength -lt 8 -or $certLength -gt $length){throw 'Invalid certificate length'}
$cmsBytes=New-Object byte[] ($certLength-8);[Array]::Copy($bytes,[int]$offset+8,$cmsBytes,0,$cmsBytes.Length)
$cms=New-Object System.Security.Cryptography.Pkcs.SignedCms;$cms.Decode($cmsBytes);$cms.CheckSignature($true)
$sha=[Security.Cryptography.SHA256]::Create()
try {
 $sha.TransformBlock($bytes,0,$opt+64,$null,0)|Out-Null
 $start=$opt+68;$sha.TransformBlock($bytes,$start,$security-$start,$null,0)|Out-Null
 $start=$security+8;$sha.TransformBlock($bytes,$start,[int]$offset-$start,$null,0)|Out-Null
 $start=[int]($offset+$length);$sha.TransformFinalBlock($bytes,$start,$bytes.Length-$start)|Out-Null
 $digest=$sha.Hash
} finally {$sha.Dispose()}
$content=$cms.ContentInfo.Content;$found=$false
for($i=0;$i -le $content.Length-$digest.Length;$i++){$equal=$true;for($j=0;$j -lt $digest.Length;$j++){if($content[$i+$j] -ne $digest[$j]){$equal=$false;break}};if($equal){$found=$true;break}}
if(-not $found){throw 'PE digest does not match signed content'}
Write-Host 'Authenticode CMS signature and PE SHA-256 digest verified; certificate trust checked separately.'
