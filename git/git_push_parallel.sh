#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-23 00:46:21 +0700 (Wed, 23 Dec 2026)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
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
Pushes to multiple Git remotes in parallel faster than the multi-origin remote trick I've used for years

Called automatically by adjacent script if the environment variable GIT_PUSH_ALL_PARALLEL=true:

    git_review_push.sh

See my original multi-origin trick in HariSekhon/Knowledge-Base's Git page:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/git.md#multi-origin-remotes
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<remotes> -- <git_args>]"

help_usage "$@"

#min_args 1 "$@"

remotes_all="$(git remote)"
remotes="$remotes_all"
if [ $# -gt 0 ]; then
    remotes=""
    for arg; do
        if [ "$arg" == "--" ]; then
            shift || :
            break
        fi
        if ! grep -Fxq "$arg" <<< "$remotes_all"; then
            die "Invalid remote given, not found in list of local repo's remotes: $arg"
        fi
        remotes+=" $arg"
        shift || :
    done
fi

if [ -z "$remotes" ]; then
    remotes="$remotes_all"
fi

# deduplicate remotes in case CLI given args contain dups
remotes="$(tr '[:space:]' '\n' <<< "$remotes" | sort -u | tr '\n' ' ')"

# quote git args safely for inclusion in the parallel command string below
git_args_str=""
if [ $# -gt 0 ]; then
    printf -v git_args_str '%q ' "$@"
fi

timestamp "Parallel Git Push to Remotes: $remotes"
echo
# want word splitting as git remotes do not contain spaces
# don't want expansion, want the timestamp generated at completion so I can see if one remote was slower
# shellcheck disable=SC2086,SC2016
parallel \
    --tagstring '[{1}]' \
    --halt never \
    "
        git push {} $git_args_str
        #printf '%s  Push Completed: %s\n' \"$(date "+%F %T")\" '{}'
    " \
    ::: $remotes ||
{
    echo
    timestamp "Git Pushes FAILED"
    exit 1
}
echo
timestamp "Git Pushes Completed"
