# OrangeFox Recovery R12 for Xiaomi Pad 5 (nabu)

OrangeFox **R12.0** (`fox_16.0`, Android 16 base) device tree for the Xiaomi Pad 5,
with the Windows/Linux dual-boot tools from
[ArKT's V4 Mod Recovery](https://github.com/ArKT-7/twrp_device_xiaomi_nabu).

One tree builds all three variants. Each variant comes as an `.img` and an installer `.zip`, and every release contains all of them:

| Variant   | What you get |
|-----------|--------------|
| `windows` | Advanced → **Windows Tools**: partition for Windows, USB mass storage, format Windows/ESP, partition table, restore stock layout, WIM backup/restore, GPT fix, vendor_boot fix. Windows + ESP show up in Mount/Backup. |
| `linux`   | Advanced → **Linux Tools**: the same tools for an ext4 `linux` partition (plus `lon-chroot` in the terminal). |
| `normal`  | Plain OrangeFox, no dual-boot tools or extra partitions. |

Release assets: `OrangeFox-R12.0_<variant>-<type>-nabu.img` (`fastboot boot` / flash),
`OrangeFox-R12.0_<variant>-<type>-nabu.zip` (flash from recovery), `sha256sums.txt`.

## Changes from the TWRP mod

- The tool logic moved from patched C++ (`bootable/recovery`) into
  `/system/bin/nabu-tools`. The GUI lives in `/sbin/maintainer.xml`, OrangeFox's official
  device-maintainer page hook. Only one small theme patch remains
  ([patches/bootable/recovery](patches/bootable/recovery)), which adds the Advanced → Tools entry.
- The three branches (`mod-windows`, `mod-linux`, `mod-normal`) became one tree:
  `recovery/root` is shared and `variants/<name>` is layered on top
  (`variants/dualboot` is shared by windows and linux).
- persist is mounted at `/mnt/vendor/persist` early, so `qseecomd`/gatekeeper can reach
  the TrustZone secure storage. Without it, lockscreen (pattern/PIN) decryption hangs on newer ROMs.
- The boot image is not padded to 128 MiB (`avbtool --dynamic_partition_size`).
- Dropped: TWRP live rotation, blur, rounded-corner patches (OrangeFox has its own UI).

## Layout

```
recovery/root/            common ramdisk (decrypt blobs, firmware, fixvb, init)
variants/dualboot/        nabu-tools, maintainer.xml, parted/sgdisk/gdisk, stock GPT
variants/windows/         Windows scripts, wimlib, ntfs tools, GPT backups, /win + /esp
variants/linux/           Linux scripts, lon-chroot, /linux + /esp
variants/normal/          variant marker only
variants/prune.sh         drops files of other variants when several are built from one out/
patches/                  patches for the OrangeFox sources (+ apply.sh)
```

## Build with GitHub Actions

Actions → **Build OrangeFox (nabu)** → Run workflow. Pick the variants (default: all three),
the build type, and whether to publish a release. One job syncs `fox_16.0` once and builds
the variants one after another. Only the ramdisk changes between them, so the 2nd and 3rd builds are quick.

## Build locally

```bash
mkdir -p ~/fox_16.0 && cd ~/fox_16.0
repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0
repo sync -c -j$(nproc) --no-clone-bundle --no-tags

git clone https://github.com/<you>/orangefox_device_xiaomi_nabu device/xiaomi/nabu
bash device/xiaomi/nabu/patches/apply.sh .

export FOX_BUILD_DEVICE=nabu
export FOX_VARIANT=windows          # windows | linux | normal
source build/envsetup.sh
lunch twrp_nabu-bp2a-eng
mka bootimage
# -> out/target/product/nabu/OrangeFox-R12.0_windows-*-nabu.{img,zip}
```

## Credits

- [ArKT-7](https://github.com/ArKT-7): V4 Mod Recovery and the dual-boot scripts
- [OrangeFox Recovery Project](https://gitlab.com/OrangeFox)
- [@SIDDK24](https://github.com/SIDDK24), [@map220v](https://github.com/map220v)
- Kernel: [Kfkcome/android_kernel_xiaomi_nabu](https://github.com/Kfkcome/android_kernel_xiaomi_nabu)
