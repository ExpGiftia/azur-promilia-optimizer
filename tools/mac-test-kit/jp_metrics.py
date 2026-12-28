"""JP diagnostics. Store numeric frame intervals, not stderr, URLs or screen contents."""
import collections
import csv
import datetime
import hashlib
import json
import math
import os
import platform
from pathlib import Path
import queue
import re
import subprocess
import sys
import threading
import time
import jp_session as jp

def digest(p):
    h=hashlib.sha256()
    with p.open("rb") as f:
        for data in iter(lambda:f.read(1024*1024),b""):
            h.update(data)
    return h.hexdigest()

def record(path, obj):
    tmp=path.with_suffix(".tmp")
    with tmp.open("x",encoding="utf8") as f:
        json.dump(obj,f,ensure_ascii=False,allow_nan=False)
    tmp.replace(path)

def cache_dirs(bottle,backend):
    users=bottle/"drive_c/users"
    if users.is_dir() and not users.is_symlink():
        for u in sorted(users.iterdir()):
            if u.is_symlink() or not u.is_dir():
                continue
            p=u/"AppData/Local/Temp/YostarJP/AzurPromiliaJP/ShaderProgramCodeCache"
            yield "unity",p,bottle
    if backend=="dxmt":
        root=jp.command("/usr/bin/getconf","DARWIN_USER_CACHE_DIR").strip()
        if Path(root).is_absolute():
            base=Path(root).resolve()
            yield "dxmt",base/"dxmt/AzurPromiliaJP.exe",base

def snapshot(dirs,full=True):
    result={}
    for name,path,base in dirs:
        group=result.setdefault(name,{"files":{},"errors":0})
        try:
            if not path.is_relative_to(base) or path.resolve()!=path or not path.is_dir():
                if os.path.lexists(path) or path.resolve()!=path:
                    group["errors"]+=1
                continue
            def walk_error(_):
                group["errors"]+=1
            for folder,sub,files in os.walk(path,onerror=walk_error):
                sub[:]=[s for s in sub if not (Path(folder)/s).is_symlink()]
                for file in files:
                    if name=="unity" and not file.casefold().endswith(".spcb"):
                        continue
                    if name=="dxmt" and (not re.fullmatch(r"shaders_\d+\.db(?:-wal)?",file) or Path(folder)!=path):
                        continue
                    p=Path(folder)/file
                    try:
                        if p.is_symlink() or not p.is_file() or p.resolve()!=p:
                            group["errors"]+=1
                            continue
                        def attrs():
                            st=p.stat()
                            return [st.st_size,st.st_mtime_ns,st.st_ino,st.st_ctime_ns]
                        t=attrs()
                        if full:
                            h=digest(p)
                            if t!=attrs():
                                group["errors"]+=1
                                continue
                            t.append(h)
                        ident=hashlib.sha256(str(p.relative_to(base)).encode()).hexdigest()
                        group["files"][ident]=t
                    except OSError:
                        group["errors"]+=1
        except (OSError,RuntimeError):
            group["errors"]+=1
    return result

def compare(old,new):
    out={}
    for k in sorted(set(old)|set(new)):
        if k not in old or k not in new or old[k]["errors"] or new[k]["errors"]:
            out[k]={"state":"unknown"}
            continue
        a,b=old[k]["files"],new[k]["files"]
        delta=collections.Counter(added=len(b.keys()-a.keys()),removed=len(a.keys()-b.keys()),
                                  unchanged=0,metadata_only=0,content_changed=0)
        for key in a.keys()&b.keys():
            x,y=a[key],b[key]
            delta["unchanged" if x==y else "metadata_only" if x[4]==y[4] else "content_changed"]+=1
        out[k]=dict(delta,state="compared" if a or b else "empty")
    return out

def metadata(snap):
    return {k:{"files":{p:x[:4] for p,x in v["files"].items()},"errors":v["errors"]} for k,v in snap.items()}

def version(bottle,root,route):
    # Never compare a different installation or a different selected graphics profile.
    h=hashlib.sha256()
    h.update(str((str(bottle),route,platform.release())).encode())
    for name in [jp.GAME,"AZUPRO_JP/GameAssembly.dll","AZUPRO_JP/UnityPlayer.dll",
                 "AZUPRO_JP/AzurPromiliaJP_Data/globalgamemanagers"]:
        f=root/name
        if f.is_file() and f.resolve()==f:
            s=f.stat()
            h.update(str((name,s.st_size,s.st_mtime_ns)).encode())
            if name==jp.GAME:
                h.update(digest(f).encode())
    return h.hexdigest()

def prepare(bottle,out,route):
    root=jp.jp_root(bottle)
    ps=jp.command("/bin/ps","-Aww","-o","comm=") if sys.platform=="darwin" else "fixture"
    if not ps or jp.GAME.casefold() in ps.replace(chr(92),"/").casefold():
        raise RuntimeError("Cannot take a pre-launch snapshot with the game running")
    key=version(bottle,root,route)
    out.mkdir(mode=0o700,parents=True,exist_ok=False)
    before=snapshot(cache_dirs(bottle,route.split()[0]))
    old=out.parent/(key+".json")
    results={"route":route,"state":"ready","key":key,"previous_exit_to_start":None,
             "game_fps":None,"p99_ms":None,"frame_count":0}
    if old.is_file() and not old.is_symlink():
        try:
            prior=json.loads(old.read_text())
            if prior["key"]==key:
                results["previous_exit_to_start"]=compare(prior["cache"],before)
        except (ValueError,KeyError,OSError,TypeError,IndexError):
            results["previous_invalid"]=True
    record(out/"before.json",before)
    record(out/"result.json",results)
    return results

# Console and unified log use the same Apple Metal HUD CSV. Match the specific game PID.
def parse_hud(line,allowed):
    if "metal-hud:" not in line.lower():
        return None
    try:
        if line.startswith("{"):
            doc=json.loads(line)
            pid=int(doc["processID"])
            msg=doc["eventMessage"]
        else:
            match=re.search(r"\[(\d+):[0-9a-fA-F]+\]",line)
            if not match:
                return None
            pid=int(match[1])
            msg=line
        if pid not in allowed:
            return None
        csvtext=re.split("metal-hud:",msg,flags=re.I)[-1].strip().rstrip(",")
        items=csvtext.split(",")
        if len(items)<5 or len(items)%2!=1 or len(items)>8195:
            return None
        first=int(items[0])
        numbers=list(map(float,items[1:]))
        if first<0 or not all(math.isfinite(x) for x in numbers):
            return None
        return pid,first,[(ms,gpu) for ms,gpu in zip(numbers[2::2],numbers[3::2])]
    except (KeyError,TypeError,ValueError,AttributeError):
        return None

class Frames:
    def __init__(self, file):
        self.writer=csv.writer(file)
        self.writer.writerow(["pid","first_seen_utc","frame","present_ms","gpu_ms"])
        self.last={}
        self.values=[]
        self.gaps=0
        self.invalid=0
    def emit(self,row):
        if row is None:
            return
        pid,first,fr=row
        stamp=datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="milliseconds")
        for i,(ms,gpu) in enumerate(fr,first):
            prev=self.last.get(pid,i-1)
            if i<=prev:
                continue
            self.gaps+=i-prev-1
            self.last[pid]=i
            if ms<=0 or ms>60000 or gpu<0:
                self.invalid+=1
                continue
            self.values.append(ms)
            self.writer.writerow([pid,stamp,i,ms,gpu])

    def summary(self):
        n=len(self.values)
        a=sorted(self.values)
        def percentile(p):
            return a[math.ceil(p*n)-1] if n else None
        return {"source":"Metal HUD present intervals","game_fps":round(1000*n/sum(a),3) if n else None,
                "p50_ms":percentile(.50),"p95_ms":percentile(.95),"p99_ms":percentile(.99),
                "frame_count":n,"skipped_ids":self.gaps,"invalid_intervals":self.invalid,
                "over_33ms":sum(x>1000/30 for x in a)}

def feed(stream,pending):
    for line in stream:
        if "metal-hud:" in line.lower() and len(line)<100000:
            try:
                pending.put_nowait(line)
            except queue.Full:
                pass

def run(bottle,out,cmd):
    root=jp.jp_root(bottle)
    logs=jp.Logs(bottle,root)
    result=json.loads((out/"result.json").read_text())
    dirs=list(cache_dirs(bottle,result["route"].split()[0]))
    before=json.loads((out/"before.json").read_text())
    last=metadata(before)
    pending=queue.Queue(maxsize=256)
    env=dict(os.environ,MTL_HUD_ENABLED="1",MTL_HUD_LOG_ENABLED="1")
    # Yostar's Electron runtime can fail in uv_pipe_open on a Wine stderr pipe.
    # Leave all launcher handles as null devices and observe the HUD separately.
    game=subprocess.Popen(cmd,env=env,stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,
                          stderr=subprocess.DEVNULL)
    log=None
    try:
        log=subprocess.Popen(["/usr/bin/log","stream","--level","info","--style","ndjson",
                             "--predicate",'eventMessage CONTAINS[c] "metal-HUD:"'],
                             stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True,errors="replace")
        threading.Thread(target=feed,args=(log.stdout,pending),daemon=True).start()
    except OSError:
        pass
    started=time.monotonic()
    last_cache=started
    active=False
    missing=0
    last_summary=0
    prev=set()
    with (out/"frames.csv").open("x",newline="") as f,(out/"session.jsonl").open("x") as samples:
        frames=Frames(f)
        try:
            while time.monotonic()-started<14400:
                pids=set()
                stats=jp.processes(jp.command("/bin/ps","-Aww","-o","pid=,pcpu=,rss=,comm="),root,pids)
                if pids:
                    active=True
                missing=missing+1 if active and stats and not pids else 0
                while not pending.empty():
                    frames.emit(parse_hud(pending.get_nowait(),pids|prev))
                prev=pids
                sample={"seconds":round(time.monotonic()-started,2),"processes":stats,
                        "system":jp.system(),"log_delta":logs.poll(),"frame_count":len(frames.values)}
                if time.monotonic()-last_cache>=15:
                    now=snapshot(dirs,False)
                    sample["cache_metadata_changed"]={k:now.get(k)!=last.get(k) for k in set(now)|set(last)}
                    last=now
                    last_cache=time.monotonic()
                print(json.dumps(sample),file=samples,flush=True)
                f.flush()
                result["state"]="sampling" if pids else "waiting"
                result["frame_count"]=len(frames.values)
                if time.monotonic()-last_summary>15 and len(frames.values):
                    result.update(frames.summary())
                    last_summary=time.monotonic()
                if missing>=3:
                    result["state"]="game_ended"
                    break
                if (out/"stop").exists() or (game.poll() is not None and not pids and not active):
                    result["state"]="stopped"
                    break
                record(out/"result.json",result)
                time.sleep(3)
            else:
                result["state"]="timeout"
        finally:
            if log and log.poll() is None:
                log.terminate()
            result.update(frames.summary())
            record(out/"result.json",result)
        if result["state"]=="game_ended":
            after=snapshot(dirs)
            record(out/"after.json",after)
            result["launch_to_exit"]=compare(before,after)
            key=result["key"]
            if (version(bottle,root,result["route"])==key and after
                and not any(x["errors"] for x in after.values())):
                record(out.parent/(key+".json"),{"key":key,"cache":after})
            else:
                result["baseline_not_saved"]=True
            record(out/"result.json",result)
    return game.wait()

if __name__=="__main__":
    os.umask(0o077)
    mode,b,folder,*args=sys.argv[1:]
    if mode=="prepare":
        prepare(Path(b).resolve(),Path(folder),args[0])
    elif mode=="run":
        sys.exit(run(Path(b).resolve(),Path(folder),args))
    else:
        sys.exit(2)
