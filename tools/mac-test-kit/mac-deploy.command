#!/usr/bin/perl
# Azur Promilia International / JP - v2.3.0-mac-beta.7
use strict;
use FindBin qw($RealBin);
use warnings;
use Digest::SHA;
use Cwd qw(realpath);
use File::Path qw(make_path);
use File::Temp qw(tempfile);
use Fcntl qw(:flock);
use Getopt::Long qw(GetOptions);
use POSIX qw(strftime);
$|=1;
umask 0077;
$ENV{PATH}='/usr/bin:/bin:/usr/sbin:/sbin';
delete @ENV{qw(CX_BOTTLE_PATH CX_BOTTLE CX_ROOT CX_INITIALIZED WINEPREFIX WINEDLLOVERRIDES DXMT_CONFIG DXMT_CONFIG_FILE CX_GRAPHICS_BACKEND CX_ENV DXMT_SHADER_CACHE_PATH)};
my $api='dxmt';
my ($existing,$launch);
my ($source,$app,$check,$deploy,$remove,$report,$help);
GetOptions('backend=s'=>\$api,'existing=s'=>\$existing,'launch'=>\$launch,'source=s'=>\$source,'app=s'=>\$app,'check'=>\$check,'deploy-only'=>\$deploy,
           'remove'=>\$remove,'report'=>\$report,'help'=>\$help) or die "Use --help.\n";
die "Use one mode at a time.\n" if @ARGV || (grep {$_} ($check,$deploy,$remove,$report,$launch))>1;
die "Choose DXMT or D3DMetal.\n" unless $api eq 'dxmt' || $api eq 'd3dmetal';
die "Existing bottles support only Check, Report or Launch.\n"
 if defined $existing && ((!$check && !$report && !$launch) || !length($existing) || $existing =~ m{^\.|[/\\\x00-\x1f\x7f]});
if ($help) {
 print "mac-deploy.command [--backend dxmt|d3dmetal] [--existing NAME] [--launch | --check | --deploy-only | --report | --remove] [--app /path/CrossOver.app] [--source /path/YostarGames-JP]\n";
 exit;
}
my $home=$ENV{HOME};
die "Please run as your regular Mac account.\n" unless $> && defined $home && $home =~ m{^/} && -d $home;
my $root="$home/Library/Application Support/CrossOver/Bottles";
my $name=$existing // 'AzurPromilia-JP-beta.7';
my $b="$root/$name";
my $marker='.ap-jp-kit-2.3.0-beta.7';
my $game='AZUPRO_JP';
my $launcher='AZUPRO_JP_Gamelauncher';
my $play="$game/AzurPromiliaJP.exe";
my $start="$launcher/$launcher.exe";
my $c="$b/drive_c";
sub readfile {
 my ($p)=@_; die "Expected a regular file.\n" unless -f $p && !-l $p;
 open my $f,'<',$p or die "Could not read file: $!\n"; local $/; return scalar <$f>;
}
sub writefile {
 my ($file,$txt)=@_;
 my ($f,$tmp)=tempfile('.ap-jp-XXXXXX',DIR=>$b,UNLINK=>1);
 print {$f} $txt or die "Write failed: $!\n";
 close $f or die "Write failed: $!\n";
 rename $tmp,$file or die "Could not commit configuration: $!\n";
}
sub get {
 open my $f,'-|',@_ or die "Could not run $_[0].\n";
 local $/;my $s=<$f>//'';close $f or die "Check failed: $_[0].\n";
 $s=~s/\s+\z//;return $s;
}
sub digest {
 my ($p)=@_;
 open my $f,'<',$p or die "Cannot read game file.\n";
 return Digest::SHA->new(256)->addfile($f)->hexdigest;
}
sub ready {
 if (defined $existing) {
  return -d $b && !-l $b && -d $c && !-l $c && -f "$c/$play" && -f "$c/$start" &&
    !-l "$c/$game" && !-l "$c/$launcher" && !-l "$b/cxbottle.conf" && -f "$b/cxbottle.conf";
 }
 return -d $b && !-l $b && -f "$b/$marker" && readfile("$b/$marker") eq "$name\n";
}
sub stop_busy {
 my $busy=qr{(?:^|/)(?:wineserver(?:64)?|wine(?:64)?-preloader)$|(?:AzurPromiliaJP|AZUPRO_JP_Gamelauncher)\.exe$}mi;
 for my $try (0..10) {
  return if get('/bin/ps','-axo','comm=') !~ $busy;
  print "Waiting for Wine to finish...\n" if !$try;
  sleep 1 if $try<10;
 }
 die "Close all Wine games and quit their bottles, then retry.\n";
}
sub trash {
 my ($folder)=@_;
 my $dst="$home/.Trash/$name-".strftime('%Y%m%d-%H%M%S',localtime)."-".$$;
 die "Could not move the test bottle to Trash. Keep the folder and check permissions.\n"
  unless -d "$home/.Trash" && !-l "$home/.Trash" && !-e $dst && !-l $dst && rename($folder,$dst);
 print "Moved only the dedicated test bottle to Trash.\n";
}
my $ram=int(get('/usr/sbin/sysctl','-n','hw.memsize')/1073741824);
my ($w,$h)= $ram<16 ? (854,480) : (1280,720);
sub pressure {return get('/usr/sbin/sysctl','-n','kern.memorystatus_vm_pressure_level')}
print "Azur Promilia JP | v2.3.0-mac-beta.7 | $ram GiB\n";
sub cache_report {
 my ($path,$suffix,$label)=@_;
 return print "$label: no directory\n" if !-d $path || -l $path;
 opendir(my $dh,$path) or return print "$label: unavailable\n";
 my ($n,$bytes)=(0,0);
 while (defined(my $f=readdir($dh))) {
  next unless $f=~$suffix && !-l "$path/$f" && -f "$path/$f";
  my $size=-s "$path/$f"; next unless defined $size;
  $bytes+=$size; ++$n;
 }
 closedir $dh;
 printf "%s: %d files, %.2f MiB\n",$label,$n,$bytes/1048576;
}
die "This bottle cannot be used.\n" if -l $root || -l $b || -l $c;
die "The existing JP bottle is missing or incomplete.\n" if defined $existing && !ready();
if ($report) {
 my $cache=get('/usr/bin/getconf','DARWIN_USER_CACHE_DIR');
 cache_report("$cache/dxmt/AzurPromiliaJP.exe",qr/^shaders_\d+\.db(?:-wal)?$/,'DXMT per-executable DB and WAL');
 if (ready()) {
  cache_report("$c/users/crossover/AppData/Local/Temp/YostarJP/AzurPromiliaJP/ShaderProgramCodeCache",qr/\.spcb$/i,'JP Unity SPCB');
  cache_report("$b/.dxmt-snapshots",qr/\.sqlite$/,'Local DXMT snapshots');
 }
 print "macOS: ",get('/usr/bin/sw_vers','-productVersion'),"\nChip: ",get('/usr/sbin/sysctl','-n','machdep.cpu.brand_string'),"\n";
 print "Memory pressure now (1 normal, 2 warning, 4 critical): ",pressure(),"\n",get('/usr/sbin/sysctl','vm.swapusage'),"\n";
 print "Selected bottle: ",(ready()?'found':'not found'),"\n";
 my $log="$c/users/crossover/AppData/LocalLow/YostarJP/AzurPromiliaJP/Player.log";
 my $web="$c/$game/AzurPromiliaJP_Data/Plugins/x86_64/VuplexWebViewChromium/log-chromium.txt";
 if (ready() && -f $web && !-l $web) {
  open my $wf,'<',$web or die "Cannot read Chromium log.\n";
  my ($surface,$busy)=(0,0);
  while (<$wf>) { ++$surface if /Unable to initialize SkSurface/; ++$busy if /Already being accessed for write/ }
  print "Last Chromium log: SkSurface errors $surface, shared-image conflicts $busy.\n";
 }
 if (ready() && -f $log && !-l $log) {
  open my $f,'<',$log or die "Cannot read Player.log.\n";
  my ($audio,$memory,$exceptions,$writes,$kcp,$crashes)=(0,0,0,0,0,0);
  while(<$f>){++$audio if /audio processing stalled/i; ++$memory if /out of memory|allocation failed/i; ++$exceptions if /NullReferenceException/; ++$writes if /for writing, GPU program cache entry will be missing/; ++$kcp if /OnKcpPreInGameTimeout/; ++$crashes if /Crash!!!/;}
  print "Latest Player.log keyword counts: audio stalls $audio, allocation errors $memory, null references $exceptions.\nCache write failures $writes, KCP timeouts $kcp, crash markers $crashes.\n";
 }
 print "No data uploaded. Use the feedback link to report these counts.\n";exit;
}
die "The destination is a link. No changes made.\n" if -l $root || -l $b;
if ($remove) {
 open my $remove_lock,'<',$root or die "Bottle folder unavailable.\n";
 flock($remove_lock,LOCK_EX|LOCK_NB) or die "Another deployment is busy.\n";
 die "No marked test bottle to remove.\n" unless ready();
 stop_busy();print "Move $name and all data inside this test copy to Trash? Type MOVE to confirm: ";
 exit unless (<STDIN>//'') eq "MOVE\n";
 stop_busy();die "Bottle changed.\n" unless ready();trash($b);exit;
}
die "Deploy the test bottle first.\n" if $launch && !ready();
die "A different or incomplete bottle already uses $name. No changes made.\n" if -e $b && !ready();
die "An Apple Silicon Mac is required.\n" unless get('/usr/sbin/sysctl','-n','hw.optional.arm64') eq '1';
if (!$app) {
 ($app)=grep {-d $_} ("/Applications/CrossOver.app","$home/Applications/CrossOver.app");
}
die "Install and open CrossOver once, or pass --app /path/to/CrossOver.app.\n" unless $app && -d $app;
$app=realpath($app);
my $plist="$app/Contents/Info.plist";
my $cx="$app/Contents/SharedSupport/CrossOver";
die "Select CrossOver.app with DXMT and a Windows 10 64-bit template.\n"
 unless get('/usr/bin/plutil','-extract','CFBundleIdentifier','raw',$plist) eq 'com.codeweavers.CrossOver'
 && -x "$cx/bin/cxbottle" && -x "$cx/bin/wine" && -f "$cx/lib/dxmt/x86_64-windows/d3d11.dll"
 && -d "$cx/share/crossover/bottle_templates/win10_64";
if ($api eq 'd3dmetal') {
 for my $component ('wine/x86_64-windows/d3d11.dll','wine/x86_64-unix/d3d11.so','external/D3DMetal.framework/Resources/Info.plist') {
  die "D3DMetal is unavailable in this CrossOver installation. Select DXMT.\n" unless -f "$cx/lib64/apple_gptk/$component";
 }
}
print "Selected session backend: $api. The default test bottle uses DXMT.\n";
print "CrossOver ",get('/usr/bin/plutil','-extract','CFBundleVersion','raw',$plist)," at $app\n";
print "Uses your installed runtime unchanged. Stock CrossOver may stop at Rosetta EmulateForward.\n";
sub validate {
 my ($folder)=@_;
 for my $item ($game,$launcher,"$game/AzurPromiliaJP_Data","$game/AntiCheatExpert"){
  die "Missing JP directory: $item. Select the parent of both JP folders.\n" unless -d "$folder/$item" && !-l "$folder/$item";
 }
 for my $item ($play,$start,"$game/GameAssembly.dll","$game/UnityPlayer.dll","$game/AzurPromiliaJPBase.dll"){
  my $f="$folder/$item";die "Missing or empty JP file: $item.\n" unless -f $f && -s _ && !-l $f;
 }
}
if (!ready()) {
 if (!$source) {
  ($source)=grep {-d "$_/$game" && -d "$_/$launcher"} ("$home/Downloads/YostarGames-JP","$home/Downloads/YostarGames");
  if (!$source && !$check && !$deploy && !$launch) {
   $source=get('/usr/bin/osascript','-e','POSIX path of (choose folder with prompt "Select the extracted folder containing AZUPRO_JP and AZUPRO_JP_Gamelauncher")');
  }
 }
 die "Select your extracted JP client with --source /path/to/YostarGames-JP.\n" unless $source && -d $source;
 $source=realpath($source);
 $source=~s{/(?:AZUPRO_JP|AZUPRO_JP_Gamelauncher)$}{};
 validate($source);
 print "Source: $source\n";
 my $parent=$root; $parent=~s{/[^/]+$}{} while $parent && !-d $parent;
 die "Keep both JP folders on the same local APFS volume as the bottle.\n" unless $parent
  && (stat("$source/$game"))[0]==(stat($parent))[0] && (stat("$source/$launcher"))[0]==(stat($parent))[0]
  && get('/bin/df','-T','apfs','-k',$parent)=~m{^/dev/}m;
 my $space=get('/bin/df','-Pk',$parent);
 die "Keep at least 12 GiB of free space for setup and updates.\n" unless $space=~/^\S+\s+\d+\s+\d+\s+(\d+)\s+\d+%/m && $1>=12*1024*1024;
 for my $item ($game,$launcher) {
  die "Please use a local, extracted game folder without links or special files.\n"
    if length get('/usr/bin/find',"$source/$item",'!','-type','f','!','-type','d','-print','-quit');
 }
 print "New test bottle: $name | DXMT | target ${w}x${h}, 30 FPS cap\n";
} else {
 validate($c);
 print "Existing test bottle found. Reusing it without replacing files.\n";
}
if ($check){print "Layout check passed. Game launch and compatibility remain untested.\n";exit}
die "Memory pressure is elevated. Wait and retry.\n" unless pressure() eq '1';
system('/usr/bin/arch','-x86_64','/usr/bin/true')==0 or die "Rosetta 2 is required.\n";
make_path($root,{mode=>0700}) unless -d $root;
open my $lock,'<',$root or die "Could not open the bottle directory.\n";
flock($lock,LOCK_EX|LOCK_NB) or die "Another deployment is busy.\n";
$ENV{CX_BOTTLE_PATH}=$root;
if (!ready()) {
 die "Bottle unavailable. Check setup.\n" if $launch || defined $existing;
 stop_busy(); die "Destination changed. Retry.\n" if -e $b || -l $b;
 my @hash=map {digest("$source/$_")} ($play,$start);
 print "Creating a new Windows 10 64-bit bottle. This may take a minute.\n";
 system("$cx/bin/cxbottle",'--bottle',$b,'--create','--template','win10_64',
        '--param','EnvironmentVariables:CX_GRAPHICS_BACKEND=dxmt','--param','EnvironmentVariables:WINEMSYNC=0',
        '--param','EnvironmentVariables:DXMT_CONFIG=d3d11.preferredMaxFrameRate = 30')==0
   or die "CrossOver could not create the test bottle. Inspect $name before retrying.\n";
 die "Unexpected CrossOver destination.\n" unless -d $c && !-l $b && !-l $c && -f "$b/cxbottle.conf";
 eval {
  my $conf=readfile("$b/cxbottle.conf");
  die "CrossOver did not accept the requested configuration.\n" unless
   $conf=~/^"CX_GRAPHICS_BACKEND"\s*=\s*"dxmt"\s*$/m && $conf=~/^"WINEMSYNC"\s*=\s*"0"\s*$/m &&
   $conf=~/^"DXMT_CONFIG"\s*=\s*"d3d11.preferredMaxFrameRate = 30"\s*$/m;
  my $reg=readfile("$b/user.reg");
  my $section='[Software\\\\YostarJP\\\\AzurPromiliaJP]';
  die "Template already has custom JP settings.\n" if index($reg,$section)>=0;
  $reg.="\n$section\n";
  my %set=('Fullscreen mode_h3630240806'=>3,'Resolution Use Native_h1405027254'=>0,
   'Resolution Height_h2627697771'=>$h,'Resolution Width_h182942802'=>$w,
   'Resolution Window Height_h1684712807'=>$h,'Resolution Window Width_h2524650974'=>$w);
  for my $key(sort keys %set){$reg.=sprintf("\"Screenmanager %s\"=dword:%08x\n",$key,$set{$key})}
  writefile("$b/user.reg",$reg);
  for my $item ($launcher,$game) {
   die "Unexpected existing directory.\n" if -e "$c/$item" || -l "$c/$item";
   print "Cloning $item on APFS...\n";
   system('/bin/cp','-cR',"$source/$item","$c/$item")==0 or die "Could not copy $item.\n";
  }
  validate($c);
  die "Executable verification failed.\n" unless digest("$c/$play") eq $hash[0] && digest("$c/$start") eq $hash[1];
  writefile("$b/$marker","$name\n");
  1;
 } or do {my $why=$@; warn $why;trash($b); die "Setup rolled back.\n"};
 print "Deployment verified. Both executable hashes match the source.\n";
}
print "In the JP launcher select the installed game at C:\\AZUPRO_JP. Do not reinstall.\n";
exit if $deploy;
if ($ram<16 && get('/bin/ps','-axo','comm=')=~m{(?:^|/)(?:winvm|qemu-system-[^/]+|vmware-vmx|prl_vm_app|VirtualBoxVM)$}mi){
 die "Setup is ready. Close the VM before opening the launcher on a low-memory Mac.\n";
}
unless ($launch) {
print "Open the official JP launcher from this test bottle? Only continue if you trust the source. [y/N] ";
exit unless (<STDIN>//'')=~/^y(?:es)?\s*$/i;
}
stop_busy(); die "Bottle changed.\n" unless ready();validate($c);die "Memory pressure is elevated. Retry later.\n" unless pressure() eq '1';
sub metal_cache {
 my ($action)=@_;
 my $helper="$RealBin/dxmt_cache.py";
 unless (-f $helper && !-l $helper && -x '/usr/bin/python3' &&
         -x '/usr/bin/xcode-select' && system('/bin/sh','-c','/usr/bin/xcode-select -p >/dev/null 2>&1')==0) {
  print "Optional snapshot helper unavailable. DXMT still uses its own cache.\n";
  return;
 }
 my $pid=fork();
 if (!defined $pid) {warn "Skipping optional cache operation.\n"; return}
 if (!$pid) {
  alarm 18;
  exec '/usr/bin/python3','-I','-B',$helper,$action,$b,"$cx/lib/dxmt","$b/.dxmt-snapshots";
  exit 1;
 }
 waitpid($pid,0);
 warn "Optional cache operation skipped. DXMT manages its own cache.\n" if $?;
}
metal_cache('restore') if $api eq 'dxmt' && !defined $existing;
print "Leave this window open while testing. Stop at the login screen.\n";
system("$cx/bin/wine",'--bottle',$b,'--env',"CX_GRAPHICS_BACKEND=$api",'--debugmsg','-all','--workdir',"$c/$launcher",
       '--wait-children','--',"C:\\$launcher\\$launcher.exe",'--disable-gpu')==0
 or die "The launcher closed with an error. See README.en.md.\n";
metal_cache('snapshot') if $api eq 'dxmt' && !defined $existing;
