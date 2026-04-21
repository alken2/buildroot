#!/bin/sh

set -u
set -e

# Add a console on tty1
if [ -e ${TARGET_DIR}/etc/inittab ]; then
    grep -qE '^tty1::' ${TARGET_DIR}/etc/inittab || \
	sed -i '/GENERIC_SERIAL/a\
tty1::respawn:/sbin/getty -L  tty1 0 vt100 # HDMI console' ${TARGET_DIR}/etc/inittab
fi

# Referencing Claude chat log: https://claude.ai/share/fce4cf22-57c8-4f54-ae16-88fe955f8ec7
# Set runtime environment variables
cat > "${TARGET_DIR}/etc/profile.d/tic80env.sh" <<EOF
export SDL_VIDEODRIVER=kmsdrm
export SDL_RENDER_DRIVER=opengles2
EOF
