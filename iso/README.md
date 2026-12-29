# Fedora Cutefish Live/Install ISO prototype

Target: Fedora 45 x86_64. This directory contains the public Kickstart and local ISO build tooling for an experimental Fedora-native Live/Install image.

## Architecture

- Fedora Anaconda WebUI is the installer.
- Fedora Lorax `livemedia-creator` composes the Live/Install image.
- `iso/kickstarts/fedora-cutefish-live.ks` defines the package set, Live session, display-manager selection, installer launcher, Initial Setup and Plymouth default.
- The image uses Fedora 45 repositories and the public binary COPR repository [ikarelin/fedora-cutefish](https://copr.fedorainfracloud.org/coprs/ikarelin/fedora-cutefish/).
- Anaconda WebUI's account page is hidden; Fedora Initial Setup creates the first real user after installation.
- The current package selection includes Cutefish desktop/DM, Plymouth, Chromium, Flatpak, printing, Bluetooth, scanning, multimedia, archive and screenshot tools, broad locale/font/input-method support, and Fedora-provided codecs.
- Computer Use is deferred. Third-party repositories and Flathub must remain disabled until an explicit user consent flow is implemented and tested.

## Development status and distribution limits

No distributable ISO is published. The first new image is an internal test artifact only until all package, desktop integration, first-run consent and asset-licensing gates are closed. In particular, the current wallpapers package has unresolved redistribution evidence; an image containing it must not be redistributed or presented as a release.

The Kickstart is a prototype. Validate package resolution against the live Fedora 45 and COPR metadata before each build; do not assume old package metadata remains current.

## Build

On Fedora 45 x86_64 with `lorax`, `livemedia-creator`, `pykickstart`, `gpgv`, `curl`, `qemu-kvm` and `/dev/kvm` available:

```bash
./iso/prepare-source-media.sh
sudo ./iso/build.sh
```

The media-preparation script downloads the Fedora 45 Everything netinst ISO and verifies the Fedora-signed checksum file before use. `build.sh` verifies the pinned SHA-256 again, validates the Kickstart with `ksvalidator -v F45`, requires `/dev/kvm`, and uses the virtualized UEFI path. It deliberately refuses to fall back to `--no-virt`.

The first build uses 3 GiB RAM, 2 vCPUs and UEFI firmware. Output, temporary work tree and logs are written below `.work/` and are excluded from Git.

## Build safety

- `build.sh` serializes builds with `.work/lmc-build.lock` and runs the state checker before and after `livemedia-creator`.
- `check-build-state.sh` refuses to proceed while LMC/SquashFS processes, LMC temporary mounts, or loop devices backed by project result/temp/diagnostic images remain.
- Stop an active build with `sudo ./iso/stop-build.sh`. It sends `SIGINT` to the single LMC process and waits for LMC cleanup; it does not escalate to `SIGKILL`.
- After any interrupted build, inspect mount, device-mapper and loop state. Unmount the exact filesystem first, remove its device-mapper mapping, and only then detach its loop device.
- Never mount one EXT4 image read-write through two loop devices. Never resume from a damaged or unverified rootfs; create a fresh build root from the current Kickstart.

The scripts are preflighted and syntax-checked, but no ISO build has yet been run from this public checkout.
