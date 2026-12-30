#!/usr/bin/env bash
set -euo pipefail

version=2.1.0
sha256=b406baedd07fe75ef63afea49bf884346a0c85cde3ccd87fedc5da5a91f19cba
tmp="$(mktemp -d)"

curl -fLsS --retry 5 -o "$tmp/lsfg.tar.xz" \
    "https://builds.lsfg-vk.dev/lsfg-vk-${version}.tar.xz"
echo "${sha256}  $tmp/lsfg.tar.xz" | sha256sum -c -

mkdir "$tmp/root"
tar -xJf "$tmp/lsfg.tar.xz" -C "$tmp/root"

# Pastikan struktur arsip sesuai dugaan (bin/, lib/, share/)
for d in bin lib share; do
    [[ -d "$tmp/root/$d" ]] || { echo "Struktur arsip beda:"; find "$tmp/root"; exit 1; }
done

cp -a --no-preserve=ownership "$tmp/root/." /usr/
rm -rf "$tmp"
test -x /usr/bin/lsfg-vk-cli
