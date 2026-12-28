"""Exercise released entry points on disposable local copies. No game, network, or update."""
from pathlib import Path
import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import statistics
import time

def check_windows_cli(exe, tampered):
    expected=13 if tampered else 0
    for flag in ("--self-check","--verify-package"):
        for spelling in (flag, '"'+flag+'"', flag+" ", '\t"'+flag+'"\t '):
            raw=f'"{exe}" '+spelling
            rc=subprocess.run(raw,executable=str(exe),timeout=15,creationflags=subprocess.CREATE_NO_WINDOW).returncode
            if rc!=expected: raise RuntimeError(f"{spelling!r}: got {rc}, expected {expected}")
        if not tampered:
            for arguments in ([flag,"extra"],[flag,""],[flag+"-other"]):
                rc=subprocess.run([str(exe),*arguments],timeout=15,creationflags=subprocess.CREATE_NO_WINDOW).returncode
                if rc!=87: raise RuntimeError(f"malformed arguments {arguments!r}: got {rc}")
    ps=Path(os.environ["SystemRoot"])/"System32/WindowsPowerShell/v1.0/powershell.exe"
    script=r"""
$ErrorActionPreference='Stop'
if ($PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1) {throw 'Windows PowerShell 5.1 required'}
foreach($arg in '--self-check','--verify-package'){
    $LASTEXITCODE=-1
    & $env:AP_TEST_OPTIMIZER $arg | Out-Null
    if($LASTEXITCODE -ne [int]$env:AP_TEST_RESULT){throw "$arg call operator exit $LASTEXITCODE"}
    $proc=Start-Process -FilePath $env:AP_TEST_OPTIMIZER -ArgumentList $arg -PassThru -Wait -WindowStyle Hidden
    if($proc.ExitCode -ne [int]$env:AP_TEST_RESULT){throw "$arg Start-Process exit $($proc.ExitCode)"}
}
"""
    subprocess.run([ps,"-NoProfile","-NonInteractive","-Command",script],
                   env={**os.environ,"AP_TEST_OPTIMIZER":str(exe),"AP_TEST_RESULT":str(expected)},
                   timeout=60,check=True,creationflags=subprocess.CREATE_NO_WINDOW)
    print(f"PASS Windows argv and PowerShell 5.1 call operator + Start-Process, both flags, expected {expected}",flush=True)

def run(root, foreign=None):
    mac = sys.platform == "darwin"
    args = dict(capture_output=True, timeout=20)
    if not mac:
        args["creationflags"] = subprocess.CREATE_NO_WINDOW
    source=root.resolve(strict=True)
    with tempfile.TemporaryDirectory(dir=source.parent, prefix="ap-check-") as temp:
        work=Path(temp).resolve()
        assert work.parent==source.parent and work.name.startswith("ap-check-")
        app=work/source.name
        shutil.copytree(source,app,symlinks=True)
        assert app.resolve().parent==work
        if mac:
            exe=app/"Contents/MacOS/JPDeployment"
            folder=app/"Contents/Resources"
            target=folder/"jp_wine.py"
        else:
            exe=app/"Optimizer.exe"
            folder=app
            target=app/"docs/bootcamp-capture.ps1"
        manifest=folder/"Release.manifest"
        signature=folder/"Release.manifest.sig"
        def check(name,good=False,flag="--self-check"):
            start=time.monotonic()
            code=subprocess.run([str(exe),flag],**args).returncode
            ms=(time.monotonic()-start)*1000
            expected=0 if good else (65 if mac else 13)
            if code!=expected:
                raise RuntimeError(f"{name}: expected {expected}, got {code}")
            print(f"PASS {name} exit={code}",flush=True)
            return ms
        warm=[check("intact",True) for i in range(3)]
        print(f"median elapsed incl process startup {statistics.median(warm):.1f} ms")
        if not mac: check_windows_cli(exe,False)
        revision=b"\t14\t" if mac else b"\t15\t"
        for name,path,replacement in [
            ("missing signature",signature,None),
            ("bad signature",signature,bytes(64)),
            ("signature trailing byte",signature,signature.read_bytes()+b"\0"),
            ("changed revision",manifest,manifest.read_bytes().replace(revision,b"\t13\t",1)),
            ("changed version",manifest,manifest.read_bytes().replace(b"2.3.2",b"2.3.1",1)),
            ("unlisted path in manifest",manifest,manifest.read_bytes()+b"../outside\n"),
            ("missing payload",target,None),
            ("same-size edit",target,bytes([target.read_bytes()[0]^1])+target.read_bytes()[1:]),
            ("truncated payload",target,target.read_bytes()[:-1]),
            ("appended byte",target,target.read_bytes()+b"\n"),
        ]:
            old=path.read_bytes()
            if replacement==old: raise AssertionError("empty fixture")
            if replacement is None: path.unlink()
            else: path.write_bytes(replacement)
            check(name)
            if name=="bad signature":
                check("non-GUI path refused",False,"--jp-check" if mac else "--ram-cache-smoke")
                if not mac: check_windows_cli(exe,True)
            path.write_bytes(old)
        if mac:
            data=target.read_bytes()
            target.write_bytes(data+b"\n")
            subprocess.run(["/usr/bin/codesign","--force","--sign","-","--timestamp=none",str(app)],check=True,**args)
            subprocess.run(["/usr/bin/codesign","--verify","--strict",str(app)],check=True,**args)
            check("changed payload with fresh ad hoc seal")
            target.write_bytes(data)
            subprocess.run(["/usr/bin/codesign","--force","--sign","-","--timestamp=none",str(app)],check=True,**args)
            outside=work/"other.py"
            outside.write_bytes(data)
            target.unlink()
            target.symlink_to(outside)
            check("symbolic link")
            target.unlink()
            target.write_bytes(data)
        else:
            if foreign:
                old=manifest.read_bytes(),signature.read_bytes()
                manifest.write_bytes((foreign/manifest.name).read_bytes())
                signature.write_bytes((foreign/signature.name).read_bytes())
                check("another language's correctly signed manifest")
                manifest.write_bytes(old[0])
                signature.write_bytes(old[1])
            cat=app/"SHA256SUMS.txt.p7s"
            data=cat.read_bytes()
            cat.write_bytes(data[:-1])
            check("damaged CMS")
            cat.write_bytes(data)
        check("restored",True)
if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("source",type=Path)
    p.add_argument("--foreign",type=Path)
    params=p.parse_args()
    run(params.source,params.foreign)
