@echo off
title Symphony i99 - Emergency Restore Stock Boot
echo ============================================================
echo   Emergency Restore: backup\boot.bin
echo ============================================================
echo.
echo Power off the phone (remove battery 5s if stuck), then hold
echo VOLUME UP while plugging in USB.
spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl fdl1-dl.bin 0x5000 fdl fdl2-dl.bin 0x9efffe00 exec w boot backup\boot.bin reset
echo.
echo UNPLUG the USB cable completely and press Power to boot.
pause
