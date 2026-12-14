#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "_log.sh"
source "_env.sh"

if ! env::require "dnf"; then
    log::error "could not find '${i}'"
fi

main::main ()
{
    declare -r VARIANT="${1:?Usage: $0 <variant>}"
    declare -r PKG_FILE="/tmp/build/variants/${VARIANT}.packages"

    if [[ -d "/tmp/build/files/${VARIANT}" ]]; then
        cp -a "/tmp/build/files/${VARIANT}/." /
    fi

    source "${PKG_FILE}"

    if [[ -z "${PACKAGES}" ]]; then
        log::error "could not load package list"
    fi

    for pkg in /tmp/akmods/*.rpm; do
        pkgs+=( "${pkg}" )
    done

    if [[ ${#pkgs[@]} -eq 0 ]]; then
        log::info "no packages to install for variant '${VARIANT}'"
        exit 0
    fi

    dnf install -y \
        --allowerasing \
        --nogpgcheck \
        --setopt=install_weak_deps=False \
        --exclude=PackageKit-gstreamer-plugin \
        "${pkgs[@]}"
}

main::main "${@}"
