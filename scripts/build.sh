#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

scripts_dir="$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )"

build::build ()
{
    declare -r VARIANT="${1:?Usage: ${0} <variant>}"

    "${scripts_dir}/packages.sh" "${VARIANT}"
    "${scripts_dir}/finalize.sh" "${VARIANT}"
}

build::build "${@}"
