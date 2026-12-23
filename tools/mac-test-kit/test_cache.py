"""Run offline from the kit source directory with python3 -B test_cache.py."""
import os
import sqlite3
import tempfile
import time
from pathlib import Path
from contextlib import closing
from dxmt_cache import DB, digest, restore, snapshot, validate

def entry(db, i, data):
    db.execute('INSERT OR REPLACE INTO cache_7 VALUES(?, ?)', (bytes([i])*40,b'MTLB'+data))
    db.commit()

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    live = root / 'live' / DB
    live.parent.mkdir()
    folder = root / 'save'
    stamp = 'a'*64
    with closing(sqlite3.connect(live)) as db:
        db.execute('PRAGMA journal_mode=WAL')
        db.execute('CREATE TABLE cache_7 (key BLOB PRIMARY KEY, value BLOB NOT NULL)')
        entry(db, 1, b'first')
        entry(db, 2, b'second')
        assert snapshot(live, folder, stamp) == 'snapshot 2'
        assert snapshot(live, folder, stamp) == 'unchanged'
        assert restore(live, folder, stamp) == 'existing or busy'
        time.sleep(.04)
        db.execute('DELETE FROM cache_7')
        entry(db, 2, b'new')
        entry(db, 3, b'third')
        assert snapshot(live, folder, stamp) == 'snapshot 3'
        assert db.execute('SELECT count(*) FROM cache_7').fetchone() == (2,)
    dest = root / 'restore' / DB
    assert restore(dest,folder,'b'*64) == 'no compatible snapshot'
    assert not dest.exists()
    dest.parent.mkdir()
    for suffix in ('-lock','-shm','-wal','-journal'):
        side=Path(str(dest)+suffix)
        side.touch()
        assert restore(dest,folder,stamp) == 'existing or busy'
        assert not dest.exists()
        side.unlink()
    assert restore(dest,folder,stamp) == 'restored 3'
    assert validate(dest)==3
    with closing(sqlite3.connect(dest)) as db:
        assert db.execute('SELECT value FROM cache_7 ORDER BY key').fetchall()==[(b'MTLBfirst',),(b'MTLBnew',),(b'MTLBthird',)]
    saved, = folder.glob('*.sqlite')
    assert saved.stat().st_ino != dest.stat().st_ino
    initial = digest(saved)
    dest.write_bytes(b'keep this')
    assert restore(dest,folder,stamp)=='existing or busy' and dest.read_bytes()==b'keep this'
    assert digest(saved)==initial
    dest.unlink()
    dest.symlink_to(root/'absent')
    assert restore(dest,folder,stamp)=='existing or busy' and not dest.exists()
    dest.unlink()
    bad = root/'bad.db'
    with closing(sqlite3.connect(bad)) as db:
        db.execute('CREATE TABLE cache_7 (key BLOB PRIMARY KEY, value BLOB NOT NULL)')
        db.execute('INSERT INTO cache_7 VALUES (?,?)',(b'x'*40,b'DXBC'))
        db.commit()
    try:
        snapshot(bad,root/'bad',stamp)
    except ValueError:
        pass
    else:
        raise AssertionError('non-Metal data accepted')
    saved.write_bytes(b'bad data')
    assert restore(dest,folder,stamp)=='no compatible snapshot' and not dest.exists()
    print('PASS: WAL, incremental backup, union, same-key precedence, no overwrite, links, sidecars, version, integrity')
