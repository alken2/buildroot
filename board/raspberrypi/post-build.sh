#!/bin/sh

set -u
set -e

# Add a console on tty1
if [ -e ${TARGET_DIR}/etc/inittab ]; then
    grep -qE '^tty1::' ${TARGET_DIR}/etc/inittab || \
	sed -i '/GENERIC_SERIAL/a\
tty1::respawn:/sbin/getty -L  tty1 0 vt100 # HDMI console' ${TARGET_DIR}/etc/inittab
fi

# Referenced from the following Claude chat log: https://claude.ai/share/dc9a855f-d345-41b9-8189-024ec6f2104e
# Compile the ST7789 device tree overlay
# Stage dtbo directly under overlays/ so genimage places it at the root of the FAT partition
mkdir -p ${BINARIES_DIR}/overlays

dtc -@ --warning no-unit_address_vs_reg \
    -I dts -O dtb \
    -o ${BINARIES_DIR}/overlays/st7789v_240x320.dtbo \
    ${BR2_EXTERNAL_project_base_PATH}/rootfs-overlay/boot/overlays/st7789v_240x320-overlay.dts

echo "ST7789 overlay compiled successfully"

cp ${BR2_EXTERNAL_project_base_PATH}/rootfs-overlay/boot/config.txt \
    ${BINARIES_DIR}/rpi-firmware/config.txt

# Referencing Claude chat log: https://claude.ai/share/fce4cf22-57c8-4f54-ae16-88fe955f8ec7
# Set runtime environment variables
cat > "${TARGET_DIR}/etc/profile.d/tic80env.sh" <<EOF
export SDL_VIDEODRIVER=kmsdrm
export SDL_RENDER_DRIVER=opengles2
EOF