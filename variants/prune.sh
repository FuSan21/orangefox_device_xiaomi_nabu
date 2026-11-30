#!/bin/bash
#
# prune.sh RECOVERY_ROOT ACTIVE_DIR...
#
# The build copies the device recovery dirs into RECOVERY_ROOT with cp -rf, which
# never deletes anything. When several variants are built from one out/ dir, files
# from the previously built variant would leak into the next ramdisk. This removes
# every file shipped by some variants/<x>/recovery/root that none of the active
# dirs provide. Variant files never share a name with OrangeFox-built files, so
# this only touches our own files.
#
root=$1; shift
here=$(cd "$(dirname "$0")" && pwd)

list() { [ -d "$1/recovery/root" ] && (cd "$1/recovery/root" && find . \( -type f -o -type l \) | sort); }

keep=$(for d in "$@"; do list "$d"; done | sort -u)
for d in "$here"/*/; do list "${d%/}"; done | sort -u | comm -23 - <(echo "$keep") |
while IFS= read -r f; do
    [ -e "$root/$f" ] || [ -L "$root/$f" ] || continue
    rm -f "$root/$f"
    echo "nabu: pruned stale ${f#./}"
done
exit 0
