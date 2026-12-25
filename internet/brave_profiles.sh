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
Parses Brave browser's local state and lists the users and profile names to be passed to the brave command
when using automation like brave.sh multi-url stdin staggered opening

Uses jq to parse the Brave local state, attempts to install jq if not present using whichever package manager
is available

Written for Linux and Mac
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

no_more_args "$@"

if is_mac; then
    brave_local_state="$HOME/Library/Application Support/BraveSoftware/Brave-Browser/Local State"
elif is_linux; then
    brave_local_state="${XDG_CONFIG_HOME:-$HOME/.config}/BraveSoftware/Brave-Browser/Local State"
else
    usage "Unsupported OS - only written for Linux and Mac"
fi

if [ ! -f "$brave_local_state" ]; then
    die "ERROR: Brave Local State file not found: $brave_local_state - is Brave installed and has it been run at least once?"
fi

if ! type -P jq &>/dev/null; then
    "$srcdir/../packages/install_packages_if_absent.sh" jq
fi

if ! type -P column &>/dev/null; then
    die "ERROR: column not found in PATH - required to format the output (usually provided by util-linux or bsdmainutils)"
fi

jq -r '
    (.profile.info_cache // {}) |
    to_entries[] |
    "\(.key)\t\(.value.name // .key)"
' \
"$brave_local_state" |
column -t -s $'\t'
