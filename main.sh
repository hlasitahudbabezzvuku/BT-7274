#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

root_dir="$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )"

source "${root_dir}/scripts/_log.sh"
source "${root_dir}/scripts/_env.sh"

main::nvidia::verify ()
{
    declare -r KERNEL_VERSION="${1}"
    declare -a KMOD_RPM=( /var/cache/akmods/nvidia/kmod-nvidia-"${KERNEL_VERSION}"-*.rpm )

    if [[ ! -e "${KMOD_RPM[0]}" ]]; then
        log::error "no NVIDIA kernel module RPM found for '${KERNEL_VERSION}'"
    fi

    ls -la "${KMOD_RPM[@]}"

    mkdir -p /tmp/verify
    rpm2cpio "${KMOD_RPM[0]}" | cpio -idm --directory=/tmp/verify
    find /tmp/verify -name 'nvidia.ko*' -exec modinfo {} + | grep -E '^(signer|sig_hashalgo):'
    log::info "NVIDIA kernel module signature verified"

    rm -rf /tmp/verify
}

main::nvidia ()
{
    declare -r KERNEL_VERSION="$( env::kernel_version )"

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

    main::nvidia::verify "${KERNEL_VERSION}"
}

main::build ()
{
    declare -r VARIANT="${1:?Usage: ${0} [--akmod] | <variant>}"
    declare -r VARIANT_FILE="${root_dir}/variants/${VARIANT}.sh"
    declare -r SCRIPTS_DIR="${root_dir}/scripts"

    if [[ ! -f "${VARIANT_FILE}" ]]; then
        log::error "variant definition '${VARIANT_FILE}' not found"
    fi

    # shellcheck source=/dev/null
    source "${VARIANT_FILE}"

    if [[ ${#VARIANT_STEPS[@]} -eq 0 ]]; then
        log::error "variant '${VARIANT}' defines no build steps"
    fi

    for step in "${VARIANT_STEPS[@]}"; do
        if [[ ! -x "${SCRIPTS_DIR}/${step}.sh" ]]; then
            log::error "unknown build step '${step}'"
        fi
        log::info "running step '${step}' for variant '${VARIANT}'"
        "${SCRIPTS_DIR}/${step}.sh" "${VARIANT}"
    done
}

main::main ()
{
    if [[ "${1:-}" == "--akmod" ]]; then
        main::nvidia
    else
        main::build "${@}"
    fi
}

main::main "${@}"
