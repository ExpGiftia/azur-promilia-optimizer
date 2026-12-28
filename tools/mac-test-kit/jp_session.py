#!/usr/bin/env python3
"""Read-only JP session sampler. Run before pressing Start. Outputs counters only."""
import argparse
import collections
import datetime
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import time

GAME = "AZUPRO_JP/AzurPromiliaJP.exe"
LAUNCH = "AZUPRO_JP_Gamelauncher/AZUPRO_JP_Gamelauncher.exe"
WEB = "AZUPRO_JP/AzurPromiliaJP_Data/Plugins/x86_64/VuplexWebViewChromium"
LOGS = {
    "launcher": {
        "game_created": rb"\bgame process started successfully\b",
        "game_exited": rb"\bgame process exited\b",
    },
    "web": {
        "sk_surface_failure": rb"(?:fail|unable|cannot|couldn.t).*SkSurface|SkSurface.*(?:fail|unable|invalid)",
        "shared_image_write_conflict": rb"^(?=.*(?:shared.?image|BeginWriteAccess))(?=.*writ)(?=.*(?:already|conflict|concurrent|in use|in progress|while|overlap|active reader|active writer))",
        "renderer_crash_marker": rb"render(?:er)? process.*(?:crash|abnormal termination)|FATAL:",
    },
    "player": {
        "login_ret_marker": rb"\bLoginRet\b",
        "gateway_timeout": rb"\bOnKcpPreInGameTimeout\b",
        "webview_error": rb"(?:vuplex|webview).*(?:error|crash|exception|fail)",
        "out_of_memory": rb"out of memory|allocation failed",
        "crash_marker": rb"Crash!!!|access violation",
    },
}
MATCH = {kind: {key: re.compile(pat, re.I) for key, pat in items.items()}
         for kind, items in LOGS.items()}
MAX_DELTA = 4 * 1024 * 1024


def command(*args):
    try:
        return subprocess.check_output(args, stderr=subprocess.DEVNULL, timeout=3,
                                       text=True, errors="replace", env={"LC_ALL": "C", "PATH": "/usr/bin:/bin:/usr/sbin"})
    except (OSError, subprocess.SubprocessError):
        return ""


def under(path, root):
    return path.resolve().is_relative_to(root)


def jp_root(bottle):
    for suffix in ("drive_c/YostarGames", "drive_c"):
        root = bottle / suffix
        if all(under(root / f, bottle) and (root / f).is_file() for f in (GAME, LAUNCH)):
            return root
    raise ValueError("No JP launcher and game in this bottle")


class Tail:
    """Keep only an offset and a bounded partial line. Ignore existing content."""
    def __init__(self):
        self.identity = None
        self.position = 0
        self.partial = b""
        self.anchor = b""

    def poll(self, path, baseline=False):
        fd = os.open(path, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_NONBLOCK", 0))
        with os.fdopen(fd, "rb") as f:
            st = os.fstat(f.fileno())
            if not stat.S_ISREG(st.st_mode):
                raise ValueError("Not a regular log")
            identity = (st.st_dev, st.st_ino)
            if baseline:
                self.position = st.st_size
            else:
                replaced = identity != self.identity or st.st_size < self.position
                if not replaced and self.anchor:
                    f.seek(self.position - len(self.anchor))
                    replaced = f.read(len(self.anchor)) != self.anchor
                if replaced:
                    self.position = 0
                    self.partial = b""
            self.identity = identity
            truncated = st.st_size - self.position > MAX_DELTA
            if truncated:
                self.position = st.st_size - MAX_DELTA
                self.partial = b""
            f.seek(self.position)
            data = f.read(max(0, st.st_size - self.position))
            self.position = f.tell()
            f.seek(max(0, self.position - 64))
            self.anchor = f.read(min(self.position, 64))
            if truncated:
                data = data.partition(b"\n")[2]
            lines = (self.partial + data).split(b"\n")
            self.partial = lines.pop()[-8192:]
            return lines, len(data), truncated


class Logs:
    def __init__(self, bottle, root):
        self.bottle, self.root = bottle, root
        self.tails = {}
        self.poll(baseline=True)

    def poll(self, baseline=False):
        files = [(self.root / WEB / "log-chromium.txt", "web")]
        users = self.bottle / "drive_c/users"
        if under(users, self.bottle) and users.is_dir():
            for user in users.iterdir():
                files.append((user / "AppData/LocalLow/YostarJP/AzurPromiliaJP/Player.log", "player"))
                files.append((user / "AppData/Roaming/AZUPRO_JP_Gamelauncher/logs/running.log", "launcher"))
        stats = {k: {"files": 0, "bytes": 0, "errors": 0, "truncated": False,
                     "counts": dict.fromkeys(MATCH[k], 0)} for k in LOGS}
        for path, kind in files:
            val = stats[kind]
            try:
                if not under(path, self.bottle):
                    val["errors"] += 1
                    continue
                if not path.exists():
                    self.tails.pop(path, None)
                    continue
                tail = self.tails.setdefault(path, Tail())
                lines, size, truncated = tail.poll(path, baseline)
                val["files"] += 1
                val["bytes"] += size
                val["truncated"] |= truncated
                for key, pattern in MATCH[kind].items():
                    val["counts"][key] += sum(1 for line in lines if pattern.search(line[:16384]))
            except (OSError, ValueError):
                val["errors"] += 1
        return stats


def processes(output, root, game_ids=None):
    if not output.strip():
        return None
    # Match full paths only. Do not attribute another bottle's CPU time to this one.
    names = {(root / rel).as_posix().casefold(): role for rel, role in
             [(GAME, "game"), (LAUNCH, "yostar"), (WEB + "/Vuplex WebView.vuplex", "webview")]}
    totals = {role: collections.Counter(processes=0, cpu_pct=0.0, rss_kib=0)
              for role in names.values()}
    wine_names = {(drive + "/" + rel).casefold() for drive in ("C:", "C:/YostarGames")
                  for rel in (GAME, LAUNCH, WEB + "/Vuplex WebView.vuplex")}
    rows = []
    pending = {}
    for line in output.splitlines():
        fields = line.split(None, 3)
        if len(fields) != 4 or not fields[0].isdigit():
            continue
        path = fields[3].replace("\\", "/").casefold()
        if path in wine_names:
            pending[fields[0]] = path.rsplit("/", 1)[-1]
        rows.append((fields, path))
    resolved = {}
    if pending:
        # Different bottles can report an identical C: path. Match the mapped EXE.
        output = command("/usr/sbin/lsof", "-n", "-a", "-p", ",".join(sorted(pending)), "-Fpn")
        if not output:
            return None
        pid = None
        signatures = {(root / "AZUPRO_JP" / filename).as_posix().casefold()
                      for filename in ("AzurPromiliaJPBase.dll", "GameAssembly.dll", "UnityPlayer.dll")}
        for field in output.splitlines():
            if field.startswith("p"):
                pid = field[1:]
            elif pid in pending and field.startswith("n"):
                file = field[1:].casefold()
                if file in names and file.endswith("/" + pending[pid]):
                    resolved[pid] = names[file]
                elif pending[pid] == "azurpromiliajp.exe" and file in signatures:
                    resolved[pid] = "game"
                elif pending[pid] == "vuplex webview.vuplex" and file.startswith((root / WEB).as_posix().casefold() + "/"):
                    resolved[pid] = "webview"
    for fields, path in rows:
        role = names.get(path) or resolved.get(fields[0])
        if role:
            try:
                totals[role].update(processes=1, cpu_pct=float(fields[1]), rss_kib=int(fields[2]))
                if role == "game" and game_ids is not None:
                    game_ids.add(int(fields[0]))
            except ValueError:
                continue
    return totals


def system():
    def number(s, pat):
        found = re.search(pat, s)
        return int(found[1]) if found else None
    io = command("/usr/sbin/ioreg", "-r", "-c", "IOAccelerator", "-l")
    swap = command("/usr/sbin/sysctl", "-n", "vm.swapusage")
    used = re.search(r"\bused\s*=\s*(\d+(?:\.\d+)?)([KMGT])", swap)
    level = command("/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level")
    return {"gpu_device_pct": number(io, r'"Device Utilization %"\s*=\s*(\d+)'),
            "memory_pressure_raw": number(level, r"^\s*(\d+)"),
            "swap_used_mib": float(used[1]) * 1024 ** ("KMGT".index(used[2])-1) if used else None}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bottle", type=Path)
    parser.add_argument("--seconds", type=int, default=0)
    parser.add_argument("--interval", type=int, default=5)
    args = parser.parse_args()
    if not 0 <= args.seconds <= 14400 or not 2 <= args.interval <= 300:
        parser.error("Use 0–14400 seconds and 2–300 seconds between samples")
    bottle = args.bottle.resolve()
    try:
        root = jp_root(bottle)
    except ValueError as exc:
        parser.error(str(exc))
    logs = Logs(bottle, root)
    start = time.monotonic()
    while True:
        ps = command("/bin/ps", "-Aww", "-o", "pid=,pcpu=,rss=,comm=")
        sample = {"at": datetime.datetime.now().astimezone().isoformat(timespec="seconds"),
                  "processes": processes(ps, root), "system": system(), "log_delta": logs.poll(),
                  "game_fps": None, "frame_ms": None}
        print(json.dumps(sample), flush=True)
        left = args.seconds - (time.monotonic() - start)
        if left <= 0:
            break
        time.sleep(min(args.interval, left))


if __name__ == "__main__":
    main()
