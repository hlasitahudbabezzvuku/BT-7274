#!/usr/bin/env bash

log::_color ()
{
    [[ "${WINSTON_NOCOLOR}" == false ]] && printf '\033[1;3%im' "${1}"
}

log::_reset ()
{
    [[ "${WINSTON_NOCOLOR}" == false ]] && printf '\033[0m'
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

log::trace ()
{
    printf '[%sTRACE%s]: Printing stack trace:\n' "$( tput setaf 2 )" "$( tput sgr0 )" 1>&2

    for ((i = 0; i < ${#FUNCNAME[@]} - 2; i++)); do
        printf 'Error in function %s at line %s\n' "${FUNCNAME[i + 1]}()" "${BASH_LINENO[i]}" 1>&2
    done

    unset dep
}
