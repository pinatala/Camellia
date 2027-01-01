#!/usr/bin/env bash
# Gagalkan build jika hasilnya tidak sesuai spesifikasi.
set -euo pipefail

# Perbaikan bug paket (dari repo asli): pakai ocl-icd, bukan OpenCL-ICD-Loader
if rpm -q OpenCL-ICD-Loader >/dev/null 2>&1; then
    dnf5 swap -y --setopt=install_weak_deps=False OpenCL-ICD-Loader ocl-icd
fi

rpm -q ffmpeg ffmpeg-libs steam gamemode mangohud goverlay mpv distrobox lm_sensors \
    nvidia-driver nvidia-driver-libs.x86_64 nvidia-driver-libs.i686

# Diandalkan dari base image (tidak dipasang ulang di recipe)
rpm -q just zstd distrobox kf6-kimageformats qt6-qtimageformats \
    gstreamer1-plugins-good gstreamer1-plugin-libav lame ffmpegthumbs \
    libva-utils libva-intel-media-driver intel-vaapi-driver ublue-os-luks

# Driver harus tetap di cabang 580, tidak tergantikan versi dari fedora-multimedia
for pkg in nvidia-driver nvidia-driver-libs.x86_64 nvidia-driver-libs.i686; do
    ver="$(rpm -q "$pkg" --qf '%{VERSION}')"
    [[ "$ver" == 580.* ]] || { echo "GAGAL: $pkg = $ver (harus 580.x)"; exit 1; }
done

for pkg in faugus-launcher vlc toolbox firefox plasma-discover-rpm-ostree; do
    if rpm -q "$pkg" >/dev/null 2>&1; then
        echo "GAGAL: $pkg masih terpasang"; exit 1
    fi
done

for unit in bootc-fetch-apply-updates.timer rpm-ostreed-automatic.timer flatpak-system-update.timer; do
    state="$(systemctl is-enabled "$unit" 2>/dev/null || true)"
    [[ "$state" == "masked" ]] || { echo "GAGAL: $unit = $state"; exit 1; }
done

state="$(systemctl --global is-enabled flatpak-user-update.timer 2>/dev/null || true)"
[[ "$state" == "masked" ]] || { echo "GAGAL: flatpak-user-update.timer = $state"; exit 1; }

if compgen -G '/usr/lib/systemd/*/flatpak-*-updates.*' >/dev/null; then
    echo "GAGAL: unit auto-update Flatpak masih ada"; exit 1
fi

# Private key MOK tidak boleh tertinggal di image
if grep -rqIE -e '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----' /tmp/certs 2>/dev/null; then
    echo "GAGAL: private key tertinggal di /tmp/certs"; exit 1
fi

state="$(systemctl is-enabled nvctk-cdi.service 2>/dev/null || true)"
[[ "$state" == "enabled" ]] || { echo "GAGAL: nvctk-cdi.service = $state"; exit 1; }
