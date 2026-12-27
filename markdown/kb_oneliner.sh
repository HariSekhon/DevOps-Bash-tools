#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: kb_oneliner.sh
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 20:33:02 +0700 (Tue, 08 Dec 2026)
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
Runs a given executable program or script with --help, captures the help output up to the first double blank lines
and then compacts it into a markdown one liner item which can be added to a list, and both prints and copies that
straight into the system clipboard for fast pasting for convenience


Output format:

    \`<program_basename>\` - <oneline description without a leading capitalization or trailing period since that's the style of my repos>


Written for the index of this repo since I do this so often
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="arg [<options>]"

help_usage "$@"

num_args 1 "$@"

program="$1"

if ! [ -x "$program" ] && ! type -P "$program"; then
    die "Not executable: $program"
fi

# capture the program name in a code block with a dash separator
# stream this whole block's output into clipboard at the end
{
    # `program_basename` - prefix of the line before the usage description
    echo -n "\`${program##*/}\` - "

    # description extracted from --help and exit code ignored because --help usually returns non-zero exit codes and we don't want this pipe to not each the final echo
    { "$program" --help 2>&1 || : ; } |
    # Perl -0777 is a common idiom trick to slurp the entire stdin as one string, so I can discard all lines after 2 blank lines
    # It works by setting the byte input separator to a unicode codepoint above the ASCII byte range while unix stdin is a byte stream
    # so it'll never match this unicode char
    perl -0777 -pe 's/\n\n\n.*//s' |
    "$srcdir/../bin/oneline.sh" |
    sed '
        s/^[[:upper:]]/\L&/;
        s/\.[[:space:]]*$//;
    '
} |
tee >("$srcdir/../bin/copy_to_clipboard.sh")
echo
