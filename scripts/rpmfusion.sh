#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_log.sh"
source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_env.sh"

for tool in rpm dnf; do
    if ! env::require "${tool}"; then
        log::error "could not find '${tool}'"
    fi
done

rpmfustion::add ()
{
    declare -r FEDORA_VERSION="$( rpm -E %fedora )"

    dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
}

rpmfustion::add
