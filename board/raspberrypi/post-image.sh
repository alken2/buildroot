#!/bin/bash

set -e

BOARD_DIR="$(dirname $0)"
BOARD_NAME="$(basename ${BOARD_DIR})"
GENIMAGE_CFG="${BOARD_DIR}/genimage-${BOARD_NAME}.cfg"
GENIMAGE_BOOT_CFG="${BOARD_DIR}/genimage-${BOARD_NAME}-boot.cfg"
GENIMAGE_SDCARD_CFG="${BOARD_DIR}/genimage-${BOARD_NAME}-sdcard.cfg"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"

trap 'rm -rf "${ROOTPATH_TMP}"' EXIT
ROOTPATH_TMP="$(mktemp -d)"

# Step 1: Build boot.vfat
rm -rf "${GENIMAGE_TMP}"
genimage \
    --rootpath "${ROOTPATH_TMP}"   \
    --tmppath "${GENIMAGE_TMP}"    \
    --inputpath "${BINARIES_DIR}"  \
    --outputpath "${BINARIES_DIR}" \
    --config "${GENIMAGE_BOOT_CFG}"

# Step 2: Inject overlays into boot.vfat
MTOOLS_SKIP_CHECK=1 mmd -i "${BINARIES_DIR}/boot.vfat" "::overlays" 2>/dev/null || true
MTOOLS_SKIP_CHECK=1 mcopy -i "${BINARIES_DIR}/boot.vfat" \
    "${BINARIES_DIR}/overlays/st7789v_240x320.dtbo" \
    "::overlays/st7789v_240x320.dtbo"

# Verify the dtbo made it in
MTOOLS_SKIP_CHECK=1 mdir -i "${BINARIES_DIR}/boot.vfat" "::overlays" || \
    { echo "ERROR: overlays directory missing from boot.vfat"; exit 1; }

# Step 3: Assemble sdcard.img from the pre-built boot.vfat
rm -rf "${GENIMAGE_TMP}"
genimage \
    --rootpath "${ROOTPATH_TMP}"   \
    --tmppath "${GENIMAGE_TMP}"    \
    --inputpath "${BINARIES_DIR}"  \
    --outputpath "${BINARIES_DIR}" \
    --config "${GENIMAGE_SDCARD_CFG}"

exit $?
