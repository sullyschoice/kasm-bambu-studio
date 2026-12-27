#!/usr/bin/env bash
# Runs the extracted AppImage with the environment it expects.
export APPDIR=/opt/bambu-studio/squashfs-root

# Without this Bambu Studio asks which certificate store to use on every first start
export SSL_CERT_FILE=${SSL_CERT_FILE:-/etc/ssl/certs/ca-certificates.crt}

cd "$HOME"
if [ -f /opt/VirtualGL/bin/vglrun ] && [ -n "${KASM_EGL_CARD}" ] && [ -n "${KASM_RENDERD}" ] && [ -O "${KASM_RENDERD}" ] && [ -O "${KASM_EGL_CARD}" ]; then
    echo "Starting Bambu Studio with GPU acceleration on EGL device ${KASM_EGL_CARD}"
    exec vglrun -d "${KASM_EGL_CARD}" "$APPDIR/AppRun" "$@"
fi
echo "Starting Bambu Studio with software rendering"
exec "$APPDIR/AppRun" "$@"
