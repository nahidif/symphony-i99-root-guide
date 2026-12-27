@echo off
title Symphony i99 - Step 2: Safe Bootloader Unlock
echo ============================================================
echo   Symphony i99 - Safe CVE-2022-38694 Bootloader Unlock
echo   (NO Nokia C3 repartition / NO Nokia C3 SPL fallback)
echo ============================================================
echo.
echo WARNING: Unlocking will ERASE ALL USER DATA on the phone.
echo Make sure backup\splloader.bin, uboot.bin, uboot_bak.bin,
echo miscdata.bin, boot.bin, vbmeta.bin, and vbmeta_bak.bin exist!
echo.
if not exist backup\splloader.bin (
    echo ERROR: backup\splloader.bin not found. Run 01-backup-critical.bat first!
    pause
    exit /b 1
)
set /p CONFIRM=Type UNLOCK to continue: 
if /I not "%CONFIRM%"=="UNLOCK" exit /b 0

echo.
echo [Stage A] Erasing splloader and splloader_bak...
echo Power off the phone, then hold VOLUME UP while plugging in USB.
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec e splloader e splloader_bak reset
echo.
pause

echo [Stage B] Temporarily writing fdl2-cboot.bin to uboot...
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec w uboot fdl2-cboot.bin reset
echo.
pause

echo [Stage C] Running spl-unlock.bin (CHECK_BAUD FAIL here is normal)...
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl spl-unlock.bin 0x5000
echo.
pause

echo [Stage D] Reading miscdata offset 8192 (64 bytes) to verify unlock...
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec verbose 2 read_part miscdata 8192 64 m.bin reset
echo.
powershell -NoProfile -Command "if (Test-Path 'm.bin') { ([IO.File]::ReadAllBytes('m.bin') | ForEach-Object { $_.ToString('X2') }) -join ' ' }"
echo.
echo - If ALL 64 bytes are 00: Still locked. Re-run Stage C manually.
echo - If NON-ZERO (32 bytes + two matching 16-byte hashes): UNLOCKED!
echo   Proceed to 03-restore-stock-and-wipe.bat.
pause
