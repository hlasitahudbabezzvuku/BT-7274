#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

rpmfusion::mirror_list ()
{
    curl -fsSL "https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-rawhide&arch=x86_64" \
        | grep '^https://' \
        | sed 's|/free/fedora/.*||; s|/nonfree/fedora/.*||' \
        | head -5
}

rpmfusion::add ()
{
    declare mirror

    for mirror in $( rpmfusion::mirror_list ); do
        if dnf install -y \
            "${mirror}/free/fedora/rpmfusion-free-release-rawhide.noarch.rpm" \
            "${mirror}/nonfree/fedora/rpmfusion-nonfree-release-rawhide.noarch.rpm" ; then
            return 0
        fi
    done

    echo "rpmfusion: no mirror provided the rawhide release RPMs" 1>&2
    return 1
}

rpmfusion::add
