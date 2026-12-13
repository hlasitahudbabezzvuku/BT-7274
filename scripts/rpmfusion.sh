#!/usr/bin/env bash
set -euo pipefail

FEDORA_VERSION="$( rpm -E %fedora )"
WITH_ARCHIVE="${1:-false}"

PACKAGES=(
    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm"
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
)

if [[ "${WITH_ARCHIVE}" == "true" ]]; then
    PACKAGES+=( "fedora-repos-archive" )
fi

dnf install -y "${PACKAGES[@]}"
