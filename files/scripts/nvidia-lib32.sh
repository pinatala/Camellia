#!/usr/bin/env bash
# Pasang library NVIDIA 32-bit dengan versi yang sama persis dengan yang 64-bit.
set -euo pipefail

# Logika pemilihan repo sama dengan installnvidia.sh
if [[ "$IMAGE_NAME" == *open* ]]; then
    repo='fedora-nvidia'
else
    repo='fedora-nvidia-580'
fi

curl -fLsS --retry 5 -o "/etc/yum.repos.d/${repo}.repo" "https://negativo17.org/repos/${repo}.repo"

# Mesa 32-bit harus dari fedora-multimedia, sama dengan Mesa 64-bit di base image
# (driver VA-API sudah termasuk di mesa-dri-drivers)
dnf5 install -y --setopt=install_weak_deps=False \
    mesa-dri-drivers.i686 mesa-filesystem.i686 mesa-libEGL.i686 mesa-libGL.i686 \
    mesa-libgbm.i686 mesa-vulkan-drivers.i686

version="$(rpm -q nvidia-driver-libs.x86_64 --qf '%{VERSION}-%{RELEASE}')"
dnf5 install -y --setopt=install_weak_deps=False --enable-repo="${repo}" --disable-repo=fedora-multimedia \
    "nvidia-driver-libs-${version}.i686"

rm -f "/etc/yum.repos.d/${repo}.repo"
