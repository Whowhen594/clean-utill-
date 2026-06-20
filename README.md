# clean-utill-
# Clean Toolbox

A small, transparent Windows utility with a GUI for **installing apps** and **debloating** Windows 10/11.

Everything uses official mechanisms only:

- **Installs** go through **winget** (Microsoft's package manager) from verified, signed sources.
- **Debloat** uses official **`Remove-AppxPackage`** commands — every removal is reversible from the Microsoft Store.
- It does **not** touch services, Defender, the registry, or system files.

The app catalog is adapted from [Chris Titus Tech's WinUtil](https://github.com/ChrisTitusTech/winutil) (`applications.json`, MIT License).

---

## Requirements

- Windows 10 or 11
- **winget** (App Installer) — ships with Windows 11 and recent Windows 10. If missing, install *App Installer* from the Microsoft Store.
- PowerShell 5+ (built in)

The script **self-elevates**: if it isn't running as Administrator, it triggers the normal Windows UAC prompt and relaunches itself elevated. This is standard `runas` elevation, not a UAC bypass — you still see and approve the dialog.

---

## How to run

### Option A — From GitHub (one-liner)

```powershell
irm https://raw.githubusercontent.com/<user>/<repo>/main/CleanToolbox-GUI-Plus.ps1 | iex
```

> Replace `<user>` and `<repo>` with your own. For this route, also set the
> `$SelfUrl` variable at the top of the script to the same raw URL — it's used
> only so the script can re-launch itself elevated when run in-memory.

### Option B — Local file

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\CleanToolbox-GUI-Plus.ps1
```

Or right-click the `.ps1` → **Run with PowerShell**.

---

## Using it

- **Install tab** — browse by category or use the search box, tick apps, click **Install Selected**.
- **Debloat tab** — shows only the bloat actually installed on your system. Tick what you want gone, click **Remove Selected** (you'll get a confirmation list first).
- **Restore Point** — optional one-click System Restore point before making changes.
- **Refresh** — re-scans installed packages.

---

## Notes

- winget package IDs change occasionally. If an install fails, run `winget search <name>` to find the current ID.
- The app list lives as simple `Category|Label|WingetId` lines near the top of the script — add or remove entries freely.
- Some debloat changes apply after sign-out or restart.

## Safety / trust

Run this only from **your own** source that you've read. The `irm | iex` route
executes whatever is at the URL with admin rights, so the URL must point to a
repo you control. The whole script is plain, readable PowerShell — review it
before running.

## Credits

- App catalog adapted from [ChrisTitusTech/winutil](https://github.com/ChrisTitusTech/winutil) (MIT License).
