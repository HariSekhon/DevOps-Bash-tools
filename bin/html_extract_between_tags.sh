#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: ../../knowledge/ollama.md MODELS_START MODELS_END
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 06:30:20 +0700 (Wed, 09 Dec 2026)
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
Extracts a text block from an HTML or Markdown file based on comment tags found in the file or stdin

Tags must be inside HTML online comments written in the file for this purpose and are themselves omitted


<!-- START -->
Content to be extracted
<!-- END -->


Used by adjacent script:

    ../ai/ollama_download_models.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<file>] <START_TAG> <END_TAG>"

help_usage "$@"

min_args 2 "$@"
max_args 3 "$@"

if [ $# -eq 3 ]; then
    file="$1"
    start_tag="$2"
    end_tag="$3"
    if ! [ -f "$file" ]; then
        die "File not found: $file"
    fi
elif [ $# -eq 2 ]; then
    start_tag="$1"
    end_tag="$2"
    tmp="$(mktemp)"
    trap_cmd "rm -f '$tmp'"
    cat > "$tmp"
    file="$tmp"
else
    usage "Wrong number of args given"
fi

if ! [[ "$start_tag" =~ ^[[:alnum:]_-]+$ ]]; then
    die "Invalid start tag specified, must be alphanumeric with dashes and underscores only"
fi

if ! [[ "$end_tag" =~ ^[[:alnum:]_-]+$ ]]; then
    die "Invalid end tag specified, must be alphanumeric with dashes and underscores only"
fi

# check the tags existing in the HTML or markdown file before we start to ensure it's valid
for tag in "$start_tag" "$end_tag"; do
    if ! grep -q "<!--.*$tag.*-->" "$file"; then
        die "Missing the index boundary comment <!--.*$tag.*-->"
    fi
done

# delete lines 1 to $start_tag
# delete lines $end_tag to end
# print the remaining block in the middle, excluding the tags themselves
sed -n "
    1,/<!--.*$start_tag.*-->/d;
    /<!--.*$end_tag.*-->/,$ d;
    p
" "$file"
