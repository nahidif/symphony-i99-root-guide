# Symphony i99 (SC9863A) — Bootloader Unlock & Magisk Root Guide

A verified, step-by-step guide and safe helper script collection for unlocking the bootloader and rooting the **Symphony i99** (`i99_HW3_V11`, Unisoc SC9863A, Android 10) with **Magisk v28.1**.

> **Warning:** Unlocking the bootloader performs a one-time factory reset that erases all user data. Back up anything important first, and never share or commit your personal partition dumps (`backup/`, `miscdata.bin`, `l_fixnv*`, etc.).

## Verified Device Specs

| Property | Value |
| --- | --- |
| Device | Symphony i99 |
| Build | `i99_HW3_V11` |
| Chipset | Unisoc / Spreadtrum SC9863A |
| OS | Android 10 |
| Partition Scheme | A-only (non-VAB, eMMC) |
| Download Mode Key | Hold **Volume Up** while plugging in USB (phone powered off) |
| Verified Root Version | Magisk v28.1 (`28100`) |
| Stock `boot` AVB Spec | `SHA256_RSA4096`, `36700160` bytes, rollback index `0`, `os_version:10` |

## Required Tools & Official Downloads

This repository intentionally does **not** redistribute third-party binaries or firmware images. Download them from their original sources:

| Tool / File | Version Used | Download |
| --- | --- | --- |
| Spreadtrum / Unisoc USB Drivers | `SPD_Driver_R4.20.4201` | [Hovatek SPD Drivers Thread](https://www.hovatek.com/forum/thread-16832.html) |
| CVE-2022-38694 Unlock Package | `sc9863a_Nokia_C3_by@HikariCalyxTech.zip` | [TomKing062 Releases](https://github.com/TomKing062/CVE-2022-38694_unlock_bootloader/releases) |
| Magisk APK | `Magisk-v28.1.apk` | [Magisk v28.1 Direct APK](https://github.com/topjohnwu/Magisk/releases/download/v28.1/Magisk-v28.1.apk) |
| Python 3 | Python 3.x (tested `3.14.11`) | [python.org/downloads](https://www.python.org/downloads/) |
| Win64 OpenSSL Light | OpenSSL 4.x Light (tested `4.1.1`) | [slproweb.com/products/Win32OpenSSL.html](https://slproweb.com/products/Win32OpenSSL.html) |
| `avbtool.py` | Official AOSP `platform/external/avb` | [AOSP Git at Google](https://android.googlesource.com/platform/external/avb/+/master/avbtool.py) |
| `testkey_rsa4096.pem` | 4096-bit RSA test key (`test/data/`) | [GitHub mirror (`jbeich/platform_external_avb`)](https://github.com/jbeich/platform_external_avb) |

## Setup

1. Install **SPD_Driver_R4.20.4201** (`DriverSetup.exe` as Administrator).
2. Install **Python 3** (check **"Add Python to PATH"**).
3. Install **Win64 OpenSSL Light** (keep **"The Windows system directory"** selected for DLLs).
4. Extract `sc9863a_Nokia_C3_by@HikariCalyxTech.zip` into a working folder.
5. Copy `avbtool.py`, `test/data/testkey_rsa4096.pem`, and the scripts from `scripts/` in this repo into that same folder (next to `spd_dump.exe`).

> **Do NOT run the bundled `unlock_9863a.bat` from the Nokia C3 zip!** It executes `repartition partition_gmrww.xml` and falls back to flashing a Nokia C3 SPL (`GMR-1072CN-u-boot-spl-16k-sign.bin`). Always use the Symphony-safe scripts in `scripts/` instead.

## Step-by-Step Procedure

Whenever a script prints `Waiting for dl_diag connection (300s)`, make sure the phone is **powered off** (or remove the battery for 5 seconds and reinsert it), then **hold Volume Up while plugging in the USB cable**.

### 1. Back up critical partitions (read-only)
Run `scripts/01-backup-critical.bat` (recommended: also take a full 41-partition backup). Verify `backup\` contains non-zero files for:
- `splloader.bin` (`262144` bytes)
- `uboot.bin` and `uboot_bak.bin` (`1048576` bytes each)
- `miscdata.bin` (`1048576` bytes)
- `boot.bin` (`36700160` bytes)
- `vbmeta.bin` and `vbmeta_bak.bin` (`1048576` bytes each)

**Copy the entire `backup\` folder to your Desktop as a second safe backup.**

### 2. Unlock the bootloader (safe Symphony i99 flow)
Run `scripts/02-unlock-bootloader.bat`. It safely:
1. Erases `splloader` and `splloader_bak` (black screen until Step 3 is normal).
2. Temporarily writes `fdl2-cboot.bin` to `uboot`.
3. Runs `spl-unlock.bin` (`CHECK_BAUD FAIL` / `device removed` is expected).
4. Reads `miscdata` offset `8192` (64 bytes) into `m.bin` and prints the hex bytes:
   - **64 zero bytes:** Still locked — run Stage C (`spl-unlock.bin`) again.
   - **32 random bytes + two matching 16-byte hashes:** **Unlocked.**

### 3. Restore stock partitions & complete unlock wipe
Run `scripts/03-restore-stock-and-wipe.bat` to restore your own backed-up `splloader.bin`, `uboot.bin`, `uboot_bak.bin`, `vbmeta.bin`, `vbmeta_bak.bin`, and `boot.bin`, plus `misc-wipe.bin`.

When finished, **unplug the USB cable completely** and press **Power**. The phone will erase userdata, show an unlocked-bootloader warning (`lock flag is unlock` / `unlock verification skipped`), and boot to the fresh Android setup screen.

### 4. Disable `dm-verity` cleanly
Power off the phone and run `scripts/04-disable-verity.bat` (`verity 0`).
Do **not** manually patch `vbmeta.bin` byte `120` or `123` to `3`. Unplug USB when finished.

### 5. Patch `boot.bin` with Magisk v28.1
1. Copy `backup\boot.bin` and `Magisk-v28.1.apk` to the phone's `Download` folder.
2. Install Magisk v28.1 (if saving output fails, grant Storage / All files access permission).
3. Tap **Install -> Select and Patch a File**, select `boot.bin` (leave *Recovery Mode* unchecked), and tap **Let's Go**.
4. Copy the generated `magisk_patched-28100_XXXXX.img` back into your `spd_dump.exe` folder.

### 6. Re-sign the patched boot image with `avbtool.py`
Flashing an unsigned Magisk-patched `boot` image hangs at the logo on the Symphony i99 even after unlocking and running `verity 0`. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\05-sign-boot.ps1 -PatchedImage "magisk_patched-28100_XXXXX.img"
```

This strips Magisk's footer, re-signs using `SHA256_RSA4096` / `36700160` bytes / `--salt` (avoids Windows `/dev/urandom` error) / `os_version:10`, saves `magisk_281_signed.img`, and prints `avbtool.py info_image` for verification.

### 7. Flash signed boot & verify root
Standard `fastboot flash boot` hangs at `Fetching super (offset=0, size=100000)` on this bootloader. Run `scripts/06-flash-signed-boot.bat` instead.

Once it prints `Force Write boot Done`:
1. **Unplug the USB cable completely** (leaving USB plugged in during reboot can trigger offline charger mode).
2. Let Android boot (1–3 minutes; press **Power** if needed).
3. Open **Magisk** and confirm **Installed: `28.1 (28100)`** and **Ramdisk: `Yes`**.

## Recovery & Maintenance

- **Emergency boot restore:** Run `scripts/07-restore-stock-boot.bat` to flash `backup\boot.bin`.
- **Avoid Magisk "Direct Install" updates:** Updating inside the app writes an unsigned `boot` image that hangs at the logo. Always patch `backup\boot.bin`, re-sign with `05-sign-boot.ps1`, and flash with `06-flash-signed-boot.bat`.
- Printable visual guide: see [`docs/Symphony_i99_Rooting_Guide.html`](docs/Symphony_i99_Rooting_Guide.html).

## Disclaimer

Modifying bootloaders and partitions carries a risk of data loss or soft-bricking. Use at your own risk and always verify your own full backup before making changes.
