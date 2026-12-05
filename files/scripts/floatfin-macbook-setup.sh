#!/usr/bin/bash
set -euo pipefail

# MacBook support for Floatfin's Budgie editions (MacBook Air/Pro, 2012-2017).
#
# Already in the kernel and working: applesmc (fans, keyboard backlight,
# sensors), bcm5974 (trackpad) and snd_hda_intel (speakers and the headphone
# jack). What is missing is the Broadcom BCM4331/BCM4360/BCM4352 Wi-Fi card and
# the FaceTime HD camera, which only live in RPM Fusion, and neither can be
# built at boot on an immutable image.
#
# The approach comes from Floatblue's macbook-setup.sh (itself Aeropulse 7's
# build_files/macbook.sh adapted to an rpm-ostree image): build the akmods for
# the kernels the image ships, then drop the build toolchain again. The module
# that matters is installed as a kmod RPM, so the compiler can go.
#
# Suspend (mem_sleep_default=deep) and the panel self-refresh workaround
# (i915.enable_psr=0) are kernel arguments, not files: the recipe adds them
# with the kargs module. This script only handles drivers and module options.

FEDORA_VERSION="$(rpm -E %fedora)"
PREINSTALLED=/tmp/floatfin-macbook-preinstalled

# Remember what the base image already ships, so the cleanup cannot remove a
# compiler or a header package the edition needs for something else.
: >"${PREINSTALLED}"
for pkg in akmods kmodtool kernel-devel kernel-devel-matched gcc make \
    elfutils-libelf-devel akmod-wl akmod-facetimehd; do
    if rpm -q --quiet "${pkg}"; then
        echo "${pkg}" >>"${PREINSTALLED}"
    fi
done

# The modules compile against the headers of the kernel in the image, not the
# build host's, so the tooling has to be there before the akmods arrive.
dnf install -y akmods kmodtool
# kernel-devel-matched is the meta package that follows the image kernel; the
# plain kernel-devel is the fallback for a release that does not ship it.
dnf install -y kernel-devel-matched || dnf install -y kernel-devel

# bootc images carry OSTREE_VERSION in /etc/os-release, which makes the akmod
# %post build the module through akmodsbuild as root. akmodsbuild refuses to run
# as root and dnf5 treats the failed scriptlet as a failed transaction
# (RHBZ#2459819), so hide it for the install and put it back afterwards. On
# rpm-ostree based images the line is not there and this is a no-op.
OSTREE_VERSION_LINE="$(grep -m1 '^OSTREE_VERSION=' /etc/os-release || true)"
if [[ -n "${OSTREE_VERSION_LINE}" ]]; then
    sed -i '/^OSTREE_VERSION=/d' /etc/os-release
fi

# Budgie Atomic does not carry RPM Fusion; enable it only when the driver
# cannot be found.
if ! dnf install -y akmod-wl; then
    dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
    dnf install -y akmod-wl
fi

# RPM Fusion does not ship the camera akmod for every release, and its firmware
# cannot be shipped either way, so a missing akmod must not fail the image.
dnf install -y akmod-facetimehd ||
    echo "warning: akmod-facetimehd is not available for Fedora ${FEDORA_VERSION}; the camera driver is skipped"

if [[ -n "${OSTREE_VERSION_LINE}" ]]; then
    printf '%s\n' "${OSTREE_VERSION_LINE}" >>/etc/os-release
fi

# akmods cannot build at boot in an immutable image, so compile now. akmods
# (unlike the %post scriptlet) drops to the akmods user for the compile and
# installs the resulting kmod RPM.
mkdir -p /run/akmods /var/log/akmods
shopt -s nullglob
kernels=(/usr/lib/modules/*)
shopt -u nullglob
if (( ${#kernels[@]} == 0 )); then
    echo "error: no kernel found under /usr/lib/modules" >&2
    exit 1
fi
for kernel in "${kernels[@]}"; do
    kernel_version="$(basename "${kernel}")"
    akmods --force --kernels "${kernel_version}" --kmod wl
    akmods --force --kernels "${kernel_version}" --kmod facetimehd ||
        echo "warning: could not build the FaceTime HD camera driver for ${kernel_version}"
done
rm -rf /run/akmods

# applesmc and bcm5974 drive the fans, the backlight and the trackpad; loading
# them explicitly keeps the machine quiet and usable even when udev misses them.
cat >/etc/modules-load.d/floatfin-macbook.conf <<'EOF'
applesmc
bcm5974
EOF

# The codec clicks and pops on these machines when it is power saved.
cat >/etc/modprobe.d/floatfin-macbook.conf <<'EOF'
options snd_hda_intel power_save=0
EOF

# Drop the build-only toolchain again, except anything that was already part of
# the base image. kmod-wl, kmod-facetimehd and broadcom-wl stay installed.
remove=()
for pkg in gcc make kernel-devel kernel-devel-matched akmods kmodtool \
    elfutils-libelf-devel akmod-wl akmod-facetimehd; do
    grep -qx "${pkg}" "${PREINSTALLED}" && continue
    remove+=("${pkg}")
done
if (( ${#remove[@]} )); then
    dnf remove -y "${remove[@]}"
fi

# depmod runs during the removals; prove the Wi-Fi module is still there.
for kernel in "${kernels[@]}"; do
    kernel_version="$(basename "${kernel}")"
    if ! modinfo -k "${kernel_version}" wl >/dev/null 2>&1; then
        echo "error: the wl module disappeared during build-tool cleanup" >&2
        exit 1
    fi
    echo "wl built for ${kernel_version}: $(modinfo -k "${kernel_version}" -F filename wl)"
done
