# OrangeFox Recovery for Xiaomi Pad 5 (nabu)

Unofficial **OrangeFox R12.0** (`fox_16.0`, Android 16 base) device tree for the
Xiaomi Pad 5, with the Windows/Linux dual-boot tools from
[ArKT-7's V4 Mod Recovery](https://github.com/ArKT-7/twrp_device_xiaomi_nabu).

> [!WARNING]
> **Beta.** Tested so far: boots, and FBE decryption works with a lockscreen
> pattern. The dual-boot tools (partitioning, formatting, mass storage) have not
> been tested on this OrangeFox port yet. They can wipe your data, so keep backups.

## Variants

One tree builds all three variants. Every release ships an image and an installer zip for each:

| Variant   | For | Extras |
|-----------|-----|--------|
| `windows` | Android + Windows dual boot | Advanced → **Windows Tools**, `/win` + `/esp` in Mount/Backup |
| `linux`   | Android + Linux dual boot   | Advanced → **Linux Tools**, `/linux` + `/esp`, `lon-chroot` |
| `normal`  | Android only                | none |

**Windows / Linux Tools**
- Partition the disk for Windows/Linux (choose the size in GB)
- USB mass storage for the whole UFS (to install Windows/Linux from a PC)
- Format the Windows/Linux and ESP partitions
- Show the partition table, restore the stock partition layout
- Windows only: back up / restore Windows as WIM/ESD (wimlib), fix GPT backup headers
- Fix vendor_boot when an AOSP ROM bootloops after flashing the recovery to boot

The original interactive scripts (`partition`, `restore`, `msc`, `backupwin`, …) are
also available in the OrangeFox terminal.

## Downloads

See [Releases](../../releases). Files are named `OrangeFox-R12.0_<variant>-<type>-nabu.{img,zip}`
and come with a `sha256sums.txt`.

## Installation

**Try it without installing:**
```bash
adb reboot bootloader
fastboot boot OrangeFox-R12.0_windows-Beta-nabu.img
```

**Install permanently:** boot it as above, copy the matching `.zip` to the tablet, and
flash it from OrangeFox (Files → zip → swipe). If an AOSP ROM bootloops afterwards, use
Windows/Linux Tools → *Fix vendor_boot*.

## Differences from the TWRP V4 Mod

- **OrangeFox UI.** TWRP's live rotation, blur and rounded-corner patches don't apply to OrangeFox and were dropped.
- **No C++ patches.** The tool logic is in `/system/bin/nabu-tools`. The pages are in
  `/sbin/maintainer.xml`, OrangeFox's hook for device-maintainer pages. The only source patch
  ([patches/bootable/recovery](patches/bootable/recovery)) is a 12-line theme change that adds
  the Advanced → Tools entry.
- **One tree instead of three branches** (`mod-windows`, `mod-linux`, `mod-normal`).
- **Decryption fix.** persist is mounted at `/mnt/vendor/persist` early, so `qseecomd`/gatekeeper
  can reach TrustZone secure storage. Without it, pattern/PIN decryption hangs on recent ROMs.
- **Smooth scrolling.** `schedtune.boost` is raised while in recovery, so `schedutil` clocks up quickly for busy tasks.
  The 1600×2560 UI is rendered in software on one thread.
- **Boot control HAL built from source** ([LineageOS bootctrl](https://github.com/LineageOS/android_hardware_qcom_bootctrl)).
  The ROM's vendor HAL doesn't load against the Android 16 recovery, which breaks slot switching and ROM flashing.
- **Smaller image.** The boot image isn't padded to 128 MiB (`avbtool --dynamic_partition_size`).

## Building

### GitHub Actions

Fork this repo, then go to Actions → **Build OrangeFox (nabu)** → *Run workflow*. Choose the variants
(default: all three), the build type, and whether to publish a release. One job syncs `fox_16.0` once and builds the variants
back to back. Only the ramdisk differs, so the second and third builds take a few minutes.

### Locally

About 85 GB for the source plus 30 GB for `out/`.

```bash
mkdir -p ~/fox_16.0 && cd ~/fox_16.0
repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0
mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/FuSan21/orangefox_device_xiaomi_nabu/fox_16.0/manifest/nabu.xml \
  -o .repo/local_manifests/nabu.xml   # adds hardware/qcom-caf/bootctrl
repo sync -c -j$(nproc) --no-clone-bundle --no-tags

git clone https://github.com/FuSan21/orangefox_device_xiaomi_nabu device/xiaomi/nabu
bash device/xiaomi/nabu/patches/apply.sh .

export FOX_BUILD_DEVICE=nabu
export FOX_VARIANT=windows          # windows | linux | normal
source build/envsetup.sh
lunch twrp_nabu-bp2a-eng
mka bootimage
# out/target/product/nabu/OrangeFox-R12.0_windows-Beta-nabu.{img,zip}
```

To build another variant, change `FOX_VARIANT` and run `mka bootimage` again in the same tree.

### Tree layout

```
recovery/root/        shared ramdisk: init, decrypt blobs (keymaster 4.1, gatekeeper, qseecomd), firmware, fixvb, otaripper, pv
variants/dualboot/    windows + linux: nabu-tools, maintainer.xml, parted, sgdisk, gdisk, stock GPT backup
variants/windows/     Windows scripts, wimlib, ntfsfix/ntfsresize, GPT backups of all LUNs, /win + /esp
variants/linux/       Linux scripts, lon-chroot, /linux + /esp
variants/normal/      variant marker only
variants/prune.sh     removes another variant's files when several are built from one out/
patches/              patches for the OrangeFox sources, applied by patches/apply.sh
manifest/nabu.xml     local manifest with the extra projects (bootctrl)
```

## Credits

- **[ArKT-7](https://github.com/ArKT-7)**: [V4 Mod Recovery](https://github.com/ArKT-7/twrp_device_xiaomi_nabu),
  which this tree is based on: the Windows/Linux dual-boot scripts and tools, GPT backups,
  the vendor_boot fix (`fixvb`), the decryption setup and the original nabu TWRP tree.
- Special thanks to **[SIDDK24](https://github.com/SIDDK24)** and **[map220v](https://github.com/map220v)**.
- **[Kfkcome](https://github.com/Kfkcome)**: prebuilt kernel
  ([source](https://github.com/Kfkcome/android_kernel_xiaomi_nabu)).
- **[OrangeFox Recovery Project](https://gitlab.com/OrangeFox)** (DarthJabba9, fordownloads and team): OrangeFox.
- **[TeamWin](https://github.com/TeamWin)**: TWRP, which OrangeFox is built on, and `android_device_qcom_twrp-common`.
- Bundled tools: [wimlib](https://wimlib.net), [GPT fdisk](https://www.rodsbooks.com/gdisk/) (gdisk/sgdisk),
  [GNU parted](https://www.gnu.org/software/parted/), [NTFS-3G](https://github.com/tuxera/ntfs-3g).

Ported to OrangeFox by [FuSan21](https://github.com/FuSan21).
