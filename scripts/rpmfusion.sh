#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

source "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )/_lib.sh"

rpmfusion::add ()
{
    declare -r REPO_DIR="/etc/yum.repos.d"

    mkdir -p "${REPO_DIR}"

    for sub in free nonfree; do
        cat > "${REPO_DIR}/rpmfusion-${sub}-rawhide.repo" <<EOF
[rpmfusion-${sub}-rawhide]
name=RPM Fusion for Fedora Rawhide - ${sub^}
metalink=https://mirrors.rpmfusion.org/metalink?repo=${sub}-fedora-rawhide&arch=\$basearch
enabled=1
type=rpm-md
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://rpmfusion.org/keys?action=AttachFile&do=get&target=RPM-GPG-KEY-rpmfusion-${sub}-fedora-2020
EOF
    done

    log::info "rpmfusion rawhide repositories enabled"
}

rpmfusion::add
