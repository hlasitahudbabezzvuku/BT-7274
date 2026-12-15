# Variant definition: core
# shellcheck shell=bash disable=SC2034

VARIANT_STEPS=( rpmfusion packages finalize )
VARIANT_TARGET="multi-user.target"
VARIANT_INITRAMFS=false
VARIANT_REMOVE=( "nano" "vim-minimal" )
VARIANT_EXCLUDES=()
VARIANT_PACKAGES=(
    # RPM Fusion
    "rpmfusion-free-appstream-data"
    "rpmfusion-nonfree-appstream-data"

    # Essential Firmware
    "NetworkManager-wifi"
    "iwlwifi-mvm-firmware"
    "iwlwifi-dvm-firmware"
    "atheros-firmware"
    "realtek-firmware"
    "mt7xxx-firmware"
    "brcmfmac-firmware"

    # Drivers
    "intel-media-driver"
    "mesa-va-drivers-freeworld"

    # Services
    "syncthing"

    # Core Utilities
    "git"
    "neovim"
    "chezmoi"
    "toolbox"
)
