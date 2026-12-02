#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: '{"method":"torrent-get","arguments":{"fields":["id","name","totalSize"]}}' | jq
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
sends a Transmission RPC request after first generating or reusing a session ID via transmission_session_id.sh

The first arg must be a complete JSON payload request

Environment variables:

    TRANSMISSION_HOST (default: http://localhost:9091)
    TRANSMISSION_RPC_URL (default: \$TRANSMISSION_URL/transmission/rpc)
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<json_payload>"

help_usage "$@"

num_args 1 "$@"

json_payload="$1"

if ! is_json "$json_payload"; then
    usage "Invalid payload given, must be valid JSON"
fi

export TRANSMISSION_URL="${TRANSMISSION_URL:-http://localhost:9091}"
export TRANSMISSION_RPC_URL="${TRANSMISSION_RPC_URL:-$TRANSMISSION_URL/transmission/rpc}"

session_id="$("$srcdir/transmission_session_id.sh")"

log "Transmission URL: $TRANSMISSION_URL"
log "Transmission RPC URL: $TRANSMISSION_RPC_URL"
log "Sending Transmission RPC payload: $json_payload"
command curl -sSf \
             -H "Content-Type: application/json" \
             -H "X-Transmission-Session-Id: $session_id" \
             -d "$json_payload" \
             "$TRANSMISSION_RPC_URL"
