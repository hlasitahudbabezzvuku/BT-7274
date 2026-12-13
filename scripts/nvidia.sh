#!/usr/bin/env bash
set -euo pipefail

KERNEL_VERSION="$( rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core )"

dnf install -y fedora-repos-archive
dnf install -y akmod-nvidia "kernel-devel-${KERNEL_VERSION}" gcc openssl cpio

install -D -o root -g akmods -m 0644 /tmp/build/mok.der /etc/pki/akmods/certs/public_key.der
install -D -o root -g akmods -m 0640 /run/secrets/mok_key /etc/pki/akmods/private/private_key.priv

akmods --force --kernels "${KERNEL_VERSION}"
rm -f /etc/pki/akmods/private/private_key.priv

KMOD_RPM=( /var/cache/akmods/nvidia/kmod-nvidia-"${KERNEL_VERSION}"-*.rpm )
ls -la "${KMOD_RPM[@]}"

mkdir -p /tmp/verify
( cd /tmp/verify && rpm2cpio "${KMOD_RPM[0]}" | cpio -idmv )
find /tmp/verify -name 'nvidia.ko*' -exec modinfo {} + | grep -E '^(signer|sig_hashalgo):'
