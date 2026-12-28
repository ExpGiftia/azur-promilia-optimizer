"""Synthetic log fixtures. No installed game, Wine, or network required."""
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import jp_session as jp


class SessionTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.bottle = Path(directory.name).resolve() / "名字 JP"
        self.root = self.bottle / "drive_c/YostarGames"
        user = self.bottle / "drive_c/users/test/AppData"
        self.web = self.root / jp.WEB / "log-chromium.txt"
        self.log = user / "LocalLow/YostarJP/AzurPromiliaJP/Player.log"
        self.run = user / "Roaming/AZUPRO_JP_Gamelauncher/logs/running.log"
        for f in (self.root / jp.LAUNCH, self.root / jp.GAME, self.web, self.log, self.run):
            f.parent.mkdir(parents=True, exist_ok=True)
            f.touch()

    def test_two_layouts(self):
        self.assertEqual(jp.jp_root(self.bottle), self.root)
        for folder in self.root.iterdir():
            folder.rename(self.root.parent / folder.name)
        self.assertEqual(jp.jp_root(self.bottle), self.root.parent)
        (self.root.parent / jp.LAUNCH).unlink()
        with self.assertRaises(ValueError):
            jp.jp_root(self.bottle)

    def test_old_data_new_events_and_privacy(self):
        self.web.write_bytes(b"SkSurface failed\n" * 228)
        self.run.write_bytes(b"game process exited\n")
        sampler = jp.Logs(self.bottle, self.root)
        with self.web.open("ab") as f:
            f.write(b"SkSurface failed cookie=PRIVATE\nSharedImage already writing\nSharedImage already reading\n")
        self.log.write_bytes(b"LoginRet failed user=PRIVATE\nOnKcpPreInGameTimeout\n")
        with self.run.open("ab") as f:
            f.write(b"game process started successfully PRIVATE\n")
        result = sampler.poll()
        self.assertNotIn("PRIVATE", json.dumps(result))
        self.assertEqual(result["web"]["counts"]["sk_surface_failure"], 1)
        self.assertEqual(result["web"]["counts"]["shared_image_write_conflict"], 1)
        self.assertEqual(result["player"]["counts"]["gateway_timeout"], 1)
        self.assertEqual(result["player"]["counts"]["login_ret_marker"], 1)
        self.assertEqual(result["launcher"]["counts"], {"game_created": 1, "game_exited": 0})
        self.assertTrue(all(not sum(v["counts"].values()) for v in sampler.poll().values()))

    def test_split_lines_rotation_and_rewrite(self):
        self.log.unlink()
        sampler = jp.Logs(self.bottle, self.root)
        self.assertEqual(sampler.poll()["player"]["files"], 0)
        self.log.write_bytes(b"OnKcpPre")
        self.assertEqual(sampler.poll()["player"]["counts"]["gateway_timeout"], 0)
        with self.log.open("ab") as f:
            f.write(b"InGameTimeout\r\n")
        self.assertEqual(sampler.poll()["player"]["counts"]["gateway_timeout"], 1)
        self.log.rename(self.log.with_suffix(".old"))
        self.log.write_bytes(b"Crash!!!\n")
        self.assertEqual(sampler.poll()["player"]["counts"]["crash_marker"], 1)
        self.log.write_bytes(b"allocation failed\n")
        self.assertEqual(sampler.poll()["player"]["counts"]["out_of_memory"], 1)

    def test_foreign_path(self):
        self.web.unlink()
        f = self.bottle.parent / "other.log"
        f.write_bytes(b"SkSurface failed\n")
        try:
            self.web.symlink_to(f)
        except OSError:
            self.skipTest("No symlink permission")
        sampler = jp.Logs(self.bottle, self.root)
        self.assertGreater(sampler.poll()["web"]["errors"], 0)

    def test_only_target_bottle(self):
        ps = (f"1 14.0 150 {self.root}/{jp.GAME}\n2 20 250 /other/{jp.GAME}\n"
              f"3 13.0 1024 {self.root}/{jp.WEB}/Vuplex WebView.vuplex\n"
              f"4 1.0 22 {self.root}/{jp.LAUNCH}\n5 2.0 40 {self.root}/{jp.LAUNCH}\n")
        sample = jp.processes(ps, self.root)
        self.assertEqual(sample["game"]["cpu_pct"], 14)
        self.assertEqual(sample["webview"]["rss_kib"], 1024)
        self.assertEqual(sample["yostar"]["processes"], 2)
        self.assertIsNone(jp.processes("", self.root))

    def test_metrics(self):
        with patch.object(jp, "command", side_effect=['"Device Utilization %"=23',
                                                      "total = 2G used = 1.50G", "1"]):
            self.assertEqual(jp.system(), {"gpu_device_pct": 23, "swap_used_mib": 1536.0,
                                           "memory_pressure_raw": 1})
        with patch.object(jp, "command", return_value=""):
            self.assertTrue(all(v is None for v in jp.system().values()))

    def test_identical_drive_names_need_real_bottle(self):
        cmd = r"C:\AZUPRO_JP_Gamelauncher\AZUPRO_JP_Gamelauncher.exe"
        ps = f"11 3.0 123 {cmd}\n12 47.0 567 {cmd}\n"
        files = f"p11\nn{self.root.as_posix()}/{jp.LAUNCH}\np12\nn/other/{jp.LAUNCH}\n"
        with patch.object(jp, "command", return_value=files):
            sample = jp.processes(ps, self.root)
            self.assertEqual(sample["yostar"]["processes"], 1)
            self.assertEqual(sample["yostar"]["cpu_pct"], 3.0)
        with patch.object(jp, "command", return_value=""):
            self.assertIsNone(jp.processes(ps, self.root))


if __name__ == "__main__":
    unittest.main()
