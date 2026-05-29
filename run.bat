@echo off
REM ExploreOS Run Script for Windows

set IMG=exploreos.img

if not exist %IMG% (
    echo Disk image not found. Running build first...
    call build.bat
)

REM Check PATH first
where qemu-system-i386 >nul 2>nul
if %errorlevel% == 0 (
    echo Launching with qemu-system-i386...
    qemu-system-i386 -drive file=%IMG%,format=raw,if=floppy,index=0 -boot a
    exit /b 0
)

where qemu-system-x86_64 >nul 2>nul
if %errorlevel% == 0 (
    echo Launching with qemu-system-x86_64...
    qemu-system-x86_64 -drive file=%IMG%,format=raw,if=floppy,index=0 -boot a
    exit /b 0
)

REM Check common installation directories
if exist "C:\Program Files\qemu\qemu-system-i386.exe" (
    echo Launching with C:\Program Files\qemu\qemu-system-i386.exe...
    "C:\Program Files\qemu\qemu-system-i386.exe" -drive file=%IMG%,format=raw,if=floppy,index=0 -boot a
    exit /b 0
)

if exist "C:\Program Files (x86)\qemu\qemu-system-i386.exe" (
    echo Launching with C:\Program Files (x86)\qemu\qemu-system-i386.exe...
    "C:\Program Files (x86)\qemu\qemu-system-i386.exe" -drive file=%IMG%,format=raw,if=floppy,index=0 -boot a
    exit /b 0
)

echo.
echo QEMU not found on this system.
echo.
echo To run ExploreOS, you can:
echo   1. Install QEMU and run this script again.
echo      Download: https://qemu.weilnetz.de/w64/qemu-w64-setup-20260422.exe
echo   2. Use the online emulator: https://copy.sh/v86/
echo      Upload exploreos.img as a Floppy disk image.
