#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 14:53:47 +0700 (Thu, 24 Dec 2026)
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
Profiles the execution time of each command in a given bash script
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<bash_script> [<script_args>]"

help_usage "$@"

min_args 1 "$@"

script="$1"
shift

script="$(which "$script" || :)"

if [ ! -f "$script" ]; then
    die "ERROR: script not found: $script"
fi

if [ ! -r "$script" ]; then
    die "ERROR: script not readable: $script"
fi

tmpfile="$(mktemp)"

trap_cmd "rm -f '$tmpfile'"

export BASH_XTRACEFD=2
export PS4='+$(date +%s.%N) '

timestamp "Profiling: $script $*"
echo >&2

start_time="$(date +%s)"

bash -x "$script" "$@" 2> >(tee "$tmpfile" >&2)
exit_code=$?

end_time="$(date +%s)"

echo >&2
timestamp "Execution trace:"
echo >&2

awk '
    /^\+/ {
        timestamp = substr($0, 2, index($0, " ") - 2)
        command = substr($0, index($0, " ") + 1)

        if (previous_timestamp != "") {
            elapsed = timestamp - previous_timestamp
            printf "TIMED\t%8.3fs  %s\n", elapsed, previous_command
        }

        previous_timestamp = timestamp
        previous_command = command
    }
' "$tmpfile"

echo >&2
timestamp "Total execution time: $((end_time - start_time))s"
timestamp "Exit code: $exit_code"

exit "$exit_code"
