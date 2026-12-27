@echo off
title Symphony i99 - Step 7: Flash Signed Magisk Boot
echo ============================================================
echo   Flash magisk_281_signed.img to boot
echo ============================================================
echo.
if not exist magisk_281_signed.img (
    echo ERROR: magisk_281_signed.img not found. Run 05-sign-boot.ps1 first!
    pause
    exit /b 1
)
echo Power off the phone, then hold VOLUME UP while plugging in USB.
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec w boot magisk_281_signed.img reset
echo.
echo UNPLUG the USB cable completely before letting Android boot!
pause
