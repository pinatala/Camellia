# Camellia &nbsp; [![bluebuild build badge](https://github.com/pinatala/camellia/actions/workflows/build.yml/badge.svg)](https://github.com/pinatala/camellia/actions/workflows/build.yml)

Image Universal Blue Kinoite 45 (`ghcr.io/ublue-os/kinoite-main`, BlueBuild) dengan driver NVIDIA 580, codec lengkap, Steam, GameMode, MangoHud, GOverlay, mpv, Distrobox, dan lm_sensors. Update otomatis dimatikan.

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  sudo bootc switch ghcr.io/pinatala/camellia:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  sudo bootc switch --enforce-container-sigpolicy ghcr.io/pinatala/camellia:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

The `latest` tag will automatically point to the latest build. That build will still always use the Fedora version specified in `recipe.yml`, so you won't get accidentally updated to the next major version.

## Secure Boot

Daftarkan kunci MOK sekali, lalu reboot dan pilih "Enroll MOK" (password: `bluebuild`). Jangan pakai `ujust enroll-secure-boot-key`, itu mendaftarkan kunci milik Universal Blue, bukan kunci Camellia:

```bash
ujust enroll-camellia-secure-boot-key
```

## ISO

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/how-to/generate-iso/#_top). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/pinatala/camellia
```
