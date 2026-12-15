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

browser(){
    if [ -n "${BROWSER:-}" ]; then
        "$BROWSER" "$@"
    elif is_mac; then
        open "${*:-https://google.com}"
    else
        echo "\$BROWSER environment variable not set and not on Mac OSX, not sure which browser to use, aborting..."
        return 1
    fi
}

browse(){
    if isGit . &>/dev/null && git remote -v | grep -qi http; then
        gitbrowse "$@"
    else
        browser "$@"
    fi
}

brave(){
    if [ -x "$bash_tools/internet/brave.sh" ]; then
        "$bash_tools/internet/brave.sh" "$@"
    elif is_mac; then
        # opens in most recent Brave window
        # could use one of these: --new --args --incognito --new-window
        open -a 'Brave' "${*:-https://www.google.com}"
    else
        checkprog brave || return 1
        brave "${*:-https://search.brave.com}" &
    fi
}

chrome(){
    if [ -x "$bash_tools/internet/chrome.sh" ]; then
        "$bash_tools/internet/chrome.sh" "$@"
    elif is_mac; then
        # opens in most recent Chrome window
        # could use one of these: --new --args --incognito --new-window
        open -a 'Google Chrome' "${*:-https://www.google.com}"
    else
        checkprog google-chrome || return 1
        google-chrome "${*:-https://www.google.com}" &
    fi
}

ff(){
    if [ -x "$bash_tools/internet/firefox.sh" ]; then
        "$bash_tools/internet/firefox.sh" "$@"
    elif is_mac; then
        open -a 'Firefox' "https://${*:-www.google.com}"
    else
        checkprog firefox || return 1
        firefox "${*:-https://www.google.com}" &
    fi
}

gg(){
    if [ -z "$*" ]; then
        browser &
    else
        searchterm="${*// /%20}"
        browser "https://www.google.com/search?q=$searchterm" &
    fi
}
