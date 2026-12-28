# International release checks

Use a trusted checkout of the release source with Python 3.9 or newer and the Python cryptography package. Put the four unmodified ZIPs, SHA256SUMS.txt, Release.manifest and Release.manifest.sig in one directory, then run the following command from the checkout.

```sh
python tools/release/verify_release.py /path/to/downloads
```

The verifier uses an embedded P-256 public key. It authenticates the complete ZIPs before checking the individual package contents. Obtain the verifier independently of the downloads. The public copy in intl-v1.pub contains the Base64-encoded uncompressed public point. No private key belongs in this repository.

## Startup checks

Windows release builds check the 56 files in gui/native/intl-files.inc, including Optimizer.exe and the existing CMS-signed SHA-256 list. Extract the entire package to a new folder. Windows revision 15 accepts either `--self-check` or `--verify-package` as a single argument. Exit codes are 0 for success, 13 for a failed integrity check and 87 for an invalid command. Windows PowerShell 5.1 users can run the following command from the extracted folder.

```powershell
(Start-Process -FilePath .\Optimizer.exe -ArgumentList '--verify-package' -Wait -PassThru).ExitCode
```

The v2.3.2 reissue uses revision 15 for Windows and the distribution manifest. The unchanged Mac package retains revision 14. Download a complete replacement ZIP for Windows and refresh all three verification files together.

The Mac release checks 22 entries from ReleaseFiles.txt including Info.plist, scripts and Wine resources. It also checks the macOS bundle seal. Run the executable inside Contents/MacOS with --self-check. A failed verification returns 65. Unsigned development builds return 78 for this check.

The v1 manifest uses UTF-8 without BOM and LF after every row. The first row binds the product, format, version, revision, platform and language. The remaining rows specify a relative path, decimal byte length and lowercase SHA-256. Fields are tab-separated. Sign the exact bytes once using ECDSA P-256 with SHA-256 and a 64-byte IEEE P1363 signature. The program reconstructs the expected manifest from its compiled list. The release path accepts no alternate algorithms or runtime overrides.

## Publishing locally

Build-Windows.ps1 takes a fresh output path and runs the release build, Authenticode signing, manifest signing and extracted tests. It requires the publisher’s Windows signing identities, PowerShell 7.2+, Visual Studio C++ tools, Windows SDK and Python. Source builds and CI artifacts are for development.

For macOS, prepare a local Contents tree matching build.sh with the final release resources. Use Sign-Release.ps1 with Platform mac-arm64, Language jp and Root pointing to Contents. Only transfer the signed manifest and signature to the build host. Set JP_RELEASE_INPUT to the directory containing those two files and JP_WINE_PAYLOAD to the approved Wine payload. Run build.sh with a fresh output path. The release build runs its own self-check before making the ZIP.

After preparing all four ZIPs and SHA256SUMS.txt, run Sign-Release.ps1 with Platform distribution, Language all and Root pointing to the assets directory. Run the independent verifier above before approval. Increment the revision on any future release, including a rebuild for the same version.

## Scope

On failure, stop and extract a fresh official package into a separate directory. These checks do not modify game installations, user preferences or external managers. The project uses a self-signed Windows certificate and an ad hoc Mac signature. The ECDSA checks do not grant OS trust or Apple notarization. They do not protect against replacement of the verifier itself, replay of an entire older signed program, or a compromised signing account. No background repair or silent fallback is performed.
