#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "_log.sh"
source "_env.sh"

if ! env::require "rpm" || ! env::require "dnf"; then
    log::error "could not find '${i}'"
fi

main::main ()
{
    declare -r FEDORA_VERSION="$( rpm -E %fedora )"

    dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
}

main::main
