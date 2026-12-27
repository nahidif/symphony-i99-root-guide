param(
    [Parameter(Mandatory = $true)]
    [string]$PatchedImage,

    [string]$OutputImage = "magisk_281_signed.img",
    [string]$KeyPath = "testkey_rsa4096.pem",
    [string]$Salt = "9b72b5a3bc954ac56503b238ba7c6e336220cab9bf343ac1c9e835c422016100",
    [string]$PartitionSize = "36700160",
    [string]$OsVersion = "10"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command openssl -ErrorAction SilentlyContinue)) {
    $osslBin = "C:\Program Files\OpenSSL-Win64\bin"
    if (Test-Path $osslBin) {
        $env:Path += ";$osslBin"
    }
}

if (-not (Test-Path $PatchedImage)) { throw "Patched image not found: $PatchedImage" }
if (-not (Test-Path "avbtool.py"))   { throw "avbtool.py not found in current folder." }
if (-not (Test-Path $KeyPath))       { throw "Signing key not found: $KeyPath" }

Copy-Item $PatchedImage $OutputImage -Force
python avbtool.py erase_footer --image $OutputImage
python avbtool.py add_hash_footer `
    --image $OutputImage `
    --partition_size $PartitionSize `
    --partition_name boot `
    --algorithm SHA256_RSA4096 `
    --key $KeyPath `
    --rollback_index 0 `
    --salt $Salt `
    --prop "com.android.build.boot.os_version:$OsVersion"

Write-Host "`n--- Verification ---" -ForegroundColor Cyan
python avbtool.py info_image --image $OutputImage
