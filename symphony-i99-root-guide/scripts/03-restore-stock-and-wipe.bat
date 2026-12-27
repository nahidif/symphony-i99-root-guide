@echo off
title Symphony i99 - Step 3: Restore Stock & Wipe
echo ============================================================
echo   Restore Stock Symphony i99 Bootloader + Trigger Wipe
echo ============================================================
echo.
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec w splloader backup\splloader.bin w uboot backup\uboot.bin w uboot_bak backup\uboot_bak.bin w vbmeta backup\vbmeta.bin w vbmeta_bak backup\vbmeta_bak.bin w boot backup\boot.bin w misc misc-wipe.bin reset
echo.
echo UNPLUG the USB cable completely, then press Power to boot.
echo Wait for the erasing animation and Android setup wizard.
pause
