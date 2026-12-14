#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_lib.sh"

packages::overlay ()
{
    if [[ -d "/tmp/build/files/${1}" ]]; then
        cp -a "/tmp/build/files/${1}/." /
    fi
}

packages::remove ()
{
    declare -a present=()
    declare -a absent=()

    for pkg in "${VARIANT_REMOVE[@]}"; do
        if rpm -q "${pkg}" &> /dev/null; then
            present+=( "${pkg}" )
        else
            absent+=( "${pkg}" )
        fi
    done

    if [[ ${#present[@]} -gt 0 ]]; then
        log::info "removing packages: ${present[*]}"
        dnf remove -y "${present[@]}"
    fi

    if [[ ${#absent[@]} -gt 0 ]]; then
        log::warn "not installed, nothing to remove: ${absent[*]}"
    fi
}

# Performs the actual dnf installation; akmod RPMs are passed as arguments,
# everything else comes from the variant definition.
packages::install ()
{
    declare -a akmods=( "${@}" )
    declare -a args=( --allowerasing --nogpgcheck --setopt=install_weak_deps=False )

    if [[ ${#VARIANT_EXCLUDES[@]} -gt 0 ]]; then
        args+=( "--exclude=$( IFS=, ; printf '%s' "${VARIANT_EXCLUDES[*]}" )" )
    fi

    dnf install -y "${args[@]}" "${VARIANT_PACKAGES[@]}" "${akmods[@]}"
}

packages::resolve ()
{
    declare -r VARIANT="${1:?Usage: packages::install <variant>}"
    declare -r VARIANT_FILE="/tmp/build/variants/${VARIANT}.sh"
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

    if [[ ${#VARIANT_PACKAGES[@]} -eq 0 ]] && [[ ${#akmods[@]} -eq 0 ]] && [[ ${#VARIANT_REMOVE[@]} -eq 0 ]]; then
        log::info "no package changes for variant '${VARIANT}'"
        return 0
    fi

    if [[ ${#VARIANT_REMOVE[@]} -gt 0 ]]; then
        packages::remove
    fi

    if [[ ${#VARIANT_PACKAGES[@]} -gt 0 ]] || [[ ${#akmods[@]} -gt 0 ]]; then
        packages::install "${akmods[@]}"
    fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    packages::resolve "${@}"
fi
