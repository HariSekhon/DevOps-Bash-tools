#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2019-08-05 15:49:27 +0100
#  (migrated out of .bash.d/git.sh for use in IntelliJ)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn and optionally send me feedback to help steer this or other code I publish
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
Quickly commits added or updated files to Git, showing a diff and easy enter prompt for each file

Commits with a generic \"added \$filename\" or \"updated \$filename\" commit message

Lazy but awesome for lots of daily quick intermediate commit saves

Especially useful if you're a heavy Git committer like me with several thousand commits per year

Git resets a file to not be staged if you cancel by Control-C or closing your IDE execution window
to make it easier to git diff it on the CLI and not have 2 levels of changes to check
(one staged and one unstaged)

If you're using squash merges that throw away all the intermediate commits then this can be especially useful because
you're only going to write the merge message anyway (although if you do few commits and want them to become auto
bullet points of your merge commit then you may not want to use this heavily in those cases)

Originally used in .bash.d/git.sh as a function git() and vimrc hotkey

Ported to external script be callable from IntelliJ as an External Tool because it's less keystrokes
and no mouse movement compared to IntelliJ's own hot key git commit tooling

If no args are given, then git diffs and commits against the current working directory
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<files_or_directories>]"

help_usage "$@"

#min_args 1 "$@"

resolve_symlinks(){
    local readlink=readlink
    if is_mac; then
        readlink=greadlink
        if ! type -P greadlink >&/dev/null; then
            "$srcdir/../packages/brew_install_packages.sh" coreutils  # for greadlink
        fi
    fi
    for x in "$@"; do
        "$readlink" -m "$x"
    done
}

# Using this trick to be able to call this script from an IntelliJ hotkey which doesn't allocate /dev/tty
# which prevents using my simpler trick of reading from /dev/tty to avoid the while loops from eating /dev/stdin
#
# duplicate original /dev/stdin file description 0 into file descriptor 3
# before using while read line loops (for safe filename processing)
# because those looks consume the /dev/stdin
exec 3<&0

no_changes="true"

git_diff_commit(){
    local basedir
    for filename in "${@:-.}"; do
        if [ "$filename" != . ]; then
            # TODO: detect link changes and commit them too
            filename="$(resolve_symlinks "$filename")"
        fi
        basedir="$(dirname "$filename")"
        pushd "$basedir" > /dev/null
        git_status_porcelain="$(git status --porcelain -s "${filename##*/}")"
        added_files="$(
            grep -e '^?' -e '^A' <<< "$git_status_porcelain" |
            sed 's/^...//; s/^"//; s/"$//' || :
            # stripping leading and trailing quotes because git adds them when the filename contains spaces,
            # but we do line handling on the filename so don't need this and it breaks later processing
            # as the quotes become taken literally
        )"
        while read -r added_filename; do
            is_blank "$added_filename" && continue
            no_changes="false"
            basename="${added_filename##*/}"
            trap_cmd "git reset \"$added_filename\" "
            git add "$filename"
            diff="$(git diff --cached --color=always -- "$added_filename")"
            echo "$diff" | less -FR
            echo
            # read doesn't print when using a redirect so have to print ourself
            printf "Hit enter to commit added file '%s' or Control-C to cancel: " "$added_filename"
            #read -r -p "Hit enter to commit added file '$added_filename' or Control-C to cancel" _ <&3  # read from dup’d stdin, not eaten by the loop
            # discard the save variable, call it _ to signify this
            read -r _ <&3  # read from dup’d stdin, not eaten by the loop
            echo
            echo "committing added file $added_filename"
            git commit -m "added $basename" -- "$added_filename"
            untrap
        done <<< "$added_files"
        changed_files="$(
            grep -e '^M' -e '^.M' <<< "$git_status_porcelain" |
            sed 's/^...//; s/^"//; s/"$//' || :
            # stripping leading and trailing quotes because git adds them when the filename contains spaces,
            # but we do line handling on the filename so don't need this and it breaks later processing
            # as the quotes become taken literally
        )"
        while read -r changed_filename; do
            is_blank "$changed_filename" && continue
            no_changes="false"
            basename="${changed_filename##*/}"
            # prevents missing some changes which are already staged,
            # gives us a single complete changeset that will be committed
            trap_cmd "git reset \"$changed_filename\" "
            git add -- "$changed_filename"
            diff="$(git diff --cached --color=always -- "$changed_filename")"
            if [ -z "$diff" ]; then
                continue
            fi
            echo "$diff" | less -FR
            echo
            # read doesn't print when using a redirect so have to print ourself
            printf "Hit enter to commit updated file '%s' or Control-C to cancel: " "$changed_filename"
            # read doesn't print when using a redirect
            #read -r -p "Hit enter to commit updated file '$changed_filename' or Control-C to cancel" _ <&3  # read from dup’d stdin, not eaten by the loop
            # discard the save variable, call it _ to signify this
            read -r _ <&3  # read from dup’d stdin, not eaten by the loop
            echo
            echo "committing updated file $changed_filename"
            git commit -m "updated $basename" -- "$changed_filename"
            untrap
        done <<< "$changed_files"
        popd >&/dev/null || :
    done
}

for target in "${@:-.}"; do
    git_diff_commit "$target"
done

if [ "$no_changes" = "true" ]; then
    timestamp "No Changes"
fi
timestamp "Git Diff Commit completed"
