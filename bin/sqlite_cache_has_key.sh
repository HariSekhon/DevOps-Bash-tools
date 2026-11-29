#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-11-30 00:25:33 +0800 (Mon, 30 Nov 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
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
Searches a sqlite3 db key cache table for a given key and returns 'true' if it exists or 'false' otherwise

Assumes a single table called 'key_cache',
created by the adjacent script sqlite_cache_initialize.sh
and populated from the related script sqlite_cache_set.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<db_filename.sqlite3> <key>"

help_usage "$@"

num_args 2 "$@"

check_bin sqlite3

export SQLITE_HISTORY=/dev/null

db="$1"
key="$2"

if ! [[ "$db" =~ \.sqlite3 ]]; then
    usage "DB name given does not match the expected format: NAME.sqlite3"
fi

if ! [ -f "$db" ]; then
    die "DB file not found: $db"
fi

key_hex="$(printf "%s" "$key" | LC_ALL=C od -An -v -tx1 | tr -d '[:space:]')"

sqlite3 -init /dev/null \
        -batch \
        -noheader \
        "$db" \
    "
        SELECT CASE
            WHEN EXISTS (
                SELECT 1
                FROM key_cache
                WHERE key = CAST(X'$key_hex' AS TEXT)
            )
            THEN 'true'
            ELSE 'false'
        END;
    "
