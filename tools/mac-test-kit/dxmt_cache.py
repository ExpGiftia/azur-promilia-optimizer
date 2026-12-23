"""Keep one verified, machine-local JP DXMT snapshot. Never edit a live cache."""
import contextlib
import hashlib
import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import time

DB = 'shaders_320.db'


def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda: f.read(262144), b''):
            h.update(block)
    return h.hexdigest()


def output(*args):
    return subprocess.check_output(args, text=True, timeout=3).strip()


def location():
    return Path(output('/usr/bin/getconf', 'DARWIN_USER_CACHE_DIR')) / 'dxmt/AzurPromiliaJP.exe' / DB


def identity(bottle, dxmt):
    components = [output('/usr/bin/sw_vers', '-buildVersion'),
                  output('/usr/sbin/sysctl', '-n', 'machdep.cpu.brand_string'), DB, 'cache_7']
    for relative in ('x86_64-windows/d3d11.dll', 'x86_64-windows/dxgi.dll', 'x86_64-unix/winemetal.so'):
        components.append(digest(dxmt / relative))
    for filename in ('AzurPromiliaJP.exe', 'UnityPlayer.dll'):
        components.append(digest(bottle / 'drive_c/AZUPRO_JP' / filename))
    return hashlib.sha256('\n'.join(components).encode()).hexdigest()


def readonly(path, frozen=False):
    return contextlib.closing(sqlite3.connect(
        path.as_uri() + '?mode=ro' + ('&immutable=1' if frozen else ''), uri=True, timeout=.2))


def validate(path):
    with readonly(path, True) as db:
        db.execute('PRAGMA trusted_schema=OFF')
        if db.execute('PRAGMA quick_check').fetchall() != [('ok',)]:
            raise ValueError('damaged database')
        if db.execute("SELECT type,name FROM sqlite_schema WHERE name NOT LIKE 'sqlite_%'").fetchall() != [('table','cache_7')]:
            raise ValueError('unexpected DXMT schema')
        count, good = db.execute("""SELECT count(*), sum(typeof(key)='blob' AND length(key)=40
            AND typeof(value)='blob' AND substr(value,1,4)=x'4D544C42') FROM cache_7""").fetchone()
        if not count or good != count:
            raise ValueError('invalid Metal library')
        return count


def exists(p):
    return os.path.lexists(p)


def unsafe(p):
    return any(x.is_symlink() for x in [p, p.parent, p.parent.parent])


def snapshot(live, folder, stamp):
    if unsafe(live) or not live.is_file() or folder.is_symlink():
        return 'skip'
    folder.mkdir(mode=0o700, parents=True, exist_ok=True)
    wal = Path(str(live) + '-wal')
    last_change = max(p.stat().st_mtime_ns for p in (live, wal) if p.exists())
    for old in folder.glob(stamp + '-*.sqlite'):
        if (not old.is_symlink() and old.stat().st_mtime_ns >= last_change
                and old.stem.split('-')[-1] == digest(old)):
            return 'unchanged'
    if shutil.disk_usage(folder).free < live.stat().st_size + (1024**3):
        return 'low space'
    deadline = time.monotonic() + 10
    def progress(status, left, total):
        if time.monotonic() > deadline:
            raise TimeoutError('cache busy')
    with tempfile.TemporaryDirectory(dir=folder) as tmp:
        stage = Path(tmp) / DB
        with readonly(live) as src, contextlib.closing(sqlite3.connect(stage)) as dst:
            src.backup(dst, pages=256, progress=progress, sleep=.04)
            dst.execute('PRAGMA journal_mode=DELETE').fetchone()
        count = validate(stage)
        for old in folder.glob(stamp + '-*.sqlite'):
            if old.is_symlink() or old.stem.split('-')[-1] != digest(old):
                continue
            validate(old)
            # Only combine already translated variants in the offline copy.
            # A new compilation for the same key always takes precedence.
            with contextlib.closing(sqlite3.connect(stage.as_uri(), uri=True)) as db:
                db.execute('PRAGMA trusted_schema=OFF')
                db.execute('ATTACH DATABASE ? AS prior', (old.as_uri()+'?mode=ro&immutable=1',))
                with db:
                    db.execute('INSERT OR IGNORE INTO main.cache_7 SELECT key,value FROM prior.cache_7')
            count = validate(stage)
        final = folder / (stamp + '-' + digest(stage) + '.sqlite')
        stage.chmod(0o600)
        os.utime(stage, ns=(last_change, last_change))
        os.replace(stage, final)
        for old in folder.glob(stamp + '-*.sqlite'):
            if old != final and old.is_file() and not old.is_symlink():
                old.unlink()
        return 'snapshot %d' % count


def occupied(live):
    return any(exists(Path(str(live)+suffix)) for suffix in ('','-wal','-shm','-journal','-lock'))


def restore(live, folder, stamp):
    if unsafe(live) or occupied(live) or folder.is_symlink():
        return 'existing or busy'
    for saved in folder.glob(stamp + '-*.sqlite'):
        if not saved.is_file() or saved.is_symlink() or saved.stem.split('-')[-1] != digest(saved):
            continue
        count = validate(saved)
        live.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=live.parent) as tmp:
            stage = Path(tmp) / DB
            shutil.copyfile(saved, stage)
            stage.chmod(0o600)
            if digest(stage) != saved.stem.split('-')[-1] or occupied(live):
                return 'skipped'
            os.link(stage, live)  # atomic no-replace, independent copy of snapshot
        return 'restored %d' % count
    return 'no compatible snapshot'


def main():
    os.umask(0o077)
    action, root, runtime, destination = sys.argv[1:]
    bottle, dxmt, folder = Path(root), Path(runtime), Path(destination)
    if not all(x.is_absolute() for x in (bottle, dxmt, folder)):
        raise ValueError('expected absolute paths')
    live = location()
    if action == 'restore' and occupied(live):
        print('DXMT: existing cache or sidecars retained')
        return
    if action == 'restore' and not folder.is_dir():
        print('DXMT: no previous snapshot')
        return
    stamp = identity(bottle, dxmt)
    print('DXMT:', {'snapshot': snapshot, 'restore': restore}[action](live, folder, stamp))


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, sqlite3.Error, subprocess.SubprocessError) as exc:
        print('DXMT: skipped optional snapshot operation (' + type(exc).__name__ + ')')
        sys.exit(1)
