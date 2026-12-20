#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 02:04:31 +0700 (Wed, 09 Dec 2026)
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
Runs both of my Anonymizers from DevOps-Python-tools and DevOps-Perl-tools in serial against the text input stream
from stdin or given file(s) in separate subprocesses (so it can use a separate CPU core for each one)


Used by adjacent scripts:

    screen_buffer_to_clipboard.sh
    screen_terminal_to_clipboard.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<files>]"

help_usage "$@"

#num_args 0 "$@"

anonymize_perl_found=0
anonymize_perl_found=0

if type -P anonymize.pl &>/dev/null; then
    anonymize_perl_found=1
fi
if type -P anonymize.py &>/dev/null; then
    anonymize_python_found=1
fi


if [ "$anonymize_perl_found" != 1 ] &&
   [ "$anonymize_perl_found" != 1 ]; then
    timestmap "WARNING: no anonymizers found in PATH, insecure, environment tokens may leak into the outputs"
fi

cat "$@" |
if [ "$anonymize_perl_found" = 1 ]; then
    anonymize.pl --all
else
    cat
fi |
if [ "$anonymize_python_found" = 1 ]; then
    # required pip modules are usually available in the local repo's virtualenv so source it first for dependencies
    sh -c '
        cd "$(dirname "$(which anonymize.py)")" &&
        . ./.envrc-python >/dev/null
        ./anonymize.py --all
    '
else
    cat
fi
