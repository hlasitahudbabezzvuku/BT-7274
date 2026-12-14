#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C
shopt -s nullglob

source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_log.sh"
source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_env.sh"

if ! env::require "dnf"; then
    log::error "could not find 'dnf'"
fi

main::main ()
{
    declare -r VARIANT="${1:?Usage: $0 <variant>}"
    declare -r PKG_FILE="/tmp/build/variants/${VARIANT}.packages"
    declare -a pkgs=( )
    declare -a akmods=( )

    if [[ ! -f "${PKG_FILE}" ]]; then
        log::error "variant definition '${PKG_FILE}' not found"
    fi

    if [[ -d "/tmp/build/files/${VARIANT}" ]]; then
        cp -a "/tmp/build/files/${VARIANT}/." /
    fi

    # Variant file defines 'pkgs' (and optionally 'akmods')
    # shellcheck source=/dev/null
    source "${PKG_FILE}"

    for pkg in /tmp/akmods/*.rpm; do
        akmods+=( "${pkg}" )
    done

    if [[ ${#pkgs[@]} -eq 0 ]] && [[ ${#akmods[@]} -eq 0 ]]; then
        log::info "no packages to install for variant '${VARIANT}'"
        exit 0
    fi

    dnf install -y \
        --allowerasing \
        --nogpgcheck \
        --setopt=install_weak_deps=False \
        --exclude=PackageKit-gstreamer-plugin \
        "${pkgs[@]}" "${akmods[@]}"
}

main::main "${@}"
