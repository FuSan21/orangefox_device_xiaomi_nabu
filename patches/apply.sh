#!/bin/bash
#
# Apply the nabu patches to an OrangeFox fox_16.0 source tree.
#
#   bash device/xiaomi/nabu/patches/apply.sh [SOURCE_ROOT]
#
# patches/<project path>/*.patch are applied in order with `git apply`.
# Safe to re-run: already-applied patches are skipped.
#
set -euo pipefail

PATCH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${1:-$PATCH_DIR/../../../..}" && pwd)"

status=0
while IFS= read -r -d '' patch; do
    rel="${patch#"$PATCH_DIR"/}"
    project="$(dirname "$rel")"
    target="$ROOT/$project"
    name="$(basename "$patch")"

    if [ ! -d "$target" ]; then
        echo "!! $project: not found in $ROOT"
        status=1
        continue
    fi

    if git -C "$target" apply --reverse --check "$patch" 2>/dev/null; then
        echo "-- $project: $name (already applied)"
    elif git -C "$target" apply --check "$patch" 2>/dev/null; then
        git -C "$target" apply "$patch"
        echo "++ $project: $name"
    else
        echo "!! $project: $name does not apply, OrangeFox probably changed this file"
        git -C "$target" apply --check -v "$patch" || true
        status=1
    fi
done < <(find "$PATCH_DIR" -mindepth 2 -name '*.patch' -print0 | sort -z)

exit $status
