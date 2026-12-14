#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_log.sh"
source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_env.sh"

if ! env::require "dnf"; then
    log::error "could not find 'dnf'"
fi

packages::overlay ()
{
    if [[ -d "/tmp/build/files/${1}" ]]; then
        cp -a "/tmp/build/files/${1}/." /
    fi
}

packages::install ()
{
    declare -r VARIANT="${1:?Usage: packages::install <variant>}"
    declare -r VARIANT_FILE="/tmp/build/variants/${VARIANT}.sh"
    declare -a args=()
    declare -a akmods=()

    if [[ ! -f "${VARIANT_FILE}" ]]; then
        log::error "variant definition '${VARIANT_FILE}' not found"
    fi

    packages::overlay "${VARIANT}"

    # shellcheck source=/dev/null
    source "${VARIANT_FILE}"

    for pkg in /tmp/akmods/*.rpm; do
        [[ -e "${pkg}" ]] || break
        akmods+=( "${pkg}" )
    done

    if [[ ${#VARIANT_PACKAGES[@]} -eq 0 ]] && [[ ${#akmods[@]} -eq 0 ]]; then
        log::info "no packages to install for variant '${VARIANT}'"
        return 0
    fi

    args=( --allowerasing --nogpgcheck --setopt=install_weak_deps=False )

    if [[ ${#VARIANT_EXCLUDES[@]} -gt 0 ]]; then
        args+=( "--exclude=$( IFS=, ; printf '%s' "${VARIANT_EXCLUDES[*]}" )" )
    fi

    dnf install -y "${args[@]}" "${VARIANT_PACKAGES[@]}" "${akmods[@]}"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    packages::install "${@}"
fi
