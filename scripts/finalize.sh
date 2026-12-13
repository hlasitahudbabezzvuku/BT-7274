#!/usr/bin/env bash
set -euo pipefail

REBUILD_INITRAMFS="${1:-false}"
DEFAULT_TARGET="${2:-}"
KERNEL_VERSION="$( rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core )"

if [[ -n "${DEFAULT_TARGET}" ]]; then
    systemctl set-default "${DEFAULT_TARGET}"
fi

if [[ "${REBUILD_INITRAMFS}" == "true" ]]; then
    depmod -a "${KERNEL_VERSION}"
    dracut --no-hostonly --kver "${KERNEL_VERSION}" --reproducible -v --add ostree --force \
        "/usr/lib/modules/${KERNEL_VERSION}/initramfs.img"
fi

rm -rf /tmp/akmods /tmp/build /var/cache/libdnf5 /var/log/dnf*
dnf clean all
bootc container lint
