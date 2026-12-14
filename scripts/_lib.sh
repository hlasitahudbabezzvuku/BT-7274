#!/usr/bin/env bash

log::_color ()
{
    printf '\033[1;3%im' "${1}"
}

log::_reset ()
{
    printf '\033[0m'
}

log::_print ()
{
    printf '[%s%s%s]: %s\n' "$( log::_color "${2}" )" "${1}" "$( log::_reset )" "${3}" 1>&2
}

log::info ()
{
    log::_print "INFO" 4 "${1}"
}

log::warn ()
{
    log::_print "WARNING" 3 "${1}"
}

log::error ()
{
    log::_print "ERROR" 1 "${1}"
    exit 1
}

env::require ()
{
    if ! type -p "${1}" &>/dev/null; then
        return 1
    else
        return 0
    fi
}

env::kver ()
{
    rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core
}
