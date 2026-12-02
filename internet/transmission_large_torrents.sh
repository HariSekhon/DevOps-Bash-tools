#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-03 02:18:22 +0800 (Thu, 03 Dec 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn and optionally send me feedback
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
Uses Transmission RPC to find torrents that will download more than N GB (default: 3 GB)

Output:

    <NN.NN> GB    <ID>    <NAME>


Uses adjacent script transmission_rpc.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<GB>]"

help_usage "$@"

max_args 1 "$@"

gb="${1:-3}"

is_int "$gb" || usage "GB arg must be an integer"

export TRANSMISSION_URL="${TRANSMISSION_URL:-http://localhost:9091}"
export TRANSMISSION_RPC_URL="${TRANSMISSION_RPC_URL:-$TRANSMISSION_URL/transmission/rpc}"

# 3GB
LIMIT=$((gb * 1024 * 1024 * 1024))

"$srcdir/transmission_rpc.sh" '{"method":"torrent-get","arguments":{"fields":["id","name","totalSize"]}}' |
jq -r --argjson limit "$LIMIT" '
    .arguments.torrents
    | map(select(.totalSize > $limit))
    | sort_by(-.totalSize)[]
    | "\((.totalSize / 1073741824 * 100 | floor) / 100) GB\t\(.id)\t\(.name)"
' |
column -t -s $'\t'
