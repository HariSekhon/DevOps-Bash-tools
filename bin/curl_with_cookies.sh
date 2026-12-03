#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2025-10-30 16:57:18 +0300 (Thu, 30 Oct 2025)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn
#  and optionally send me feedback to help steer this or other code I publish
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
Runs curl using a local cookie extracted from your \$BROWSER (defaults to trying Chrome)

First extracts the cookies for the given URL, then passes this directly to curl along with the rest of the args
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<url> [<curl_options>]"

help_usage "$@"

min_args 1 "$@"

url="$1"

shift || :

check_bin curl

if ! type -P pycookiecheat &>/dev/null; then
    pip install --only-binary :all: pycookiecheat
fi

cookie="$(pycookiecheat ${BROWSER:+-b "$BROWSER"} "$url")"

cookie_header="$(jq -r 'to_entries | map("\(.key)=\(.value)") | join("; ")' <<< "$cookie")"

# user_agent defined in lib/util.shs
# shellcheck disable=SC2154
curl "${user_agent[@]}" -H "Cookie: $cookie_header" -L "$@" "$url"
