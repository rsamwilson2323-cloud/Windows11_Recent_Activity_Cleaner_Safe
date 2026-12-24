# Windows 11 Recent Activity Cleaner (Safe)

A small, transparent `.bat` script that clears **Windows-managed "recent item" lists** on Windows 11 — the kind of history that builds up in the Start menu, taskbar Jump Lists, and File Explorer — without touching your actual files, app data, or browser logins.

## Screenshots

| Screenshot 1 | Screenshot 2 | Screenshot 3 |
| :---: | :---: | :---: |
| ![Screenshot 1](./1.jpg) | ![Screenshot 2](./2.jpg) | ![Screenshot 3](./3.jpg) |

## What it clears

1. **Start / Search recent-item suggestions** — where sourced from Windows' own recent-item records
2. **Taskbar app right-click Jump Lists** — the dropdown that shows recently opened files/folders when you right-click a pinned or running app
3. **File Explorer Recent Items / Quick Access activity** — the "Recent files" shown in Explorer and Quick Access
4. **Explorer search & address-bar history** — the `WordWheelQuery` and `TypedPaths` registry entries that remember what you typed into Explorer's search box and address bar

## What it does **not** touch

- Your documents, photos, videos, or any other personal files
- Chat histories (WhatsApp, Teams, etc.) or any application's own database
- Browser bookmarks, browsing history, or **saved logins/passwords** (Chrome, Edge, Firefox, etc.) — the script never reads from or writes to any browser profile folder
- Cloud-synced suggestions — these are stored outside the local Windows recent-item cache and may still appear

## Requirements

- Windows 11 (also works on most Windows 10 builds, since it uses the same Explorer/registry paths)
- PowerShell available on `PATH` (included by default on Windows 11) — used internally for a couple of the cleanup steps
- No admin rights required — it only modifies the current user's own profile data

## Usage

1. Download `Windows11_Recent_Activity_Cleaner.bat`
2. Double-click it (no "Run as administrator" needed)
3. Confirm with `Y` when prompted
4. Done — the console prints a summary of what was cleared

If an old entry is still visible afterward, sign out and back in (or restart Windows); some entries are cached in memory until the session refreshes.

## Why "Safe"

Every action in the script targets only:
- The local `%APPDATA%\Microsoft\Windows\Recent` folder (and its `AutomaticDestinations` / `CustomDestinations` subfolders)
- Two specific, well-documented registry keys (`WordWheelQuery`, `TypedPaths`) under the current user's Explorer settings

No file deletion outside those folders, no registry changes outside those two keys, and no interaction with any third-party application (browsers included) is performed.

## Disclaimer

This script is provided as-is, with no warranty. Review the source (`Windows11_Recent_Activity_Cleaner.bat`) before running it, as you should with any script you download from the internet. See [LICENSE](./LICENSE) for terms.
