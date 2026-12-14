# Variant definition: nvidia
# shellcheck shell=bash disable=SC2034

VARIANT_STEPS=( packages finalize )
VARIANT_TARGET=""
VARIANT_INITRAMFS=true
VARIANT_REMOVE=()
VARIANT_EXCLUDES=()
VARIANT_PACKAGES=(
    "fedora-repos-archive"
    "xorg-x11-drv-nvidia"
    "xorg-x11-drv-nvidia-cuda"
    "libva-nvidia-driver"
    "nvidia-gpu-firmware"
)
