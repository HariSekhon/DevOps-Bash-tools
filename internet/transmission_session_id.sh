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
Sends a Transmission RPC request to initate a session and returns a validated session ID to use in subsequent requests

If the environment variable TRANSMISSION_SESSION_ID exists, skips the RPC request and
reuses it for efficiency between subsequent embedded calls inside calling scripts

Environment variables:

    TRANSMISSION_HOST (default: http://localhost:9091)
    TRANSMISSION_RPC_URL (default: \$TRANSMISSION_URL/transmission/rpc)
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

TRANSMISSION_URL="${TRANSMISSION_URL:-http://localhost:9091}"
TRANSMISSION_RPC_URL="${TRANSMISSION_RPC_URL:-$TRANSMISSION_URL/transmission/rpc}"

generate_session_id(){
    log "Sending Transmission RPC request to generate Session ID"
    response="$(
        command curl -sS \
                     -D - \
                     -o /dev/null \
                     -H "Content-Type: application/json" \
                     -d '{"method":"session-get"}' \
                     -w '\n%{http_code}' \
                     "$TRANSMISSION_RPC_URL"
    )"

    printf '%s\n' "$response" |
    awk 'BEGIN { IGNORECASE=1 } /^X-Transmission-Session-Id:/ {
        sub(/\r$/, "")
        sub(/^[^:]*:[[:space:]]*/, "")
        print
    }'
}

is_transmission_session_id() {
    local session_id="$1"
    [[ "$session_id" =~ ^[[:alnum:]]{48}$ ]]
}

if ! is_blank "${TRANSMISSION_SESSION_ID:-}"; then
    session_id="$TRANSMISSION_SESSION_ID"
    log "Reusing existing Transmission Session ID from environment: $session_id"
else
    session_id="$(generate_session_id)"
    log "New Transmission Session ID: $session_id"
fi

if ! is_transmission_session_id "$session_id"; then
    die "Invalid Transmission ID returned, verify the code as this format may have changed: $session_id"
fi

echo "$session_id"
