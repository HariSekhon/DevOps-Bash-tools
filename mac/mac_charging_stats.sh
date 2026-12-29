#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-28 00:23:32 +0800 (Mon, 28 Dec 2026)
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
Outputs the Mac charging status and charging Watts
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

mac_only

# what it's actually drawing
#ioreg -rc AppleSmartBattery |
#awk -F' = ' '
#    /"Voltage" =/   { volts=$2 }
#    /"Amperage" =/  { amps=$2 }
#    /"IsCharging" =/ { is_charging=$2 }
#    END {
#        watts = ( volts * amps ) / 1000000
#        if ( watts < 0 ) watts = -watts
#        printf "Charging: %s\nApprox. wattage: %.1f W\n", (is_charging == "Yes" || is_charging == "1" ? "yes" : "no"), watts
#    }'

system_profiler SPPowerDataType |
grep -E 'Charging:|Wattage|State of Charge' |
sed 's/^[[:space:]]*//' |
sort -u
