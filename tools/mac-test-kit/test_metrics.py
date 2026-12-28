"""Fixtures only. Never start Wine or read actual user data."""
import csv
import io
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
import jp_metrics as m
import jp_wine as w

class TestTelemetry(unittest.TestCase):
    def setUp(self):
        t=tempfile.TemporaryDirectory()
        self.addCleanup(t.cleanup)
        self.base=Path(t.name).resolve()
        self.b=self.base/"JP"
        self.root=self.b/"drive_c"
        for name in (m.jp.GAME,m.jp.LAUNCH):
            f=self.root/name
            f.parent.mkdir(parents=True,exist_ok=True)
            f.write_bytes(b"exe")
        self.cache=self.root/"users/test/AppData/Local/Temp/YostarJP/AzurPromiliaJP/ShaderProgramCodeCache"
        self.cache.mkdir(parents=True)
        self.item=self.cache/"alpha.spcb"
        self.item.write_bytes(b"aa")
        self.dirs=list(m.cache_dirs(self.b,"d3dmetal"))

    def test_hud_pid_and_missing(self):
        line="2026 game[252:32] metal-HUD: 10,120,145,16.5,5.2,20,1.1"
        self.assertIsNone(m.parse_hud(line,{251}))
        self.assertIsNone(m.parse_hud("metal-HUD: 10,120,145,15,5",{252}))
        self.assertIsNone(m.parse_hud(line.replace("16.5","NaN"),{252}))
        self.assertIsNone(m.parse_hud(line+",5",{252}))
        out=io.StringIO()
        frames=m.Frames(out)
        self.assertIsNone(frames.summary()["game_fps"])
        frames.emit(m.parse_hud(line,{252}))
        frames.emit(m.parse_hud(line,{252}))
        frames.emit(m.parse_hud(json.dumps({"processID":252,"eventMessage":"metal-HUD: 13,0,0,50,8"}),{252}))
        v=frames.summary()
        self.assertEqual((v["frame_count"],v["p50_ms"],v["p99_ms"],v["skipped_ids"]),(3,20,50,1))
        self.assertEqual(v["game_fps"],round(3000/86.5,3))
        self.assertEqual(len(out.getvalue().splitlines()),4)

    def test_rewrite_retain_delete(self):
        old=m.snapshot(self.dirs)
        delta=lambda:m.compare(old,m.snapshot(self.dirs))["unity"]
        self.assertEqual(delta()["unchanged"],1)
        before=self.item.stat()
        os.utime(self.item,(before.st_atime,before.st_mtime+10))
        self.assertEqual(delta()["metadata_only"],1)
        self.item.write_bytes(b"bb")
        os.utime(self.item,ns=(before.st_atime_ns,before.st_mtime_ns))
        self.assertEqual(delta()["content_changed"],1)
        self.item.unlink()
        self.assertEqual(delta()["removed"],1)
        self.item.symlink_to(self.base/"private")
        self.assertEqual(delta()["state"],"unknown")

    def test_independent_dxmt_wal(self):
        d=self.base/"dxmt/AzurPromiliaJP.exe"
        d.mkdir(parents=True)
        for suf in ("","-shm","-wal","-lock"):
            (d/("shaders_320.db"+suf)).write_bytes(b"test")
        with patch.object(m.jp,"command",return_value=str(self.base)):
            before=m.snapshot(m.cache_dirs(self.b,"dxmt"))
            self.assertEqual(len(before["dxmt"]["files"]),2)
            (d/"shaders_320.db-wal").write_bytes(b"diff")
            delta=m.compare(before,m.snapshot(m.cache_dirs(self.b,"dxmt")))
            self.assertEqual(delta["dxmt"]["content_changed"],1)
            self.assertEqual(delta["unity"]["unchanged"],1)
            self.assertNotIn("alpha",json.dumps(delta))

    def test_profile_separation(self):
        first=m.prepare(self.b,self.base/"one","d3dmetal m192")
        self.assertIsNone(first["previous_exit_to_start"])
        k=first["key"]
        m.record(self.base/(k+".json"),{"key":k,"cache":m.snapshot(self.dirs)})
        again=m.prepare(self.b,self.base/"two","d3dmetal m192")
        self.assertEqual(again["previous_exit_to_start"]["unity"]["unchanged"],1)
        self.assertIsNone(m.prepare(self.b,self.base/"three","d3dmetal s96")["previous_exit_to_start"])
        (self.root/m.jp.GAME).write_bytes(b"new version")
        self.assertIsNone(m.prepare(self.b,self.base/"four","d3dmetal m192")["previous_exit_to_start"])

    def test_new_container_only(self):
        source=self.b/"cxbottle.conf"
        source.write_bytes(b"[Wine]\n")
        with self.assertRaises(ValueError):
            w.install(self.b,"fake")
        d=self.base/"PromiliaJP-FX-12345abcde-M192-W13"
        d.mkdir()
        config=d/"cxbottle.conf"
        config.write_bytes(b"[Bottle]\n")
        w.install(d,'[Wine]\n"BinPath" = "fake"')
        self.assertEqual((d/"cxbottle.conf.before-W13").read_bytes(),b"[Bottle]\n")
        with self.assertRaises(ValueError):
            w.install(d,"unsafe")
        self.assertEqual(source.read_bytes(),b"[Wine]\n")

    def test_unstable_cache(self):
        def change(p):
            p.write_bytes(b"xxxy")
            return "abc"
        with patch.object(m,"digest",side_effect=change):
            unstable=m.snapshot(self.dirs)
        self.assertEqual(m.compare(unstable,m.snapshot(self.dirs))["unity"]["state"],"unknown")

    def test_complete_session(self):
        from types import SimpleNamespace
        folder=self.base/"run"
        m.prepare(self.b,folder,"d3dmetal m192")
        logline="game[252:22] metal-HUD: 5,12,15,20,4,30,6\n"
        child=SimpleNamespace(poll=lambda:None,wait=lambda:0)
        log=SimpleNamespace(stdout=[json.dumps({"processID":252,"eventMessage":logline}),
                                    "do not persist private contents\n"],poll=lambda:0)
        states=iter([True,True,False,False,False])
        def poll(ps,root,pids):
            if next(states):
                pids.add(252)
            return {"game":{"processes":len(pids)}}
        def sync(target,args,**kw):
            return SimpleNamespace(start=lambda:target(*args))
        with patch.object(m.jp,"command",return_value=""),patch.object(m.jp,"system",return_value={}), \
                patch.object(m.jp,"processes",side_effect=poll),patch.object(m.time,"sleep"), \
                patch.object(m.subprocess,"Popen",side_effect=[child,log]) as popen,patch.object(m.threading,"Thread",side_effect=sync):
            m.run(self.b,folder,["fixture"])
            for stream in ("stdin","stdout","stderr"):
                self.assertEqual(popen.call_args_list[0].kwargs[stream],m.subprocess.DEVNULL)
        report=json.loads((folder/"result.json").read_text())
        self.assertEqual(report["state"],"game_ended")
        self.assertEqual(report["game_fps"],40.0)
        self.assertEqual(report["p99_ms"],30)
        self.assertTrue(all("private contents" not in p.read_text() for p in folder.iterdir()))
        self.item.unlink()
        result=m.prepare(self.b,self.base/"next","d3dmetal m192")
        self.assertEqual(result["previous_exit_to_start"]["unity"]["removed"],1)

if __name__=="__main__":
    unittest.main()
