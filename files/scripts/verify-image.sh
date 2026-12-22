#!/usr/bin/env bash
# Gagalkan build jika hasilnya tidak sesuai spesifikasi.
set -euo pipefail

# Perbaikan bug paket (dari repo asli): pakai ocl-icd, bukan OpenCL-ICD-Loader
if rpm -q OpenCL-ICD-Loader >/dev/null 2>&1; then
    dnf5 swap -y --setopt=install_weak_deps=False OpenCL-ICD-Loader ocl-icd
fi

rpm -q ffmpeg ffmpeg-libs steam gamemode mangohud goverlay faugus-launcher \
    nvidia-driver nvidia-driver-libs.x86_64 nvidia-driver-libs.i686

for unit in bootc-fetch-apply-updates.timer rpm-ostreed-automatic.timer; do
    state="$(systemctl is-enabled "$unit" 2>/dev/null || true)"
    [[ "$state" == "masked" ]] || { echo "GAGAL: $unit = $state"; exit 1; }
done

if compgen -G '/usr/lib/systemd/*/flatpak-*-updates.*' >/dev/null; then
    echo "GAGAL: unit auto-update Flatpak masih ada"; exit 1
fi

# Private key MOK tidak boleh tertinggal di image
if grep -rqIE -e '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----' /tmp/certs 2>/dev/null; then
    echo "GAGAL: private key tertinggal di /tmp/certs"; exit 1
fi

state="$(systemctl is-enabled nvctk-cdi.service 2>/dev/null || true)"
[[ "$state" == "enabled" ]] || { echo "GAGAL: nvctk-cdi.service = $state"; exit 1; }
