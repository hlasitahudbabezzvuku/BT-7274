# Variant definition: pilot
# shellcheck shell=bash disable=SC2034

VARIANT_STEPS=( packages finalize )
VARIANT_TARGET="graphical.target"
VARIANT_INITRAMFS=false
VARIANT_EXCLUDES=( "PackageKit-gstreamer-plugin" )
VARIANT_PACKAGES=(
    # Wayland Essentials
    "niri"
    "xwayland-satellite"
    "xdg-desktop-portal-gtk"
    "xdg-desktop-portal-gnome"
    "polkit"

    # Media Essentials
    "ffmpeg"
    "libva-utils"
    "@multimedia"

    # Session Tools
    "alacritty"
    "fuzzel"

    # App Delivery
    "flatpak"
)
