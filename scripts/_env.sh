#!/usr/bin/env bash

env::require ()
{
    if ! type -p "${1}" &>/dev/null; then
        return 1
    else
        return 0
    fi
}

env::kernel_version ()
{
    rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core
}
