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

version="$(rpm -q nvidia-driver-libs.x86_64 --qf '%{VERSION}-%{RELEASE}')"
dnf5 install -y --setopt=install_weak_deps=False --enable-repo="${repo}" \
    "nvidia-driver-libs-${version}.i686"

rm -f "/etc/yum.repos.d/${repo}.repo"
