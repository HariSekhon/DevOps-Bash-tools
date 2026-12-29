#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-01-08 08:32:28 -0500 (Thu, 08 Jan 2026)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn
#  and optionally send me feedback to help steer this or other code I publish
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
Deletes local macOS snapshots to free up disk space

When there is a substantial discrepancy between what the 'df -h' command and the Finder UI shows,
this is often the cause

Path defaults to the current directory

Requires being run as root or having sudo privileges

You may also want to first run this as your regular user for max space clearing:

    emptytrash.sh

Safety latch checks for Time Machine backup-in-progress and waits until it finishes before removing local snapshots
to avoid causing backup failure in case it's relying on the most recent snapshot for backup consistency
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<path>]"

help_usage "$@"

max_args 1 "$@"

mac_only

export path="${1:-.}"

if ! [ -d "$path" ]; then
    die "ERROR: invalid directory given: $path"
fi

show_disk_space(){
    #timestamp "Disk Space Finder Sees:
    #"
    #
    #diskutil info "$path" | grep 'Free Space'
    #echo

    timestamp "Disk Space:"
    echo
    df -h "$path"
    echo
}

show_disk_space

snapshots="$(
    tmutil listlocalsnapshots "$path" |
    tail -n +2 |
    #awk -F. '{print $4}' |
    #sed '/^[[:space:]]*$/d'
    #
    # format is like:
    #
    #   com.apple.TimeMachine.2026-02-14-041148.local
    #   com.apple.TimeMachine.2026-02-14-051247.local
    #   com.apple.TimeMachine.2026-02-14-174320.local
    #   com.apple.TimeMachine.2026-02-14-225329.local
    #   com.apple.TimeMachine.2026-02-15-013603.local
    #   com.apple.TimeMachine.2026-02-15-023623.local
    #   com.apple.TimeMachine.2026-02-15-033634.local
    #   com.apple.os.update-7850C02764D0DA2E70DAEF3595E6971F5B559DB93E53CCD252FAEA3C1110DBCBF1D66824F751C3AFAA37D9761B620610
    #   com.apple.os.update-F6A31E7EE1E0D94A5A3E654C49952C5BC7E881804C69887CAD1C476EC161E83A
    #   com.apple.os.update-MSUPrepareUpdate
    #
    # update snapshots can't be deleted so just take the date timestamped ones:
    #
    #                  2026-02-14-041148
    command ggrep -oP '\d{4}-\d\d-\d\d-\d+'
)"

# because wc -l returns 1 on an empty line due to a \n newline
num_snapshots="$(grep -c . <<< "$snapshots" || :)"

timestamp "Snapshots to Delete: $num_snapshots"
echo

if [ "$num_snapshots" -lt 1 ]; then
    timestamp "No snapshots to delete, exiting."
    exit 0
fi

while tmutil status | grep -q 'Running = 1'; do
    timestamp "Time Machine backup is running... waiting for it to finish first to not cause backup failure"
    sleep 30
done

timestamp "Deleting Time Machine Snapshots"
echo

while read -r snapshot_timestamp; do
    timestamp "Deleting local snapshot: $snapshot_timestamp"
    sudo tmutil deletelocalsnapshots "$snapshot_timestamp"
    echo
done <<< "$snapshots"

show_disk_space
