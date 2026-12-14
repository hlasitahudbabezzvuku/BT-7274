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

main::cleanup ()
{
    rm -rf \
        /tmp/akmods \
        /tmp/build \
        /var/cache/libdnf5 \
        /var/log/dnf*

    dnf clean all
}

main::main ()
{
    declare -r REBUILD_INITRAMFS="${1:-false}"
    declare -r DEFAULT_TARGET="${2:-}"
    declare -r KERNEL_VERSION="$( rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core )"

    if [[ -n "${DEFAULT_TARGET}" ]]; then
        systemctl set-default "${DEFAULT_TARGET}"
    fi

    if [[ "${REBUILD_INITRAMFS}" == "true" ]]; then
        depmod -a "${KERNEL_VERSION}"
        dracut --no-hostonly --kver "${KERNEL_VERSION}" --reproducible -v --add ostree --force \
            "/usr/lib/modules/${KERNEL_VERSION}/initramfs.img"
    fi

    main::cleanup
    bootc container lint
}

main::main "${@}"
