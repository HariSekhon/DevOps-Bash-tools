#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 15:51:26 +0700 (Thu, 24 Dec 2026)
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
Replaces a string in all files which have it

Must be run inside a Git repo and only edits Git tracked unchanged files for safety

Useful to fix something in many files at once such a header, URL or function call
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<old_string> <new_string>"

help_usage "$@"

num_args 2 "$@"

old_string="$1"
new_string="$2"

git ls-files -z |
while IFS= read -r -d '' file; do
    git diff --quiet -- "$file" &&
    git diff --cached --quiet -- "$file" &&
    printf '%s\n' "$file" || :
done |
while read -r filename; do
    git grep -l --fixed-strings "$old_string" -- "$filename" || :
done |
while read -r filename; do
    timestamp "Editing: $filename"
    # fails with:
    #
    #   gsed: -e expression #1, char 21: unterminated 's' command
    #
    # with old string "https///" and new string "https://"
    #
    #sed -i "s{$old_string}{$new_string}" -- "$filename"
    sed -i "s|${old_string//|/\\|}|${new_string//|/\\|}|g" "$filename"
done
