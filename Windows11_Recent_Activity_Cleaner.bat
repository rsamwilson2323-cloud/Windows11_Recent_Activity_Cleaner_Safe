@echo off
setlocal
title Windows 11 Recent Activity Cleaner

echo ============================================================
echo   Windows 11 Recent Activity Cleaner
echo ============================================================
echo.
echo  CLEARS: recent files, jump lists, Explorer / Run / search box history
echo  KEEPS : pinned apps, pinned folders, pinned jump list items,
echo          your documents, Chrome logins, history and data
echo.
echo  Your open windows and tabs stay open.
echo.
choice /c YN /m "Continue"
if errorlevel 2 exit /b

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s = Get-Content -Raw -LiteralPath $env:SELF; Invoke-Expression (($s -split '(?m)^#PS_START#\r?$', 2)[1])"

echo.
pause
exit /b

#PS_START#
$ErrorActionPreference = 'SilentlyContinue'
$recent = Join-Path $env:APPDATA 'Microsoft\Windows\Recent'
$auto   = Join-Path $recent 'AutomaticDestinations'
$custom = Join-Path $recent 'CustomDestinations'

# This file stores the folders pinned to Quick access. It is never deleted.
$quickAccessFile = 'f01b4d95cf55d32a.automaticDestinations-ms'

# Reads how many pinned items a jump list holds (-1 = could not read).
$code = @'
using System;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;

public static class JumpList
{
    [ComImport, Guid("0000000b-0000-0000-C000-000000000046"),
     InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IStorage
    {
        void CreateStream([MarshalAs(UnmanagedType.LPWStr)] string name, uint mode, uint r1, uint r2, out IStream stream);
        void OpenStream([MarshalAs(UnmanagedType.LPWStr)] string name, IntPtr r1, uint mode, uint r2, out IStream stream);
    }

    [DllImport("ole32.dll", CharSet = CharSet.Unicode)]
    private static extern int StgOpenStorage(string name, IntPtr priority, uint mode, IntPtr exclude, uint reserved, out IStorage storage);

    public static int PinnedCount(string path)
    {
        IStorage storage = null;
        IStream stream = null;
        try
        {
            if (StgOpenStorage(path, IntPtr.Zero, 0x20, IntPtr.Zero, 0, out storage) != 0) return -1;
            storage.OpenStream("DestList", IntPtr.Zero, 0x10, 0, out stream);
            byte[] header = new byte[12];
            stream.Read(header, 12, IntPtr.Zero);
            if (BitConverter.ToInt32(header, 0) == 0) return -1;
            return BitConverter.ToInt32(header, 8);
        }
        catch { return -1; }
        finally
        {
            if (stream != null) Marshal.ReleaseComObject(stream);
            if (storage != null) Marshal.ReleaseComObject(storage);
        }
    }
}
'@
Add-Type -TypeDefinition $code

Write-Host ''
Write-Host '[1/5] Removing unpinned "frequent folders" from Quick access...'
$shell = New-Object -ComObject Shell.Application
$quick = $shell.Namespace('shell:::{679f85cb-0220-4080-b29b-5540cc05aab6}')
if ($quick) {
    foreach ($item in @($quick.Items())) {
        # Only items Windows explicitly reports as NOT pinned
        if ($item.IsFolder -and ($item.ExtendedProperty('System.Home.IsPinned') -eq $false)) {
            $item.InvokeVerb('removefromhome')
        }
    }
}

Write-Host '[2/5] Clearing recent file shortcuts...'
Get-ChildItem -LiteralPath $recent -File -Force |
    Where-Object { $_.Extension -in '.lnk', '.url' } |
    Remove-Item -Force

Write-Host '[3/5] Clearing right-click jump lists...'
$kept = 0
if ('JumpList' -as [type]) {
    foreach ($file in Get-ChildItem -LiteralPath $auto -File -Force) {
        if ($file.Name -eq $quickAccessFile) { continue }
        if ([JumpList]::PinnedCount($file.FullName) -eq 0) {
            Remove-Item -LiteralPath $file.FullName -Force
        } else {
            $kept++
        }
    }
} else {
    Write-Host '      Pin check unavailable, so these lists were left untouched.' -ForegroundColor Yellow
}
Get-ChildItem -LiteralPath $custom -File -Force | Remove-Item -Force

Write-Host '[4/5] Clearing Explorer, Run, dialog and search history...'
$explorer = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'
$keys = 'RecentDocs', 'RunMRU', 'TypedPaths', 'WordWheelQuery',
        'ComDlg32\OpenSavePidlMRU', 'ComDlg32\LastVisitedPidlMRU'
foreach ($key in $keys) {
    Remove-Item -Path "$explorer\$key" -Recurse -Force
}

Write-Host '[5/5] Refreshing Start and Search...'
Stop-Process -Name SearchHost -Force
Start-Sleep -Seconds 1
$cache = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.Windows.Search_cw5n1h2txyewy\LocalState\DeviceSearchCache'
if (Test-Path -LiteralPath $cache) {
    Get-ChildItem -LiteralPath $cache -File -Force | Remove-Item -Force
}

Write-Host ''
Write-Host 'Done.' -ForegroundColor Green
if ($kept -gt 0) {
    Write-Host "$kept jump list(s) were left as they are (they hold pinned items or could not be read)."
}
