#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: ../internet/transmission_torrents.sh
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 14:53:47 +0700 (Thu, 24 Dec 2026)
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
Profiles the execution time of each command in a given bash script

Lists the Top 20 most expensive commands or function calls at the end
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<bash_script> [<script_args>]"

help_usage "$@"

min_args 1 "$@"

script="$1"
shift

# the script may not be set executable, in which case ignore this
# and we test for its existence more explicitly
script="$(which "$script" || echo "$script")"

if [ ! -f "$script" ]; then
    die "ERROR: script not found: $script"
fi

if [ ! -r "$script" ]; then
    die "ERROR: script not readable: $script"
fi

# must catch /bin/bash as well as '/usr/bin/env bash' so do not match /bash
if ! grep -q '^#!.*bash' <(head -n 1 "$script"); then
    die "ERROR: no bash shebang line found, refusing to run for safety"
fi

tmpfile="$(mktemp)"
timings_file="$(mktemp)"

trap_cmd "rm -f '$tmpfile' '$timings_file'"

export BASH_XTRACEFD=2
# GNU date - function in lib/utils.sh
export PS4='+$(date +%s.%N) '

timestamp "Profiling: $script $*"
echo >&2

start_time="$(date +%s)"

# redirect trace directly to file rather than an async process substitution so the
# trace file is guaranteed to be complete before awk reads it
if bash -x "$script" "$@" 2>"$tmpfile"; then
    exit_code=0
else
    exit_code=$?
fi

end_time="$(date +%s)"
end_trace_ts="$(date +%s.%N)"

echo >&2
timestamp "Execution Trace:"
echo >&2

cat "$tmpfile" >&2

awk -v timings_file="$timings_file" -v end_trace_ts="$end_trace_ts" '
    function emit_timing(ts) {
        elapsed = ts - previous_timestamp

        if (elapsed >= 0) {
            printf "TIMED\t%.6f\t%s\t%s\n", elapsed, previous_timestamp, previous_command
            printf "%.6f\t%s\t%s\n", elapsed, previous_timestamp, previous_command >> timings_file
        }
    }
    /^\+[0-9]+\.[0-9]+ / {
        line = substr($0, 2)
        timestamp = line
        sub(/ .*/, "", timestamp)

        command = line
        sub(/^[^ ]+ /, "", command)

        if (previous_timestamp != "") {
            emit_timing(timestamp)
        }

        previous_timestamp = timestamp
        previous_command = command
    }
    END {
        # flush the final command which has no subsequent trace line
        if (previous_timestamp != "") {
            emit_timing(end_trace_ts)
        }
    }
' "$tmpfile"

echo >&2
timestamp "Top 20 most expensive commands:"
echo >&2

sort -nr -k1,1 "$timings_file" |
awk -F '\t' '
    NR <= 20 {
        printf "%2d. %9.3fs  %s  %s\n", NR, $1, $2, $3
    }
'

echo >&2
timestamp "Total Execution Time: $((end_time - start_time))s"
timestamp "Exit Code: $exit_code"

exit "$exit_code"
