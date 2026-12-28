"""Offline review of the v2.3.2 assets using a trusted copy of this verifier (Python + cryptography)."""
import argparse, base64, hashlib, stat, zipfile
from pathlib import Path
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import ec,utils
from cryptography.exceptions import InvalidSignature

PIN="BC5OsnBiToaXj1kcQZgafVPq520+cdEbrRlMnlZraeV7LxtfHgThNfftS2EfXwvAFzHFvm2c5AN4IifWEAlE8pg="
KEY=ec.EllipticCurvePublicKey.from_encoded_point(ec.SECP256R1(),base64.b64decode(PIN,validate=True))
SIG="Release.manifest.sig"
MAN="Release.manifest"
SUM="SHA256SUMS.txt"
MAC="Azur-Promilia-JP-v2.3.2-mac-arm64.zip"
WINDOWS={f"AzurPromilia-PC-Optimizer-GUI-v2.3.2-{l}.zip":l for l in ("en","ja","zh-TW")}
BASE=Path(__file__).resolve().parents[2]
def need(ok,reason):
    if not ok:
        raise ValueError(reason)
def digest(data):
    return hashlib.sha256(data).hexdigest()
def check(data,sig,platform,language,paths,read):
    need(len(sig)==64 and len(data)<=32768,"invalid signature or manifest size")
    der=utils.encode_dss_signature(int.from_bytes(sig[:32],"big"),int.from_bytes(sig[32:],"big"))
    KEY.verify(der,data,ec.ECDSA(hashes.SHA256()))
    revision=14 if platform=="mac-arm64" else 15
    expected=[f"AP-INTL-ES256-V1\t2.3.2\t{revision}\t{platform}\t{language}\n"]
    for path in paths:
        body=read(path)
        expected.append(f"{path}\t{len(body)}\t{digest(body)}\n")
    need(data=="".join(expected).encode("utf-8"),"file, version or profile mismatch")
def sums(raw,paths,read):
    expected={f"{digest(read(p))}  {p}" for p in paths}
    lines=raw.decode("ascii").splitlines()
    need(len(lines)==len(expected) and set(lines)==expected,"checksum mismatch")
def verify(folder):
    files=[MAC,*WINDOWS]
    def get(name):
        path=folder/name
        need(path.is_file() and not path.is_symlink() and path.stat().st_size<=128*1024**2,"file size or type")
        return path.read_bytes()
    need(set(p.name for p in folder.iterdir())==set([*files,SUM,SIG,MAN]),"unexpected release assets")
    check(get(MAN),get(SIG),"distribution","all",files+[SUM],get)
    sums(get(SUM),files,get)
    print("PASS publisher ECDSA over four complete ZIPs and SHA256SUMS.txt")
    for fn in files:
        with zipfile.ZipFile(folder/fn) as z:
            need(len(z.infolist())<100 and sum(i.file_size for i in z.infolist())<180*1024**2,"ZIP limits")
            names=set()
            for entry in z.infolist():
                name=entry.filename
                need(not stat.S_ISLNK(entry.external_attr>>16) and not name.startswith("/") and
                     ".." not in name.split("/") and "\\" not in name and ":" not in name,"path or link")
                if not entry.is_dir(): names.add(name)
            need(len({p.casefold() for p in names})==sum(not p.is_dir() for p in z.infolist()),"duplicate entry")
            need(z.testzip() is None,"CRC error")
            if fn==MAC:
                prefix="Azur Promilia JP.app/Contents/"
                listed=(BASE/"tools/mac-test-kit/ReleaseFiles.txt").read_text().splitlines()
                allow=listed+["Resources/"+x for x in (MAN,SIG,"AppIcon.icns")]+["MacOS/JPDeployment","_CodeSignature/CodeResources"]
                need(names=={prefix+p for p in allow},"unexpected Mac contents")
                read=lambda p:z.read(prefix+p)
                check(read("Resources/"+MAN),read("Resources/"+SIG),"mac-arm64","jp",listed,read)
                need(z.getinfo(prefix+"MacOS/JPDeployment").external_attr>>16 & 0o111,"Mac executable permission")
                for f in listed:
                    if f.startswith("Resources/WineFix/") and not f.endswith("WINE-NOTICE.md"):continue
                    src=BASE/"tools/mac-test-kit"/("使用说明.md" if f.endswith("README.zh-CN.md") else Path(f).name)
                    need(read(f)==src.read_bytes(),f"Mac source mismatch {f}")
            else:
                listed=[x[1:-2] for x in (BASE/"gui/native/intl-files.inc").read_text().splitlines()]
                need(names==set(listed+[MAN,SIG]),"unexpected Windows contents")
                check(z.read(MAN),z.read(SIG),"windows-x64",WINDOWS[fn],listed,z.read)
                sums(z.read(SUM),[f for f in listed if f not in (SUM,SUM+".p7s")],z.read)
                for f in listed:
                    if f.startswith("README") or f.startswith("RELEASE-NOTES"):
                        need(z.read(f)==(BASE/f.replace("README","RELEASE-NOTES")).read_bytes(),"stale notes")
                exe=z.read("Optimizer.exe")
                for f in ("gui/ram/RamCache.ps1","gui/ram/RamDyn.exe","gui/native/xxmi-manager.ps1","gui/native/dashboard.tsv"):
                    raw=(BASE/f).read_bytes()
                    if f.endswith("dashboard.tsv"):
                        raw=raw.replace(b"\r\n",b"\n").replace(b"\n",b"\r\n")
                    need(raw in exe,f"resource mismatch {f}")
            print("PASS",fn,len(names),"files")
if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("folder",type=Path)
    try:
        verify(parser.parse_args().folder)
    except InvalidSignature:
        raise SystemExit("Signature rejected")
