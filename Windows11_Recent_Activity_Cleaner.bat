@echo off
setlocal EnableExtensions
 title Windows 11 - Recent Activity Cleaner
color 0B
cls
 echo ============================================================
 echo        WINDOWS 11 - RECENT ACTIVITY CLEANER
 echo ============================================================
 echo.
 echo This will clear Windows-managed recent-item lists only:
 echo   1. Start / Search recent-item suggestions (where sourced
 echo      from Windows recent-item records)
 echo   2. Taskbar app right-click Jump Lists
 echo   3. File Explorer Recent / Quick Access activity lists
 echo.
 echo It does NOT delete your documents, photos, videos, chats,
 echo browser bookmarks, passwords, or application databases.
 echo.
echo NOTE: Some app-specific or cloud-synced suggestions may remain.
echo Windows may also rebuild lists as you use the computer.
echo.
choice /C YN /N /M "Continue and clear these recent lists? [Y/N]: "
if errorlevel 2 goto cancelled

echo.
echo [1/4] Clearing File Explorer Recent items...
set "RECENT=%APPDATA%\Microsoft\Windows\Recent"
call :ClearFolder "%RECENT%"

echo [2/4] Clearing taskbar Jump Lists...
call :ClearFolder "%APPDATA%\Microsoft\Windows\Recent\AutomaticDestinations"
call :ClearFolder "%APPDATA%\Microsoft\Windows\Recent\CustomDestinations"

echo [3/4] Clearing Windows Explorer search/address-bar recent entries...
 powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; Remove-Item -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\WordWheelQuery' -Recurse -Force; Remove-Item -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\TypedPaths' -Recurse -Force" >nul 2>&1

echo [4/4] Refreshing Explorer...
rem Restarting Explorer is intentionally avoided so open windows are not interrupted.

echo.
echo ============================================================
echo                  CLEANING COMPLETED
echo ============================================================
echo.
echo Recent-item shortcuts, Jump Lists, and supported Explorer
 echo search/address history entries have been cleared for this user.
echo Your original files and application content were not targeted.
echo.
echo If an old entry is still visible, sign out and back in, or
 echo restart Windows. Some app/cloud suggestions are stored separately.
echo.
pause
exit /b 0

:ClearFolder
set "TARGET=%~1"
if not exist "%TARGET%" exit /b 0
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=$env:TARGET; if (Test-Path -LiteralPath $p) { Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue }" >nul 2>&1
exit /b 0

:cancelled
echo.
echo Cancelled. No changes were made.
pause
exit /b 0