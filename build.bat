@echo off
REM ExploreOS Build Script for Windows CMD

echo Building ExploreOS (Graphical Edition)...

if exist "nasm.exe" (
    set NASM=nasm.exe
) else (
    where nasm >nul 2>nul
    if %errorlevel% == 0 (
        set NASM=nasm
    ) else (
        echo Error: nasm not found. Please install NASM or place nasm.exe in this directory.
        exit /b 1
    )
)

echo Assembling boot loader...
%NASM% -f bin src\boot.asm -o boot.bin
if %errorlevel% neq 0 exit /b %errorlevel%

echo Assembling kernel...
%NASM% -f bin src\kernel.asm -o kernel.bin
if %errorlevel% neq 0 exit /b %errorlevel%

echo Creating floppy disk image...
if exist exploreos.img del exploreos.img
fsutil file createnew exploreos.img 1474560 >nul

REM Try to use dd (available with Git for Windows)
dd if=boot.bin of=exploreos.img bs=512 count=1 conv=notrunc >nul 2>nul
dd if=kernel.bin of=exploreos.img bs=512 seek=1 conv=notrunc >nul 2>nul
if %errorlevel% neq 0 (
    echo Warning: dd not found, trying PowerShell fallback...
    powershell -Command "$img = New-Object byte[] 1474560; $boot = [System.IO.File]::ReadAllBytes('boot.bin'); [Array]::Copy($boot, 0, $img, 0, $boot.Length); $kernel = [System.IO.File]::ReadAllBytes('kernel.bin'); [Array]::Copy($kernel, 0, $img, 512, $kernel.Length); [System.IO.File]::WriteAllBytes('exploreos.img', $img);"
)

echo Build complete!
dir /b exploreos.img
