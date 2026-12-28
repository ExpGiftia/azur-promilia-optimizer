"""Attach the locally built JP Wine runtime only to a brand new tool-owned profile."""
import hashlib
import os
import re
import shutil
import subprocess
import tarfile
import sys
import tempfile
from pathlib import Path
import plistlib

# Exact tested build. Never load a binary out of a downloaded profile on trust.
FILES = {
    "lib/wine/x86_64-unix/wine":"5dc2ac5328a10d79d067db2a3aacebd5e2d59637e55d87385f316eec36e9546e",
    "lib/wine/x86_64-unix/ntdll.so":"ea0e04e0e0c97c339e5e2d77e1fb675c2b5b4993a5828b697e3199804ccb3ed4",
    "lib/wine/x86_64-windows/winemac.drv":"9b6af3fe149cadcf71ac3a56a126e2eee31f3ff09dd4aa1f8228600ac669a087",
    "lib/wine/i386-windows/winemac.drv":"1104d175a68a2c24e11a8954f8f606ef4a1c8ff634ee50c2291c1e4285b7ef57",
    "lib/wine/x86_64-unix/winemetal.so":"e45f6c936ac61e241c40b86a49f1ac59706de68bb392b32d5be5b8e1ed585ca0",
    "lib/wine/x86_64-windows/d3d11.dll":"f7a88e0c970063bc5919966e6831ae24a000242c0e4591a2770a07c69ae72dbe",
    "lib/wine/x86_64-windows/dxgi.dll":"92ed6ac27f7c8de575aae0f947df63c7b006b8530ea6cec325f31711af5c21a2",
    "lib/dxmt/x86_64-windows/nvapi64.dll":"f8000da59564dfba5f38e72c919728e66eeb37e8ed8482e8b4005e2e24072ef5",
    "lib/dxmt/x86_64-windows/nvngx.dll":"fe7fbe6ce39b145039fc4da078958205d6909b2adda5cb0174bf5c8e65d4497c",
}

def require(ok):
    if not ok:
        raise ValueError("incompatible local runtime")

def regular(path):
    require(path.is_file() and not path.is_symlink())

SUPPORT = Path.home() / "Library/Application Support/AzurPromiliaJP"
ARCHIVE = "dxmt-v0.81.tar.gz"
DXMT_HASH = "476e59eccd974c3dc74510ea8a9d8d923684414ff1a67c3c76d919cc05eccbe3"
PAYLOAD = Path(__file__).resolve().parent / "WineFix"
PATCH = {"x86_64-unix/wine":"wine","x86_64-unix/ntdll.so":"ntdll.so",
         "x86_64-windows/winemac.drv":"x86_64.drv","i386-windows/winemac.drv":"i386.drv"}

def crossover(app):
    require(app == Path("/Applications/CrossOver.app"))
    require(plistlib.loads((app/"Contents/Info.plist").read_bytes())["CFBundleVersion"]=="26.3.0.39832")
    return app/"Contents/SharedSupport/CrossOver"

def block_for(dev,cx):
    require(dev.resolve()==dev and dev.is_relative_to(Path.home()))
    require(not any(c in str(dev) for c in '\n\r"\\$:'))
    return f'[Wine]\n"BinPath" = "{dev}/bin:{cx}/bin"\n"LibPath" = "{dev}/lib:{cx}/lib"'

def validate_files(dev):
    require(dev.stat().st_uid==os.getuid() and not dev.stat().st_mode & 0o022)
    for name, digest in FILES.items():
        p=dev/name
        regular(p)
        require(p.resolve().is_relative_to(Path.home()))
        require(hashlib.sha256(p.read_bytes()).hexdigest()==digest)

def provision(app,check_only=False):
    cx=crossover(app)
    dev=SUPPORT/"Wine-13/dev"
    block=block_for(dev,cx)
    if dev.exists():
        validate_files(dev)
        require((dev/"bin/wineloader").resolve()==dev/"lib/wine/x86_64-unix/wine")
        return block
    for rel,filename in PATCH.items():
        require(hashlib.sha256((PAYLOAD/filename).read_bytes()).hexdigest()==FILES["lib/wine/"+rel])
    ar=next((p for p in (SUPPORT/ARCHIVE,Path.home()/"Downloads"/ARCHIVE)
             if p.is_file() and not p.is_symlink()),None)
    if ar is None or hashlib.sha256(ar.read_bytes()).hexdigest()!=DXMT_HASH:
        raise FileNotFoundError(ARCHIVE)
    if check_only:
        return block
    dev.parent.mkdir(parents=True,exist_ok=True,mode=0o700)
    with tempfile.TemporaryDirectory(dir=dev.parent) as tmp:
        stage=Path(tmp)/"dev"
        (stage/"lib").mkdir(parents=True)
        (stage/"bin").mkdir()
        subprocess.run(["/bin/cp","-cRp",str(cx/"lib/wine"),str(stage/"lib/wine")],check=True)
        for rel,filename in PATCH.items():
            dst=stage/"lib/wine"/rel
            require(dst.resolve()==dst)
            dst.unlink(missing_ok=True)
            shutil.copyfile(PAYLOAD/filename,dst)
            dst.chmod(0o755 if "unix/" in rel else 0o644)
        with ar.open("rb") as f:
            require(hashlib.sha256(f.read()).hexdigest()==DXMT_HASH)
            f.seek(0)
            with tarfile.open(fileobj=f,mode="r:gz") as tg:
                for a in ("x86_64-windows","i386-windows","x86_64-unix"):
                    files=["winemetal.so"] if a.endswith("unix") else ["d3d10core.dll","d3d11.dll","dxgi.dll","winemetal.dll"]
                    if a=="x86_64-windows":
                        files+=["nvapi64.dll","nvngx.dll"]
                    for name in files:
                        member=tg.getmember("v0.81/"+a+"/"+name)
                        require(member.isfile())
                        src=stage/"lib/dxmt"/a/name
                        src.parent.mkdir(parents=True,exist_ok=True)
                        with tg.extractfile(member) as data,src.open("xb") as dst:
                            shutil.copyfileobj(data,dst)
                        if not name.startswith("nv"):
                            dest=stage/"lib/wine"/a/name
                            require(dest.resolve()==dest)
                            dest.unlink(missing_ok=True)
                            shutil.copyfile(src,dest)
                            dest.chmod(0o755)
        (stage/"bin/wineloader").symlink_to("../lib/wine/x86_64-unix/wine")
        for name in ("lib64","share"):
            (stage/name).symlink_to(cx/name)
        validate_files(stage)
        for name in ("wine","ntdll.so"):
            subprocess.run(["/usr/bin/codesign","--verify","--strict",str(stage/"lib/wine/x86_64-unix"/name)],check=True)
        stage.rename(dev)
    return block

def verify(source, app):
    config = source / "cxbottle.conf"
    regular(config)
    require(source.is_absolute() and source.resolve() == source)
    cx = crossover(app)
    text = config.read_text()
    match = re.findall(r'^"BinPath" = "(/[^":\n]+?)/bin:', text, re.M)
    require(len(match) == 1)
    dev = Path(match[0])
    require(dev.resolve() == dev and dev.is_relative_to(Path.home()) and dev.name=="dev")
    block = block_for(dev,cx)
    require(text.rstrip().endswith(block) and len(re.findall(r'(?im)^\s*"(?:bin|lib)path"\s*=',text))==2)
    require((dev/"bin/wineloader").resolve()==dev/"lib/wine/x86_64-unix/wine")
    require(os.access(dev/"bin/wineloader",os.X_OK))
    validate_files(dev)
    return block

def install(dest, block):
    require(dest.is_absolute() and dest.resolve()==dest and
            re.fullmatch(r"PromiliaJP-FX-[a-f0-9]{10}-[MS](192|96)-W13",dest.name))
    require(not os.path.lexists(dest/".jp-fx-v1") and not os.path.lexists(dest/"drive_c/YostarGames"))
    conf = dest/"cxbottle.conf"
    regular(conf)
    old=conf.read_bytes()
    require(not re.search(rb'(?im)^\s*"(?:Bin|Lib)Path"\s*=',old))
    with (dest/"cxbottle.conf.before-W13").open("xb") as backup:
        backup.write(old)
    fd,tmp=tempfile.mkstemp(dir=dest)
    try:
        with os.fdopen(fd,"wb") as f:
            f.write(old+b"\n"+block.encode()+b"\n")
        require(conf.read_bytes()==old and not conf.is_symlink())
        os.replace(tmp,conf)
    finally:
        Path(tmp).unlink(missing_ok=True)

if __name__ == "__main__":
    os.umask(0o077)
    try:
        mode, donor, app, *args = sys.argv[1:]
        if mode=="preflight":
            provision(Path(app),check_only=True)
        elif mode=="install":
            install(Path(args[0]),provision(Path(app)))
        elif mode=="compare":
            verify(Path(args[0]),Path(app))
        else:
            require(mode=="check" and not args)
            verify(Path(donor),Path(app))
        print("WINE_JP_OK")
    except (ValueError, OSError, KeyError, IndexError):
        sys.exit("JP Wine runtime or profile does not match the tested build")
