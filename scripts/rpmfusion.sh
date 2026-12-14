#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

rpmfusion::add ()
{
    dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-rawhide.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-rawhide.noarch.rpm"
}

rpmfusion::add
