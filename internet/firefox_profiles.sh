#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-26 01:50:53 +0700 (Sat, 26 Dec 2026)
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

set -euo pipefail
[ -n "${DEBUG:-}" ] && set -x
srcdir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck disable=SC1090,SC1091
. "$srcdir/lib/utils.sh"

# shellcheck disable=SC2034,SC2154
usage_description="
Parses Firefox's profiles.ini and lists the profile paths and names to be passed to the firefox command
when using automation like firefox.sh multi-url stdin staggered opening

Written for Linux and Mac
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

no_more_args "$@"

if is_mac; then
    firefox_profiles_ini="$HOME/Library/Application Support/Firefox/profiles.ini"
elif is_linux; then
    firefox_profiles_ini="$HOME/.mozilla/firefox/profiles.ini"
else
    usage "Unsupported OS - only written for Linux and Mac"
fi

if [ ! -f "$firefox_profiles_ini" ]; then
    die "ERROR: Firefox profiles.ini file not found: $firefox_profiles_ini - is Firefox installed and has it been run at least once?"
fi

if ! type -P column &>/dev/null; then
    die "ERROR: column not found in PATH - required to format the output (usually provided by util-linux or bsdmainutils)"
fi

awk -F= -v profiles_ini="$firefox_profiles_ini" '
    function print_profile() {
        if (section ~ /^Profile[0-9]+$/ && path != "") {
            if (is_relative == "1") {
                profile_path = profiles_dir "/" path
            } else {
                profile_path = path
            }
            printf "%s\t%s\n", profile_path, name != "" ? name : path
        }
    }
    BEGIN {
        profiles_dir = profiles_ini
        sub(/\/profiles\.ini$/, "", profiles_dir)
    }
    /^\[/ {
        print_profile()
        section = $0
        gsub(/[\[\]]/, "", section)
        path = ""
        name = ""
        is_relative = "1"
        next
    }
    section ~ /^Profile[0-9]+$/ {
        key = $1
        value = substr($0, index($0, "=") + 1)
        if (key == "Path") path = value
        else if (key == "Name") name = value
        else if (key == "IsRelative") is_relative = value
    }
    END { print_profile() }
' "$firefox_profiles_ini" |
column -t -s $'\t'
