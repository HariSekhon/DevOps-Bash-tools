#!/usr/bin/env bash
# shellcheck disable=SC2230
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: circa 2006 - 2012 (forked from .bashrc)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn
#  and optionally send me feedback
#
#  https://www.linkedin.com/in/HariSekhon
#

# ============================================================================ #
#                                 B r o w e r s
# ============================================================================ #

bash_tools="${bash_tools:-$(dirname "${BASH_SOURCE[0]}")/..}"

# shellcheck disable=SC1090,SC1091
. "$bash_tools/.bash.d/os_detection.sh"

DEFAULT_SEARCH="https://google.com"

browser(){
    if [ -n "${BROWSER:-}" ]; then
        "$BROWSER" "${*:-"$DEFAULT_SEARCH"}"
    else
        # handled better in open.sh now
        "$bash_tools/bin/open.sh" "${*:-$DEFAULT_SEARCH}"
    fi
    #elif is_mac; then
    #    open "${*:-"$DEFAULT_SEARCH"}"
    #else  # assume Linux
    #    xdg-open "${*:-"$DEFAULT_SEARCH"}"
    #    return 1
    #fi
}

#browse(){
#    if isGit . &>/dev/null && git remote -v | grep -qi http; then
#        gitbrowse "$@"
#    else
#        browser "$@"
#    fi
#}

brave(){
    "$bash_tools/internet/brave.sh" "$@"
    # duplicate logic, not as good as the script, just enforce script offload
    #if [ -x "$bash_tools/internet/brave.sh" ]; then
    #    "$bash_tools/internet/brave.sh" "$@"
    #elif is_mac; then
    #    # opens in most recent Brave window
    #    # could use one of these: --new --args --incognito --new-window
    #    open -a 'Brave' "${*:-"$DEFAULT_SEARCH"}"
    #else
    #    checkprog brave || return 1
    #    brave "${*:-"$DEFAULT_SEARCH"}" &
    #fi
}

chrome(){
    "$bash_tools/internet/chrome.sh" "$@"
    # duplicate logic, not as good as the script, just enforce script offload
    #if [ -x "$bash_tools/internet/chrome.sh" ]; then
    #    "$bash_tools/internet/chrome.sh" "$@"
    #elif is_mac; then
    #    # opens in most recent Chrome window
    #    # could use one of these: --new --args --incognito --new-window
    #    open -a 'Google Chrome' "${*:-https://www.google.com}"
    #else
    #    checkprog google-chrome || return 1
    #    google-chrome "${*:-"$DEFAULT_SEARCH"}" &
    #fi
}

firefox(){
    "$bash_tools/internet/firefox.sh" "$@"
}

ff(){
    firefox "$@"
    # duplicate logic, not as good as the script, just enforce script offload
    #if [ -x "$bash_tools/internet/firefox.sh" ]; then
    #    "$bash_tools/internet/firefox.sh" "$@"
    #elif is_mac; then
    #    open -a 'Firefox' "https://${*:-"$DEFAULT_SEARCH"}"
    #else
    #    checkprog firefox || return 1
    #    firefox "${*:-"$DEFAULT_SEARCH"}" &
    #fi
}

gg(){
    if [ -z "$*" ]; then
        browser &
    else
        searchterm="${*// /%20}"
        browser "https://www.google.com/search?q=$searchterm" &
    fi
}
