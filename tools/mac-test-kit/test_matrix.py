"""Real CrossOver integration tests. Requires configured JP paths and local probes.
No game or manager is launched. Use only an existing isolated test installation.
"""
import argparse
import re
import subprocess
import tempfile
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('app', type=Path)
parser.add_argument('probes', type=Path)
parser.add_argument('--sr-only', action='store_true', help='Skip optional neural rendering diagnostics')
parser.add_argument('--bottle', type=Path)
parser.add_argument('--manager', type=Path)
parser.add_argument('--fixed', action='store_true', help='Test external MetalFX and stale native preferences on W13')
args = parser.parse_args()
if bool(args.bottle) != bool(args.manager) or (args.fixed and not args.bottle):
    parser.error("provide --bottle and --manager together for isolated tests")
prefs = ['-JP.fx.measure', 'NO', '-JP.fx.wineMode', '2' if args.fixed else '0']
if args.bottle:
    prefs += ['-JP.external.bottle', args.bottle.resolve(), '-JP.external.manager', args.manager.resolve()]
app = args.app.resolve()
probes = args.probes.resolve()
cx = Path('/Applications/CrossOver.app')
wine = cx / 'Contents/SharedSupport/CrossOver/bin/wine'
seen = set()


def run(args, expected=(0,), report=True):
    # CrossOver background services can keep inherited pipe handles open.
    with tempfile.TemporaryFile() as out:
        proc = subprocess.run(args, stdout=out, stderr=subprocess.STDOUT, timeout=90)
        out.seek(0)
        data = out.read().decode('utf8', errors='replace')
    if report:
        for line in data.splitlines():
            if re.match(r'^(DPI=|CX_|D3D|DXMT_|WINEMSYNC=|RGBA|Init=|Create|PASS |center |SuperSampling|Apple M|NR |.*NVSDK_NGX_D3D11_|.*Vendor extension enabled)', line):
                print(line)
    if proc.returncode not in expected:
        raise RuntimeError(f'{Path(args[0]).name} returned {proc.returncode}')
    return data


def require(data, *items):
    for item in items:
        if item not in data:
            raise RuntimeError(f'missing {item}')


for backend in (('dxmt',) if args.fixed else ('dxmt', 'd3dmetal')):
    for request_native in (False, True):
        native = request_native and not args.fixed
        if args.fixed and request_native:
            print('Stale SR preference must be ignored on W13')
        print('\n', backend, 'in-game SR' if native else 'external MetalFX', flush=True)
        setup = run([app, '--jp-deploy', '-JP.external.backend', backend,
                     '-CrossOver.' + backend, cx, '-JP.fx.native', 'YES' if request_native else 'NO',
                     '-JP.fx.sync', 'YES', '-JP.fx.high', 'YES', *prefs], report=False)
        fields = dict(line.split('=', 1) for line in setup.splitlines() if '=' in line)
        profile, env = fields['PROFILE'], fields['ENV']
        seen.add(profile)
        if len(seen) != 1 or not (Path(profile) / '.jp-fx-v1').is_file():
            raise RuntimeError('Unexpected deployment profile')
        flags = [f'CX_GRAPHICS_BACKEND={backend}', 'WINEMSYNC=1',
                 'D3DM_ENABLE_METALFX=' + str(int(native and backend == 'd3dmetal')),
                 'DXMT_ENABLE_NVEXT=' + str(int(native and backend == 'dxmt'))]
        if sorted(env.split()) != sorted(flags):
            raise RuntimeError('Deployment flags mismatch')
        prefix = [wine, '--bottle', profile, '--env', env, '--wait', '--']
        dx = run(prefix + [probes / 'smoke_dx.exe'])
        require(dx, 'DPI=192 ', 'RGBA readback=ff0000ff', *flags)
        sr = run(prefix + [probes / 'dispatch.exe'], expected=(0, 3))
        if native:
            require(sr, 'SuperSampling.Available=1', 'center RGB 255 0 0',
                    'center RGB 0 255 0', 'PASS NGX-SR 1280x720 -> 1920x1080')
            if not args.sr_only:
                req = run(prefix + [probes / 'probe_requirements.exe'], expected=(0, 4))
                require(req, 'D3D11 feature=1 result=00000001 flags=00000000', 'D3D11 feature=18 result=')
                if backend == 'dxmt' and 'unsupported feature 18' in req:
                    create = run(prefix + [probes / 'dispatch.exe', '--dxmt-dispatch'], expected=(0, 4))
                    require(create, 'feature 18 not handled', 'handle=0')
        else:
            require(sr, 'Init=bad00001')
            require(run([app, '--gpu-test']), 'PASS [31, 223, 223, 31]')
        print('PASS route (DLSS 5 and gameplay excluded)', flush=True)
print('W13 external route passed, including stale SR preference' if args.fixed else '4/4 independent routes passed')
