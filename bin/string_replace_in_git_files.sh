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
. "$srcdir/lib/git.sh"

# shellcheck disable=SC2034,SC2154
usage_description="
Replaces a string in all Git files which have it

Must be run inside a Git repo and only edits unmodified Git tracked files for safety

Useful to fix something in many files at once such as a header, URL or function call

Excludes binaries to avoid corrupting them
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<old_string> <new_string>"

help_usage "$@"

num_args 2 "$@"

old_string="$1"
new_string="$2"

if ! is_in_git_repo; then
    die "ERROR: must be run inside a Git repo for safety"
fi

# -I to avoid touching binary files as we would otherwise corrupt them
{ git grep -l -I -z -F -e "$old_string" -- || : ; } |
# use perl to efficiently exclude any modified files for safety
perl -0e '
    local $/ = "\0";

    open my $diff, "-|", "git", "diff", "--name-only", "-z", "HEAD"
        or die "ERROR: git diff failed: $!\n";

    my %modified;

    while (defined(my $file = <$diff>)) {
        chomp $file;
        $modified{$file} = 1;
    }

    close $diff or die "ERROR: git diff failed\n";

    while (defined(my $file = <STDIN>)) {
        chomp $file;
        if(exists $modified{$file}){
            print STDERR "Skipping Git modified file: $file\n";
        } else {
            print "$file\0";
        }
    }
' |
while IFS= read -r -d '' filename; do
    timestamp "Editing: $filename"
    # use perl rather than sed for literal string replacement - sed would
    # interpret metacharacters in the strings (e.g. "." in URLs and "&" in
    # the replacement), making both the match and the output incorrect
    OLD_STRING="$old_string" NEW_STRING="$new_string" \
        perl -0777 -pi -e 's/\Q$ENV{OLD_STRING}\E/$ENV{NEW_STRING}/g' "$filename"
done
