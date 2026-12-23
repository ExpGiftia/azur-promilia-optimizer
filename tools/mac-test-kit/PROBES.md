# JP graphics probes

These independent programs use synthetic images and never start a game. No SDK libraries or probe binaries ship in the app. The normal route test and the neural rendering diagnostic are independent.

## Build on Windows

Use an x64 MSVC developer shell with the Windows SDK. Place the headers from [NVIDIA DLSS SDK 9981c635](https://github.com/NVIDIA/DLSS/tree/9981c6350dc58c0ce21f024fd65e31e851c31689/include) and the corresponding x64 static nvsdk_ngx_s.lib under ngx after reviewing the SDK terms.

~~~bat
cl /O2 /MT smoke_dx.c /link d3d11.lib user32.lib gdi32.lib
cl /O2 /MT /EHsc /std:c++17 /I ngx smoke_ngx.cpp /Fe:dispatch.exe /link ngx\nvsdk_ngx_s.lib d3d11.lib dxgi.lib user32.lib advapi32.lib shell32.lib ole32.lib
cl /O2 /MT /EHsc /std:c++17 /I ngx probe_requirements.cpp /link ngx\nvsdk_ngx_s.lib d3d11.lib dxgi.lib user32.lib advapi32.lib shell32.lib ole32.lib
~~~

## Run on Apple silicon

Configure the original JP paths and XXMI in the app, deploy once and quit the app. Use a test machine with CrossOver.app under /Applications. Copy smoke_dx.exe and dispatch.exe to a separate directory on that machine. Use the following from this source folder with an existing build and a previously initialized manager bottle.

~~~sh
bin="$PWD/build/Azur Promilia JP.app/Contents/MacOS/JPDeployment"
python3 test_locales.py
python3 test_pair.py "$bin"
python3 test_launch_args.py "$bin" Promilia-XXMI-GUI
python3 test_deploy.py
python3 test_cache.py
python3 test_matrix.py "$bin" /path/to/probes --sr-only
~~~

The matrix uses the app's managed APFS profile, switches backend and super resolution for each invocation, and checks 192 DPI, the MSync setting and D3D11 pixel readback. The SR probe evaluates two uniform frames with reset, synthetic depth and zero motion vectors. The external test checks the disabled bridge and a separate MetalFX spatial self-test. Capture, time-dependent image quality, FPS and gameplay require separate measurements. CrossOver may report zero at the wrapper even if the child failed. Check the program output.

The external route expects `Init=bad00001` from the disabled NGX bridge before running the independent MetalFX self-test. A different value fails the test.

## Optional DLSS 5 NR diagnostic

To repeat the earlier diagnostic separately, also supply probe_requirements.exe and omit --sr-only. This diagnostic is excluded from the Mac v1.1.0 Build 12 results.

Feature 18 follows the [community implementation](https://github.com/williamstosh/DLSS5-NR-Nexus/blob/925680725c5af163d69b0f82ac7c0178d8e3df25/dlssnr.hpp). The public header calls it Reserved18. A requirements query is only a probe. DXMT also rejected a direct dispatch with empty creation settings before allocating a handle. This checks dispatch only and cannot evaluate NR quality. The public [DXMT implementation](https://github.com/3Shain/dxmt/blob/f9bff574266e135291e00099de2268738b1f72ce/src/nvngx/nvngx.cpp#L45-L81) handles super sampling. The bundled CrossOver library was tested separately. No inference about an exact upstream commit of that library is intended.
