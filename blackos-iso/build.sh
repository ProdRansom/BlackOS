#!/bin/bash
# Builds the BlackOS 2.0 ISO.  Usage:  ./build.sh
# Needs: Debian 13, ~15 GB free disk, internet. Takes 30-90 minutes the first time.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SHELL_SRC="${SHELL_SRC:-$HOME/blackos-shell}"
INC="$HERE/config/includes.chroot"
cd "$HERE"

step() { echo; echo "=== $* ==="; }

step "1/7 Checking disk space and inputs"
free_gb=$(df --output=avail -BG "$HERE" | tail -1 | tr -dc 0-9)
echo "free space: ${free_gb} GB"
[ "$free_gb" -ge 15 ] || { echo "Need at least 15 GB free here. Stopping."; exit 1; }
for f in "$SHELL_SRC/CMakeLists.txt" "$SHELL_SRC/qml/bg.png" "$SHELL_SRC/qml/fonts/RCRocket-Regular.otf"; do
    [ -f "$f" ] || { echo "Missing: $f"; exit 1; }
done

step "2/7 Installing build tools"
sudo apt-get update -qq
sudo apt-get install -y -qq live-build  isolinux  syslinux-common syslinux-utils python3-pil cmake g++ qt6-base-dev qt6-declarative-dev >/dev/null

step "3/7 Checking that every package in the list exists in Debian"
missing=()
while read -r p; do
    [ -z "$p" ] && continue
    apt-cache show "$p" >/dev/null 2>&1 || missing+=("$p")
done < <(grep -v '^\s*#' config/package-lists/blackos.list.chroot | tr -s ' \t' '\n')
if [ ${#missing[@]} -gt 0 ]; then
    echo "These packages were not found: ${missing[*]}"
    echo "Fix config/package-lists/blackos.list.chroot and run again."
    exit 1
fi
echo "all packages found"

step "4/7 Building blackos-shell into the image"
rm -rf "$SHELL_SRC/build"
cmake -S "$SHELL_SRC" -B "$SHELL_SRC/build" -DCMAKE_INSTALL_PREFIX=/usr >/dev/null
cmake --build "$SHELL_SRC/build" -j"$(nproc)"
DESTDIR="$INC" cmake --install "$SHELL_SRC/build" >/dev/null
echo "installed into includes.chroot"

step "5/7 Making artwork (logo, boot splash, installer slides)"
python3 assets/make_art.py "$SHELL_SRC/qml/bg.png" "$SHELL_SRC/qml/fonts/RCRocket-Regular.otf" "$INC"

step "6/7 Branding the boot menu"
rm -rf config/bootloaders && mkdir -p config/bootloaders
for d in /usr/share/live/build/bootloaders/*/; do
    name=$(basename "$d")
    case "$name" in pxelinux|extlinux) continue ;; esac
    cp -rL "$d" "config/bootloaders/$name"
done
grep -rlI "Live system" config/bootloaders | while read -r f; do
    sed -ri -e 's/Live system \(@FLAVOUR@ fail-safe mode\)/BlackOS (safe graphics)/g' \
            -e 's/Live system \(@FLAVOUR@\)/Try or Install BlackOS/g' \
            -e 's/Live system/BlackOS/g' "$f"
done
python3 - "$INC/usr/share/blackos/wallpaper.png" <<'PY'
import base64, glob, io, sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
s = max(640 / im.width, 480 / im.height)
im = im.resize((int(im.width * s) + 1, int(im.height * s) + 1))
l, t = (im.width - 640) // 2, (im.height - 480) // 2
im = im.crop((l, t, l + 640, t + 480))
for p in glob.glob("config/bootloaders/*/splash.png"):
    im.save(p)
buf = io.BytesIO(); im.save(buf, "PNG")
svg = ('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="640" height="480">'
       '<image width="640" height="480" xlink:href="data:image/png;base64,%s"/></svg>' % base64.b64encode(buf.getvalue()).decode())
for p in glob.glob("config/bootloaders/*/splash.svg*"):
    open(p, "w").write(svg)
print("boot menu splash replaced")
PY

step "7/7 Building the ISO (this is the long part)"
sudo lb clean >/dev/null 2>&1 || true
compression=()
if grep -rqs -- "chroot-squashfs-compression-type" /usr/lib/live/build/; then
    compression=(--chroot-squashfs-compression-type xz)
fi
sudo lb config \
    --distribution trixie \
    --archive-areas "main contrib non-free non-free-firmware" \
    --debian-installer none \
    --firmware-chroot false \
    --firmware-binary false \
    --bootappend-live "boot=live components quiet splash live-config.user-fullname=BlackOS" \
    --iso-application "BlackOS" \
    --iso-publisher "Caiden" \
    --iso-volume "BlackOS 2.0" \
    --image-name blackos-2.0 \
    --binary-images iso-hybrid \
    --memtest none \
    "${compression[@]}"
sudo lb build 2>&1 | tee build.log
iso=$(ls -1 blackos-2.0*.iso 2>/dev/null | head -1)
if [ -n "$iso" ]; then
    echo; echo "DONE: $HERE/$iso ($(du -h "$iso" | cut -f1))"
else
    echo; echo "No ISO was made. The reason is near the end of build.log:"; tail -25 build.log
    exit 1
fi
