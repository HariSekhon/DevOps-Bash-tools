#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-11-29 23:57:19 +0800 (Sun, 29 Nov 2026)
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
Persistent local Key Value store for usage in scripts - local, cheap and fast with no setup required

Creates and reuses a local optimized SQLite DB in \$HOME/data/kv.sqlite3

Uses the adjacent scripts:

    sqlite_cache_initialize.sh
    sqlite_cache_set.sh
    sqlite_cache_get.sh
    sqlite_cache_delete.sh
    sqlite_cache_has_key.sh
    sqlite_cache_list.sh
    sqlite_cache_clear.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<get|set|delete|del|rm|has|key|list|clear> <key> <value>"

help_usage "$@"

min_args 1 "$@"
max_args 3 "$@"

DB=~/data/kv.sqlite3

mkdir -p -v "$(dirname "$DB")"

action="$1"
key="${2:-}"
value="${3:-}"

if ! [ -f "$DB" ]; then
    "$srcdir/sqlite_cache_initialize.sh" "$DB"
fi

case "$action" in
    has|key)
            num_args 2 "$@"
            sqlite_cache_has_key.sh "$DB" "$key"
            ;;
    get)    num_args 2 "$@"
            sqlite_cache_get.sh "$DB" "$key"
            ;;
    set)    num_args 3 "$@"
            if is_blank "$value"; then
                usage "No value provided to set. Use delete action if you intend for there to be no value"
            fi
            sqlite_cache_set.sh "$DB" "$key" "$value"
            ;;
    rm|del|delete)
            num_args 2 "$@"
            sqlite_cache_delete.sh "$DB" "$key"
            ;;
    list)   max_args 1 "$@"
            sqlite_cache_list.sh "$DB"
            ;;
    clear)  max_args 1 "$@"
            sqlite_cache_clear.sh "$DB"
            ;;
    *)      usage "Invalid action: $action"
            ;;
esac
