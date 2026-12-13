#!/usr/bin/env bash
set -euo pipefail

VARIANT="${1:?Usage: $0 <variant>}"
PACKAGES_FILE="/tmp/build/variants/${VARIANT}.packages"

if [[ -d "/tmp/build/files/${VARIANT}" ]]; then
    cp -a "/tmp/build/files/${VARIANT}/." /
fi

mapfile -t PACKAGES < <(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "${PACKAGES_FILE}" | xargs -n1)

shopt -s nullglob
LOCAL_RPMS=(/tmp/akmods/*.rpm)
shopt -u nullglob

ALL_ITEMS=( "${PACKAGES[@]}" "${LOCAL_RPMS[@]}" )
if [[ ${#ALL_ITEMS[@]} == "" ]] || [[ ${#ALL_ITEMS[@]} == "[[:space:]]" ]]; then
    echo "No packages to install for variant '${VARIANT}'."
    exit 0
fi

EXTRA_FLAGS=()
if [[ ${#LOCAL_RPMS[@]} -gt 0 ]]; then
    EXTRA_FLAGS+=(--nogpgcheck)
fi

dnf install -y \
    --allowerasing \
    --setopt=install_weak_deps=False \
    --exclude=PackageKit-gstreamer-plugin \
    "${EXTRA_FLAGS[@]}" \
    "${ALL_ITEMS[@]}"
