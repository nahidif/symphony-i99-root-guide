@echo off
title Symphony i99 - Step 4: Disable dm-verity
echo ============================================================
echo   Disable dm-verity Cleanly (verity 0)
echo ============================================================
echo.
echo Power off the phone, then hold VOLUME UP while plugging in USB.
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec verity 0 reset
echo.
echo UNPLUG the USB cable completely before booting back into Android.
pause
