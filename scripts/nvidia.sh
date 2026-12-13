#!/usr/bin/env bash
set -euo pipefail

KERNEL_VERSION="$( rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core )"

dnf install -y fedora-repos-archive
dnf install -y akmod-nvidia "kernel-devel-${KERNEL_VERSION}" gcc openssl cpio

install -o root -g akmods -m 0640 /run/secrets/mok.key /etc/pki/akmods/private/private_key.priv
akmods --force --kernels "${KERNEL_VERSION}"
rm -f /etc/pki/akmods/private/private_key.priv

KMOD_RPM=( /var/cache/akmods/nvidia/kmod-nvidia-"${KERNEL_VERSION}"-*.rpm )
ls -la "${KMOD_RPM[@]}"

mkdir -p /tmp/verify
rpm2cpio "${KMOD_RPM[0]}" | cpio -idmv -D /tmp/verify
modinfo /tmp/verify/lib/modules/"${KERNEL_VERSION}"/extra/nvidia/nvidia.ko* | grep -E '^(signer|sig_hashalgo):'
