"""Non-destructive macOS argument and bottle safety checks. No Wine invocation."""
import os
from pathlib import Path
import subprocess
import tempfile

helper = Path(__file__).resolve().with_name("mac-deploy.command")
with tempfile.TemporaryDirectory() as folder:
    home = Path(folder)
    root = home / "Library/Application Support/CrossOver/Bottles"
    bottle = root / "AzurPromilia-JP-beta.7"
    bottle.mkdir(parents=True)
    sentinel = bottle / "preserve"
    sentinel.write_text("original")

    def check(expected, *args, ok=False):
        p = subprocess.run(["/usr/bin/perl", helper, *args], env={"HOME": folder},
                           capture_output=True, text=True, input="", timeout=20)
        assert (p.returncode == 0) == ok and expected in p.stdout + p.stderr, p
        assert sentinel.read_text() == "original"

    check("Choose DXMT", "--backend", "invalid")
    check("one mode", "--launch", "--remove")
    for name in ("../test", "a/b", ".hidden", "a\\b", "test\nname", ""):
        check("Existing bottles", "--existing", name, "--check")
    check("Existing bottles", "--existing", "Other", "--remove")
    check("Existing bottles", "--existing", "Other", "--deploy-only")
    check("No marked", "--remove")
    check("No changes made", "--deploy-only")
    (root / "Link").symlink_to(bottle)
    check("cannot be used", "--existing", "Link", "--launch")
    jp = root / "JP 日服"
    for file in ["cxbottle.conf", "drive_c/AZUPRO_JP/AzurPromiliaJP.exe",
                 "drive_c/AZUPRO_JP_Gamelauncher/AZUPRO_JP_Gamelauncher.exe"]:
        target = jp / file
        target.parent.mkdir(parents=True, exist_ok=True)
        target.touch()
    check("Selected bottle: found", "--existing", jp.name, "--report", ok=True)
    check("No data uploaded", "--report", ok=True)
print("PASS: modes, names, links, protected bottles, reports")
