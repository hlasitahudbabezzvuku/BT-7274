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

finalize::cleanup ()
{
    rm -rf \
        /tmp/akmods \
        /tmp/build \
        /var/cache/libdnf5 \
        /var/log/dnf*

    dnf clean all
}

finalize::run ()
{
    declare -r VARIANT="${1:?Usage: finalize::run <variant>}"
    declare -r VARIANT_FILE="/tmp/build/variants/${VARIANT}.sh"

    if [[ ! -f "${VARIANT_FILE}" ]]; then
        log::error "variant definition '${VARIANT_FILE}' not found"
    fi

    # shellcheck source=/dev/null
    source "${VARIANT_FILE}"

    if [[ -n "${VARIANT_TARGET}" ]]; then
        systemctl set-default "${VARIANT_TARGET}"
    fi

    if [[ "${VARIANT_INITRAMFS}" == "true" ]]; then
        declare -r KERNEL_VERSION="$( rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core )"

        depmod -a "${KERNEL_VERSION}"
        dracut --no-hostonly --kver "${KERNEL_VERSION}" --reproducible -v --add ostree --force \
            "/usr/lib/modules/${KERNEL_VERSION}/initramfs.img"
    fi

    finalize::cleanup
    bootc container lint
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    finalize::run "${@}"
fi
