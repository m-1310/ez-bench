# Install EZ Bench on Windows

EZ Bench supports Windows 10 and later on x64. Choose a download on [GitHub Releases](https://github.com/m-1310/ez-bench/releases).

| Download | How to use it |
| --- | --- |
| `EZ-Bench-Setup-<version>.exe` | Run setup for a per-user installation and Start menu shortcut. |
| `EZ-Bench-<version>-win-x64.zip` | Extract the complete ZIP and open `EZ Bench.exe` inside the extracted folder. |
| `SHA256SUMS.txt` | Verify the setup or ZIP against its matching line. |

Normal installations use a publisher-signed stable release. Preview downloads are unsigned and may be blocked by Windows. If your system blocks a preview, use the [Git installation and desktop shortcut](../README.md#install-from-git-and-add-a-desktop-shortcut).

## Verify a download

From the download folder, replace the filename with the one you downloaded and run this in PowerShell.

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\EZ-Bench-Setup-0.9.10.exe
```

Compare the full hash with the filename’s entry in `SHA256SUMS.txt`. For a stable installer, you can also check the Windows publisher signature with `Get-AuthenticodeSignature`.

## Start, update, or uninstall

- Open **EZ Bench** from the Start menu and select **Open playground** to try SQLite or **New connection** to connect to your database.
- Use **Settings → Check for updates** for a packaged install. Follow the [Git update instructions](../README.md#update-a-git-installation) for a source install.
- Remove an installed copy from **Settings → Apps → Installed apps**. To remove a portable copy, delete its extracted app folder after closing it. Workspace data lives under `%APPDATA%\Work EZ Bench`. User-selected database files stay where you saved them.
