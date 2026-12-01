# Build EZ Bench on Windows

Use Windows x64, PowerShell 7, Node.js 24 LTS, and 7-Zip. Follow the [setup steps](../README.md#run-from-a-fresh-clone) before building. Run these commands from the repository root:

```powershell
./scripts/Build-App.ps1 -ClientFree
./scripts/Package-App.ps1
./scripts/Build-Installer.ps1
```

The portable app is built in `build/EZ Bench <version>/`. The scripts write the ZIP, setup, and checksums to `releases/<version>/`. Setup uses NSIS 3.13 or later. The installer script can download the pinned compiler and verify its SHA-256, or you can pass `-CompilerPath` for an existing installation. For a portable build, extract the entire ZIP before running `EZ Bench.exe`.

## Publish from GitHub Actions

1. Set the version in `app/package.json` and `app/package-lock.json`, then add that version to [CHANGELOG.md](../CHANGELOG.md).
2. Push to `main` and confirm the Windows workflow passes.
3. As repository owner, open **Actions → Validate and build Windows release → Run workflow** on `main`. Choose `artifacts` for a build to review, `preview` to publish one unsigned prerelease at `v<version>-preview.1`, or `stable` to publish a publisher-signed release at `v<version>`.
4. Open the release and verify the setup, portable ZIP, and `SHA256SUMS.txt` are available. The workflow creates a draft, compares GitHub’s digest and size for each uploaded file, then publishes it. A failed upload or digest check can leave a draft for inspection.

Stable publication needs a trusted Windows Authenticode signing certificate. In **Settings → Environments → windows-signing**, keep deployment access limited to `main`. Store the base64 contents of an exportable PFX as the `WIN_CSC_LINK` environment secret and its password as `WIN_CSC_KEY_PASSWORD` in the same environment. If your certificate uses a hardware token or cloud signing service, connect that provider to the signing step first. The workflow signs the app, setup, and uninstaller and verifies their signatures during installation tests. Keep signing credentials out of the repository and release assets.

## Verify the release

Add a section headed by the new version in [CHANGELOG.md](../CHANGELOG.md). Record user-visible changes, update or migration steps, and known limitations. The Windows build checks for a matching version entry. Use that entry when publishing the corresponding GitHub release.

```powershell
$version = (Get-Content app/package.json -Raw | ConvertFrom-Json).version
$setup = "./releases/$version/EZ-Bench-Setup-$version.exe"
./installer/Verify-Installer.ps1 -InstallerPath $setup -BuildDirectory "./build/EZ Bench $version"
./installer/Test-Installer.ps1 -InstallerPath $setup
```

The first script compares file hashes without launching setup. The second runs install, reinstall, and uninstall in a project test directory with Desktop, Start menu, and registry changes suppressed. Run the second on a computer that permits execution of the build. Windows Smart App Control can block unsigned setup and unsigned application executables. See the [0.9.8 test results](VERIFICATION-0.9.8.md).

`./scripts/Build-Release.ps1` runs dependency setup, tests, packaging, and static verification for a local build. A manual GitHub Actions run also tests install, reinstall, and uninstall before uploading the Windows downloads.

## Runtime dependencies and updates

The standard packages include Electron and the SQL drivers. Install matching vendor tools separately for native MySQL, MariaDB, or PostgreSQL backup and restore. See the [database tool notes](THIRD-PARTY-DATABASE-TOOLS.md).

Official packaged builds query GitHub Releases for stable updates. Custom distributions can configure an HTTPS feed and Ed25519 public key. See the [update guide](UPDATES.md).
