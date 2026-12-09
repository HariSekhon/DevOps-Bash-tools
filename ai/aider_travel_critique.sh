#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 16:52:55 +0700 (Wed, 09 Dec 2026)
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
Runs Aider to critique a travel document using the adjacent prompts/travel.md after replacing the filename(s)
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<travel_document_filenames>"

help_usage "$@"

min_args 1 "$@"

# inline
prompt="$(sed "s|<PUT_FILENAME*_HERE>|$*|g" "$srcdir/prompts/travel.md")"
# vs passing file
#tmp="$(mktemp)"
#trap_cmd "rm -f '$tmp'"
#sed "s|<PUT_FILENAME*_HERE>|$*|g" "$srcdir/prompts/travel.md" > "$tmp"
#prompt="$tmp"

"$srcdir/aider.sh" "$prompt"
