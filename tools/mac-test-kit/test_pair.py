"""macOS test: path checks only. No Windows program executed, no persistent settings."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory(prefix="jp-pair-") as tmp:
    root = Path(tmp)
    bottle = root / "日服 Container"
    tree = bottle / "drive_c/YostarGames"
    gui = root / "XXMI/Resources/Bin/XXMI Launcher.exe"
    client = tree / "AZUPRO_JP/AzurPromiliaJP.exe"
    launcher = tree / "AZUPRO_JP_Gamelauncher/AZUPRO_JP_Gamelauncher.exe"
    cx = root / "Test CrossOver.app"
    wine = cx / "Contents/SharedSupport/CrossOver/bin/wine"
    for file in (bottle / "cxbottle.conf", gui, client, launcher, wine):
        file.parent.mkdir(exist_ok=True, parents=True)
        file.touch()
    wine.chmod(0o700)

    def check(ok, xx=gui, locale="zh-Hans", expected="路径已验证"):
        r = subprocess.run([binary, "--jp-check", "-JP.ui.language", locale, "-JP.external.bottle", bottle,
                            "-JP.external.backend", "d3dmetal", "-CrossOver.d3dmetal", cx,
                            "-JP.external.manager", xx], capture_output=True, text=True, timeout=20)
        assert r.returncode == (0 if ok else 1), r
        if ok:
            assert expected in r.stdout, r

    check(True)
    check(True, locale="ja", expected="日本版と XXMI のパスを確認しました")
    check(True, locale="en", expected="JP and XXMI paths verified")
    check(True, locale="zh-Hant", expected="已確認日服和 XXMI")
    check(False, client)
    client.rename(client.with_suffix(".missing"))
    check(False)
    client.with_suffix(".missing").rename(client)
    config = root / "XXMI/XXMI Launcher Config.json"
    config.write_text(json.dumps({"Launcher":{"nogui_context":{"interrupted":True}}}))
    check(False)
    config.write_text("{}")
    check(True)
    inside = tree / "Resources/Bin/XXMI Launcher.exe"
    inside.parent.mkdir(parents=True)
    inside.touch()
    check(False,inside)
    launcher.unlink()
    check(False)
print("PASS: JP paths, missing client, manager identity, pending autostart, container separation, missing launcher")
