#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: '{"method":"session-get"}'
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
Sends a Transmission RPC request, adding basic HTTP authentication
if the following authentication variables are setto any non-blank value

    TRANSMISSION_USERNAME
    TRANSMISSION_PASSWORD

Other environment variables:

    TRANSMISSION_HOST (default: http://localhost:9091)
    TRANSMISSION_RPC_URL (default: \$TRANSMISSION_URL/transmission/rpc)
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="</path> <json_payload> [<curl_options>]"

help_usage "$@"

min_args 1 "$@"

json_payload="$1"
shift || :

TRANSMISSION_URL="${TRANSMISSION_URL:-http://localhost:9091}"
TRANSMISSION_RPC_URL="${TRANSMISSION_RPC_URL:-$TRANSMISSION_URL/transmission/rpc}"

log "Transmission URL: $TRANSMISSION_URL"
log "Transmission RPC URL: $TRANSMISSION_RPC_URL"
log "Sending Transmission RPC payload: $json_payload"

if ! is_blank "${TRANSMISSION_USERNAME:-}" &&
   ! is_blank "${TRANSMISSION_PASSWORD:-}"; then
    export USERNAME="$TRANSMISSION_USERNAME"
    export PASSWORD="$TRANSMISSION_PASSWORD"
    log "Sending Transmission RPC request with authentication"
    # not using -f because we get expect the 'HTTP/1.1 409 Conflict' without requesting a
    # valid X-Transmission-Session-Id in the first request ie '{"method":"session-get"}'
    "$srcdir/../bin/curl_auth.sh" -sS \
                                  -H "Content-Type: application/json" \
                                  -d "$json_payload" \
                                  "$TRANSMISSION_RPC_URL" "$@"
else
    log "Sending Transmission RPC request without authentication"
    command curl -sS \
                 -H "Content-Type: application/json" \
                 -d "$json_payload" \
                 "$TRANSMISSION_RPC_URL" "$@"
fi
