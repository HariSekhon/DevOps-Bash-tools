#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: ai_prompt_template.sh
#
#  Author: Hari Sekhon
#  Date: 2026-12-27 17:48:36 +0800 (Sun, 27 Dec 2026)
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
. "$srcdir/lib/github.sh"

# one per line for parsing further down
search_bases="
$HOME/github
$HOME/git
"

# shellcheck disable=SC2034,SC2154
usage_description="
Quick prints the GitHub URL to a file in the path by finding its repo under ~/git or ~/github
and then constructing the URL to it from the repo remote GitHub origin, printing and
copying it to clipboard for fast pasting

You can combine this with the adjacent script ../github/github_url_to_raw_url.sh
to then extract the raw code if wanted


Requires GitHub CLI to be in the \$PATH
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<filepath_substring>"

help_usage "$@"

num_args 1 "$@"

filepath_substring="$1"

find_filepath(){
    local search_term="$1"
    shift || :
    # search for exact dir + file name first because it's cheaper and faster
    while read -r dir; do
        [ -z "$dir" ] && continue
        if [ -x "$dir/$search_term" ]; then
            readlink -f "$dir/$search_term"
            return 0
        fi
    done < <(sed '/^[[:space:]]*$/d' <<< "$search_bases")
    # fall back to substring search
    while read -r dir; do
        local result
        result="$(
            # silence some \$PATH we might not have permission to read eg. /usr/sbin
            find "$dir" -maxdepth 4 -type f -path "*${search_term}*" 2>/dev/null |
            sed '
                /\/\.[^\/]*$/d;
                /\.swp$/d;
                /#$/d;
            ' |
            sort |
            head -n 1 || :
            # the sort here both ensures predictability as well as sorts '.bak.*' files lower
            # so we get the main file and not a '.bak' or similar file passed to the AI agent
        )"
        if ! is_blank "$result"; then
            readlink -f "$result"
            return 0
        fi
    done < <(sed '/^[[:space:]]*$/d' <<< "$search_bases")
    die "FAILED to find matching file: $search_term"
}

file_path="$(find_filepath "$filepath_substring")"
file_dir="$(dirname "$file_path")"
file_basename="${file_path##*/}"

cd "$file_dir"

if ! is_in_git_repo; then
    die "ERROR: $file_dir is not in a Git repo"
fi

#github_repo_url="$(gh repo view --json url --jq .url)" ||
# faster local inference function from git remotes
# doesn't make a web call so also works offline
#git_repo="$(git_repo)" ||
github_repo="$(get_github_repo)" ||
    die "ERROR: failed to determine GitHub repo URL, is $PWD in a Git repo?"

default_branch="$(default_branch)"

git_root="$(git_root)"

file_path_from_git_root="${file_path#"$git_root"}"
file_path_from_git_root="${file_path_from_git_root##/}"

if ! is_file_tracked_in_git "${file_basename}"; then
    die "ERROR: file '$file_basename' is not tracked in Git"
fi

echo -n "https://github.com/$github_repo/blob/$default_branch/$file_path_from_git_root" |
tee >("$srcdir/../bin/copy_to_clipboard.sh")
echo
