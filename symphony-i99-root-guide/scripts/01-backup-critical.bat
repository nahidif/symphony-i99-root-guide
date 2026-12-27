@echo off
title Symphony i99 - Step 1: Backup Critical Partitions (Read-Only)
echo ============================================================
echo   Symphony i99 - Read-Only Critical Partition Backup
echo ============================================================
echo.
echo 1. Power the phone COMPLETELY OFF.
echo 2. Hold VOLUME UP while plugging in the USB cable.
echo.
if not exist backup mkdir backup
pushd backup
..\spd_dump.exe --wait 300 exec_addr 0x4ee8 fdl ..\fdl1-dl.bin 0x5000 fdl ..\fdl2-dl.bin 0x9efffe00 exec r splloader r uboot r uboot_bak r miscdata r boot r vbmeta r vbmeta_bak reset
popd
echo.
echo Backup complete. COPY the "backup" folder to your Desktop now!
pause
