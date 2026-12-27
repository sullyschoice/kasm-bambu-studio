#!/usr/bin/env bash
# Extracts the official Bambu Studio AppImage (Ubuntu 24.04 build) into /opt/bambu-studio.
# AppImages can't mount themselves in a container, so the extracted copy is run directly.
set -ex

BAMBU_VERSION=${BAMBU_VERSION:-latest}
APP_DIR=/opt/bambu-studio
APP=$APP_DIR/squashfs-root

apt-get update
apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        jq \
        fonts-noto-cjk \
        gstreamer1.0-libav \
        gstreamer1.0-plugins-bad \
        gstreamer1.0-plugins-good \
        libegl1 \
        libgl1 \
        libgl1-mesa-dri \
        libglu1-mesa \
        libgtk-3-0 \
        libwebkit2gtk-4.1-0 \
        mesa-utils \
        xdg-utils

if [ "$BAMBU_VERSION" = "latest" ]; then
    API=https://api.github.com/repos/bambulab/BambuStudio/releases/latest
else
    API=https://api.github.com/repos/bambulab/BambuStudio/releases/tags/$BAMBU_VERSION
fi

# GitHub Actions passes a token as a build secret to avoid the anonymous rate limit
set +x
AUTH=()
if [ -s /run/secrets/github_token ]; then
    AUTH=(-H "Authorization: Bearer $(cat /run/secrets/github_token)")
fi
curl -fsSL --retry 5 "${AUTH[@]}" "$API" -o /tmp/release.json
set -x

# The file name changes between releases: ubu24, ubuntu24.04, ubuntu-24.04
ASSET=$(jq -c '[.assets[] | select(.name | test("ubu(ntu)?[-_]?24.*\\.AppImage$"; "i"))][0] // empty' /tmp/release.json)
[ -n "$ASSET" ] || { echo "No Ubuntu 24.04 AppImage in this release"; jq -r '.assets[].name' /tmp/release.json; exit 1; }
echo "Installing Bambu Studio $(jq -r .tag_name /tmp/release.json)"

mkdir -p $APP_DIR
cd $APP_DIR
curl -fsSL --retry 5 -o BambuStudio.AppImage "$(jq -r .browser_download_url <<< "$ASSET")"
DIGEST=$(jq -r '.digest // empty' <<< "$ASSET")
[ -z "$DIGEST" ] || echo "${DIGEST#sha256:}  BambuStudio.AppImage" | sha256sum -c -
chmod +x BambuStudio.AppImage
./BambuStudio.AppImage --appimage-extract > /dev/null
rm BambuStudio.AppImage /tmp/release.json

# AppRun replaces the library path, which would hide the NVIDIA libraries Kasm mounts for GPU sessions
sed -i 's@^export LD_LIBRARY_PATH="$DIR/bin"$@export LD_LIBRARY_PATH="$DIR/bin:$LD_LIBRARY_PATH"@' $APP/AppRun

# Fail the build, not the session, if a new release needs a library this image doesn't have
if LD_LIBRARY_PATH=$APP/bin ldd $APP/bin/bambu-studio | grep "not found"; then
    exit 1
fi

cp "$(dirname "$0")/launcher.sh" $APP_DIR/launcher.sh
chmod +x $APP_DIR/launcher.sh

ICON=$(find $APP/resources/images -name 'BambuStudio_192px.png' | head -1)
DESKTOP=$(find $APP -maxdepth 1 -name '*.desktop' | head -1)
sed -i -e "s@^Exec=.*@Exec=$APP_DIR/launcher.sh %U@" -e "s@^Icon=.*@Icon=${ICON:-$APP/BambuStudio.png}@" "$DESKTOP"
install -m 755 "$DESKTOP" /usr/share/applications/BambuStudio.desktop
install -m 755 "$DESKTOP" $HOME/Desktop/BambuStudio.desktop
update-desktop-database /usr/share/applications || true

# The AppImage extracts with root-only folders
chown -R 1000:1000 $APP_DIR
chmod -R a+rX $APP_DIR

apt-get clean
rm -rf /var/lib/apt/lists/*
