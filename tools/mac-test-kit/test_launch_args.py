"""macOS only. Record both invocations with stub executables; never launch a game."""
import os
import sys
import subprocess
import tempfile
from pathlib import Path

binary=Path(sys.argv[1]).resolve()
# Use an initialized manager container as a read-only prerequisite. Fake Wine never touches it.
name=sys.argv[2] if len(sys.argv)>2 else "Promilia-XXMI-GUI"
import re
assert re.fullmatch("Promilia-XXMI-[a-zA-Z0-9]+",name)
manager=Path.home()/"Library/Application Support/CrossOver/Bottles"/name
assert (manager/"cxbottle.conf").is_file()
with tempfile.TemporaryDirectory(prefix='jp-test-') as d:
    root=Path(d)
    jp=root/"日服 Test"
    base=jp/"drive_c/YostarGames"
    launcher=base/"AZUPRO_JP_Gamelauncher/AZUPRO_JP_Gamelauncher.exe"
    client=base/"AZUPRO_JP/AzurPromiliaJP.exe"
    xxmi=root/"管理器 XXMI/Resources/Bin/XXMI Launcher.exe"
    app=root/"Fixture.app"
    wine=app/"Contents/SharedSupport/CrossOver/bin/wine"
    for f in [launcher,client,xxmi,wine,jp/"cxbottle.conf"]:
        f.parent.mkdir(parents=True,exist_ok=True)
        f.write_bytes(b"fixture")
    wrapper=wine.with_name("winewrapper.exe")
    wrapper.write_text("#!/bin/sh\nsleep 7\n")
    wrapper.chmod(0o700)
    wine.write_text("""#!/bin/sh
set -eu
printf '%s\\n' "$@" > "$0.$$.args"
exec "$(dirname "$0")/winewrapper.exe" "$@"
""")
    wine.chmod(0o700)
    args=[binary,"--jp-pair","-JP.external.bottle",jp,"-JP.external.manager",xxmi,
          "-JP.external.backend","d3dmetal","-CrossOver.d3dmetal",app,"-JP.external.xxBottle",name]
    def pair():
        status=subprocess.run(args,capture_output=True,text=True,timeout=15)
        assert status.returncode==0,status
        return [p.read_text().splitlines() for p in wine.parent.glob("wine.*.args")]
    first=pair()
    assert len(first)==2,first
    assert ["--bottle",str(jp),"--env","CX_GRAPHICS_BACKEND=d3dmetal","--workdir",str(launcher.parent),"--wait-children","--",str(launcher),"--disable-gpu"] in first,first
    assert ["--bottle",str(manager),"--env","PYGLET_SHADOW_WINDOW=false","--workdir",str(xxmi.parent),"--wait-children","--",str(xxmi),"--"] in first,first
    assert len(pair())==2,"duplicate launches"
    assert all(p.read_bytes()==b"fixture" for p in (client,launcher,xxmi))
    print("PASS: two separate launches, no game argument to XXMI, shadow window disabled, second request reused both.")
