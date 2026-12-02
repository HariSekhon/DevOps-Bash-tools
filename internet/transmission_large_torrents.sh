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

Runs against localhost RPC as this has no authentication so this is only safe to run locally on your private machine
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<GB>]"

help_usage "$@"

max_args 1 "$@"

gb="${1:-3}"

is_int "$gb" || usage "GB arg must be an integer"

RPC_URL="http://localhost:9091/transmission/rpc"

# 3GB
LIMIT=$((gb * 1024 * 1024 * 1024))

rpc() {
    local response session_id

    response=$(command curl -sS -D - -o /dev/null "$RPC_URL" \
        -H "Content-Type: application/json" \
        -d '{"method":"session-get"}' \
        -w '\n%{http_code}') || return 1

    session_id=$(printf '%s\n' "$response" |
        awk 'BEGIN { IGNORECASE=1 } /^X-Transmission-Session-Id:/ {
            sub(/\r$/, "")
            sub(/^[^:]*:[[:space:]]*/, "")
            print
        }')

    command curl -fsS "$RPC_URL" \
        -H "Content-Type: application/json" \
        -H "X-Transmission-Session-Id: $session_id" \
        -d '{"method":"torrent-get","arguments":{"fields":["id","name","totalSize"]}}'
}

rpc | jq -r --argjson limit "$LIMIT" '
    .arguments.torrents
    | map(select(.totalSize > $limit))
    | sort_by(-.totalSize)[]
    | "\((.totalSize / 1073741824 * 100 | floor) / 100) GB\t\(.name)"
'
