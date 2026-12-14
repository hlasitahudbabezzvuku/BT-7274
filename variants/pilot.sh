# Variant definition: pilot
# shellcheck shell=bash disable=SC2034

VARIANT_STEPS=( packages finalize )
VARIANT_TARGET="graphical.target"
VARIANT_INITRAMFS=false
VARIANT_EXCLUDES=( "PackageKit-gstreamer-plugin" )
VARIANT_PACKAGES=(
    # Desktop Environment
    "@kde-desktop-environment"

    # Media Essentials
    "ffmpeg"
    "libva-utils"
    "@multimedia"

    # App Delivery
    "flatpak"
)
