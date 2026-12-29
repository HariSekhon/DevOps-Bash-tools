#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-28 00:32:15 +0800 (Mon, 28 Dec 2026)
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
Checks if the Mac is charging

Requires Charging to be Yes, and Wattage to be 45W+ otherwise exits with an error


Uses the adjacent script:

    mac_charging_stats.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<min_watts>"

help_usage "$@"

max_args 1 "$@"

mac_only

min_watts="${1:-45}"

if ! is_int "$min_watts"; then
    usage "Invalid watts argument given, must be an integer: $min_watts"
fi

output="$("$srcdir/mac_charging_stats.sh")"

echo "$output"
echo

if ! grep -Fxq "Charging: Yes" <<< "$output" &&
   ! grep -Fxq 'State of Charge (%): 100' <<< "$output"; then
    die "WARNING: Mac is not charging!"
fi

watts="$(awk '/^Wattage/{print $NF}' <<< "$output" || :)"

if is_blank "$watts"; then
    die "WARNING: Failed to find Wattage in output!"
elif ! is_int "$watts"; then
    die "WARNING: Wattage is not an integer!"
elif [ "$watts" -lt "$min_watts" ]; then
    die "WARNING: Wattage '$watts' < '$min_watts'"
fi

echo "Charging OK"
