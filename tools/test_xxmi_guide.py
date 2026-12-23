"""Offline by default. Optional --archive PATH or --online checks real extraction with a stub launcher."""
import hashlib
import os
import sys
import shutil
from pathlib import Path
import subprocess
import tempfile

native = Path(__file__).resolve().parents[1] / "gui/native"
helper = (native / "xxmi-manager.ps1").read_text(encoding="utf8")
assert '"' not in helper and len(helper.encode()) < 15000
lines = (native / "dashboard.tsv").read_text(encoding="utf8").splitlines()
labels = [row.split("\t") for row in lines if row.startswith("xx")]
assert len(labels) >= 19 and all(len(row) == 5 and all(row) for row in labels)
assert len(set(row[0] for row in labels)) == len(labels)
code = (native / "xxmi.c").read_text(encoding="utf8")
assert "https://www.bilibili.com/video/BV1831JziE5U/" in code
assert 'L"xxButton"' in (native / "window.c").read_text(encoding="utf8")
assert "Start-Process" in helper and "Invoke-WebRequest" in helper

# Use the same PowerShell host and argument shape as the application.
# Force a unique fixture root, mock all process and network operations.
with tempfile.TemporaryDirectory(prefix="xxmi-offline-") as folder:
    root = Path(folder)
    exe = root / "XXMI-2.5.0/Resources/Bin/XXMI Launcher.exe"
    config = root / "XXMI-2.5.0/XXMI Launcher Config.json"
    exe.parent.mkdir(parents=True)
    exe.write_bytes(b"manager test fixture")
    sha = hashlib.sha256(exe.read_bytes()).hexdigest()
    mock = r"""
function Invoke-WebRequest { throw 'no network' }
function Get-Process {
    param($Name,$Id,$ErrorAction)
    if ($Id) { return [pscustomobject]@{MainWindowHandle=42} }
    if ($env:CASE -eq 'busy') { return $true }
}
function Start-Process {
    param($FilePath,$WorkingDirectory,$ArgumentList,$Verb,[switch]$PassThru)
    if ($env:CASE -eq 'cancel') { throw 'cancelled' }
    if ($ArgumentList -ne '--' -or $Verb -ne 'Open' -or !$PassThru -or
        $FilePath -ne $exe -or $WorkingDirectory -ne $bin) { throw 'arguments' }
    return [pscustomobject]@{Id=99}
}
"""
    fixture = "\n".join(
        "$root = $env:FIXTURE" if line.startswith("$root =") else
        f"$program = '{sha}'" if line.startswith("$program =") else line
        for line in helper.splitlines()
    )
    fixture = fixture.replace("    exit 10", "    Write-Output $_.Exception.Message; Write-Output $_.InvocationInfo.PositionMessage; exit 10")
    assert "$root = $env:FIXTURE" in fixture
    ps = Path(os.environ["SystemRoot"]) / "System32/WindowsPowerShell/v1.0/powershell.exe"
    for case, settings, expected in [
        ("ok", "{}", 0), ("busy", "{}", 14), ("pending", '{"nogui_context":{"interrupted":true}}', 12),
        ("broken", "{", 12), ("cancel", "{}", 16), ("tamper", "{}", 11)
    ]:
        config.write_text(settings)
        if case == "tamper":
            exe.write_bytes(b"unexpected")
        result = subprocess.run([ps, "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", mock + fixture],
                                cwd=root, env=dict(os.environ, FIXTURE=folder, CASE=case), timeout=20)
        if result.returncode != expected:
            raise RuntimeError((case, result.returncode, expected))
        print("PASS", case, expected)

    if len(sys.argv) > 1:
        stage = root / "checks"
        stage.mkdir()
        if sys.argv[1] == "--archive":
            shutil.copyfile(sys.argv[2], stage / "XXMI-Launcher-Portable-v2.5.0.zip")
        elif sys.argv[1] == "--online":
            mock = mock.replace("function Invoke-WebRequest { throw 'no network' }", "")
        else:
            raise ValueError("Specify --online or --archive PATH")
        real = "\n".join("$root = $env:FIXTURE" if line.startswith("$root =") else line
                         for line in helper.splitlines())
        assert "$root = $env:FIXTURE" in real and "function Start-Process " in mock
        result = subprocess.run([ps, "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", mock + real],
                                cwd=stage, env=dict(os.environ, FIXTURE=str(stage), CASE="fresh"), timeout=200)
        if result.returncode or not (stage / "XXMI-2.5.0/Resources/Bin/XXMI Launcher.exe").is_file():
            raise RuntimeError(("fresh", result.returncode))
        print("PASS", sys.argv[1], "portable files and hashes (stub launch)")
