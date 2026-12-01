# Update EZ Bench

## Packaged Windows installs

1. Open **Settings → Check for updates** or **Help → Check for updates**.
2. Choose **Check now**. EZ Bench checks the latest stable release in the public `m-1310/ez-bench` repository. The dialog also links to **GitHub Releases**.
3. If you see a newer version, choose **Download update**. The app checks the expected Windows x64 installer name and URL, then verifies the size and SHA-256 digest supplied by GitHub. This check runs again before the installer opens.
4. Save your SQL files, apply pending table edits, finish transactions, and disconnect. Choose **Close and install**, then confirm. EZ Bench prompts about unsaved work. Use **Show installer** to locate the verified download.

A preview is available for manual download from [GitHub Releases](https://github.com/m-1310/ez-bench/releases). The in-app checker offers newer stable versions. Install 0.9.10 manually to enable GitHub update checks for the first time. If you want to replace an unsigned preview with a signed stable build of the same version, download the stable setup manually.

Setup updates a per-user installation. From a portable copy, **Close and install** sets up the per-user installation separately. To keep using a portable copy, extract the new ZIP to a new folder and launch it there. See [installation and verification](INSTALLATION.md).

## Git installations

Choose **View Git update instructions** in the update dialog, or follow the [Git update steps](../README.md#update-a-git-installation).

## Workspace data

Profiles, history, snippets, settings, and SQL recovery stay under `%APPDATA%\Work EZ Bench`. Database files and backups stay at the paths you chose. Reopen **Overview → Resume SQL** after restarting. Save private SQL explicitly and apply table edits before leaving. Reconnect to the database when ready.

## Custom signed feeds

Custom distributions can still specify `-UpdateFeedUrl` and `-UpdatePublicKeyPath` in `scripts/Build-App.ps1` to use an HTTPS feed with an Ed25519 public key. Use `scripts/update-release.cjs keygen` once to create a key pair in private storage. Run `scripts/Build-Release.ps1` with the feed URL, public key path, versioned installer URL, and private key path to build and generate the signed manifest. If you sign the installer separately, regenerate the manifest against the final signed bytes. Publish it at the configured feed URL. Keep the private key in private storage and retain the same key across updates.

An Ed25519 manifest verifies the exact installer bytes for that feed. Windows publisher trust comes from a separate Authenticode signature.
