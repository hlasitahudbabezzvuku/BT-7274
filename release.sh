#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

root="$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )"

source "${root}/scripts/_lib.sh"

declare -r WORK_DIR="${root}/work"

release::fetch ()
{
    declare -r BASE_URL="https://dl.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VERSION}/Everything/x86_64/iso"

    mkdir -p "${WORK_DIR}"

    declare -r CHECKSUM_FILE="$( curl -fsSL "${BASE_URL}/" | grep -oE 'Fedora-Everything-[^"]+x86_64-CHECKSUM' | head -n1 )"
    curl -fSLO --output-dir "${WORK_DIR}" "${BASE_URL}/${CHECKSUM_FILE}"

    declare -r ISO_FILE="$( grep -oE 'Fedora-Everything-netinst-x86_64-[^ )]+\.iso' "${WORK_DIR}/${CHECKSUM_FILE}" | head -n1 )"
    curl -fSLO --output-dir "${WORK_DIR}" "${BASE_URL}/${ISO_FILE}"

    ( cd "${WORK_DIR}" && sha256sum -c --ignore-missing "${CHECKSUM_FILE}" )
    mv "${WORK_DIR}/${ISO_FILE}" "${WORK_DIR}/base-netinst.iso"
}

release::generate ()
{
    declare -rx VARIANT="${1:?Usage: release.sh generate <variant>}"

    if [[ ! -f "${WORK_DIR}/base-netinst.iso" ]]; then
        log::error "base ISO not found; run 'release.sh fetch' first"
    fi

    mkdir -p "${WORK_DIR}/out"

    # mkksiso needs loop devices for the EFI boot image, hence --privileged
    docker run --rm --privileged \
        -e IMAGE_NS -e FEDORA_VERSION -e VARIANT \
        -v "${root}:/src:Z" -w /src \
        "quay.io/fedora/fedora:${FEDORA_VERSION}" \
        bash -euxo pipefail -c '
            dnf install -y lorax

            sed -e "s|__IMAGE_NAMESPACE__|${IMAGE_NS}|g" \
                -e "s|__VARIANT__|${VARIANT}|g" \
                -e "s|__FEDORA_VERSION__|${FEDORA_VERSION}|g" \
                kickstart/template.ks > "work/${VARIANT}.ks"

            mkksiso --ks "work/${VARIANT}.ks" work/base-netinst.iso \
                "work/out/bt7274-${VARIANT}-f${FEDORA_VERSION}-netinst.iso"
        '
}

release::release ()
{
    declare -r CMD="${1:?Usage: ${0} fetch | generate <variant>}"

    case "${CMD}" in
        fetch)
            release::fetch
            ;;
        generate)
            shift
            release::generate "${@}"
            ;;
        *)
            log::error "unknown command '${CMD}'"
            ;;
    esac
}

release::release "${@}"
