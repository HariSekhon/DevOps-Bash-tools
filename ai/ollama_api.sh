#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: /tags
#
#  Author: Hari Sekhon
#  Date: 2026-12-07 01:15:51 +0700 (Mon, 07 Dec 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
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
Submits a JSON query to the Ollama API and pretty prints the JSON response

Environment Variables:

    OLLAMA_API_BASE     takes priority (default: \$OLLAMA_URL/api)
    OLLAMA_URL          (default: http://localhost:11434)
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="</path> <json_payload>"

help_usage "$@"

min_args 1 "$@"
max_args 2 "$@"

OLLAMA_URL="${OLLAMA_URL:-http://localhost:11434}"
OLLAMA_API_BASE="${OLLAMA_API_BASE:-$OLLAMA_URL}/api"

path="$1"
json_payload="${2:-}"

path="${path##/}"

command curl -sSf \
     -H 'Content-Type: application/json' \
     "$OLLAMA_API_BASE/$path" \
     ${json_payload:+ -d "$json_payload" } |
jq .
