#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "_log.sh"
source "_env.sh"

if ! env::require "rpm" || ! env::require "dnf"; then
    log::error "could not find '${i}'"
fi

main::verify ()
{
    declare -r KMOD_RPM=( /var/cache/akmods/nvidia/kmod-nvidia-"${KERNEL_VERSION}"-*.rpm )
    ls -la "${KMOD_RPM[@]}"

    mkdir -p /tmp/verify
    pushd /tmp/verify 
    rpm2cpio "${KMOD_RPM[0]}" | cpio -idmv
    popd

    find /tmp/verify -name 'nvidia.ko*' -exec modinfo {} + | grep -E '^(signer|sig_hashalgo):'
}

main::main ()
{
    declare -r KERNEL_VERSION="$( rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core )"

    dnf install -y \
        "kernel-devel-${KERNEL_VERSION}" \
        "gcc" \
        "openssl" \
        "cpio" \
        "akmod-nvidia"

    install -D -o root -g akmods -m 0644 /tmp/build/mok.der /etc/pki/akmods/certs/public_key.der
    install -D -o root -g akmods -m 0640 /run/secrets/mok_key /etc/pki/akmods/private/private_key.priv
    akmods --force --kernels "${KERNEL_VERSION}"

    rm -f /etc/pki/akmods/private/private_key.priv

    main::verify 
}

main::main "${@}"
