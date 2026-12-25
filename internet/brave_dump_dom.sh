#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-26 05:15:04 +0700 (Sat, 26 Dec 2026)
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
Uses Brave in headless mode to dump the final HTML DOM from Javascript constructed pages to stdout
for automated shell processing, such as piping to urlextract.sh or html_hrefs.sh to extract all
HTTP(S) or generic links respectively

Brave args can be passed as well as the URL

Uses adjacent script brave.sh to determine the installed location of Brave across Linux / Mac installations
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<brave_options>] <url>"

help_usage "$@"

min_args 1 "$@"

"$srcdir/brave.sh" --headless --dump-dom "$@"
