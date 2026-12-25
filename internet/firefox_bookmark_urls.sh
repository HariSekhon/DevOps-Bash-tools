#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-05-10 01:32:39 +0200 (Sun, 10 May 2026)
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
Parses Firefox bookmark URLs and prints them one per line

Supports different Firefox profiles and querying specific bookmark folders

Useful to combine with another tool like firefox.sh to open all those tabs
in a staggered throttled way in order to avoid overloading a website,
which often results in HTTP 429 Too Many Requests errors and time banning

Firefox stores bookmarks in a SQLite database called places.sqlite

You can specify a Firefox profile directory name or glob (eg. 'abcd1234.default-release'
or '*.default-release') or a profile Name from profiles.ini (eg. 'Work').
By default it uses the Default=1 profile in profiles.ini, falling back to the first
matching profile directory that contains a places.sqlite database.

On Linux profiles are typically under:

    \$HOME/.mozilla/firefox/

On Mac:

    \$HOME/Library/Application Support/Firefox/Profiles/

You can also specify a bookmark folder hierarchy using dot notation.

For example if you have a bookmarks structure like this:

    Cities -> Czechia -> Prague

You can call this script like this:

    ${0##*/} 'Bookmarks Toolbar.DevOps'
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<folder.subfolder2.subfolder3>] [<profile_dir_glob_or_name>]"

help_usage "$@"

max_args 2 "$@"

profile_query=""
folder_path="."

if [ $# -eq 2 ]; then
    folder_path="$1"
    profile_query="$2"
elif [ $# -eq 1 ]; then
    folder_path="$1"
fi

profiles_dir_base="$HOME/.mozilla/firefox"
firefox_profiles_ini="$HOME/.mozilla/firefox/profiles.ini"

if is_mac; then
    profiles_dir_base="$HOME/Library/Application Support/Firefox/Profiles"
    firefox_profiles_ini="$HOME/Library/Application Support/Firefox/profiles.ini"
fi

# first matching profile directory (for a glob) that actually has a places.sqlite database
first_db_dir_for_glob(){
    local glob="$1" dir
    while IFS= read -r dir; do
        if [ -n "$dir" ] && [ -f "$dir/places.sqlite" ]; then
            printf '%s\n' "$dir"
            return 0
        fi
    done < <(find "$profiles_dir_base" -maxdepth 1 -type d -name "$glob" 2>/dev/null | sort)
    return 0
}

resolve_profile_from_ini(){
    local target_name="$1" default_only="$2"
    [ -f "$firefox_profiles_ini" ] || return 0
    local ini_dir
    ini_dir="$(cd "$(dirname "$firefox_profiles_ini")" && pwd)"
    awk -F= \
        -v target_name="$target_name" \
        -v default_only="$default_only" \
        -v ini_dir="$ini_dir" '
        function resolve() {
            if (!found && section ~ /^Profile[0-9]+$/ && path != "") {
                if ((default_only == "1" && is_default == "1") ||
                    (default_only == "0" && name == target_name)) {
                    if (is_relative == "1") {
                        print ini_dir "/" path
                    } else {
                        print path
                    }
                    found = 1
                }
            }
        }
        /^\[/ {
            resolve()
            section = $0
            gsub(/[\[\]]/, "", section)
            path = ""
            name = ""
            is_relative = "1"
            is_default = "0"
            next
        }
        section ~ /^Profile[0-9]+$/ {
            value = substr($0, index($0, "=") + 1)
            if ($1 == "Path") path = value
            else if ($1 == "Name") name = value
            else if ($1 == "IsRelative") is_relative = value
            else if ($1 == "Default") is_default = value
        }
        END { resolve() }
    ' "$firefox_profiles_ini"
}

profile_dir=""

if [ -n "$profile_query" ]; then
    # first try matching the profile directory name / glob (skipping dirs without places.sqlite)
    profile_dir="$(first_db_dir_for_glob "$profile_query")"

    # otherwise look up the profile's display Name in profiles.ini
    if [ -z "$profile_dir" ]; then
        profile_dir="$(resolve_profile_from_ini "$profile_query" 0)"
        if [ -n "$profile_dir" ] && ! [ -f "$profile_dir/places.sqlite" ]; then
            die "Firefox places.sqlite database not found for profile '$profile_query' at: $profile_dir"
        fi
    fi

    if [ -z "$profile_dir" ]; then
        die "Firefox profile with places.sqlite not found matching directory glob '$profile_query' under $profiles_dir_base or Name '$profile_query' in $firefox_profiles_ini"
    fi
else
    # default to the profiles.ini Default=1 profile if it has a database
    profile_dir="$(resolve_profile_from_ini "" 1)"
    if [ -n "$profile_dir" ] && ! [ -f "$profile_dir/places.sqlite" ]; then
        profile_dir=""
    fi

    # otherwise fall back to default profile directory patterns, requiring places.sqlite
    if [ -z "$profile_dir" ]; then
        for default_glob in '*.default-release' '*.default' '*.default*'; do
            profile_dir="$(first_db_dir_for_glob "$default_glob")"
            if [ -n "$profile_dir" ]; then
                break
            fi
        done
    fi

    if [ -z "$profile_dir" ]; then
        die "Firefox default profile with places.sqlite not found under: $profiles_dir_base"
    fi
fi

bookmarks_db="$profile_dir/places.sqlite"

[ -f "$bookmarks_db" ] ||
    die "Firefox bookmarks database not found: $bookmarks_db"

# Firefox locks the DB while running, so copy it first, along with any WAL / SHM
# files so recent bookmarks still in the write-ahead log are included
tmpdb="$(mktemp)"

cleanup(){
    rm -f "$tmpdb" "$tmpdb-wal" "$tmpdb-shm"
}
trap cleanup EXIT

cp "$bookmarks_db" "$tmpdb"
if [ -f "$bookmarks_db-wal" ]; then
    cp "$bookmarks_db-wal" "$tmpdb-wal"
fi
if [ -f "$bookmarks_db-shm" ]; then
    cp "$bookmarks_db-shm" "$tmpdb-shm"
fi

if [ "$folder_path" = "." ] || [ -z "$folder_path" ]; then

    sqlite3 -noheader -list "$tmpdb" '
        SELECT moz_places.url
        FROM moz_bookmarks
        JOIN moz_places
            ON moz_bookmarks.fk = moz_places.id
        WHERE
            moz_places.url IS NOT NULL
        ORDER BY moz_places.url
    '

else

    IFS='.' read -r -a folders <<< "$folder_path"

    parent_id=1
    target_id=""
    for folder in "${folders[@]}"; do
        # escape single quotes for SQL string literal (SQLite doubles single quotes)
        folder_sql="$(printf '%s' "$folder" | sed "s/'/''/g")"
        target_id="$(
            sqlite3 -noheader -list "$tmpdb" "
                SELECT id
                FROM moz_bookmarks
                WHERE
                    parent = $parent_id
                        AND
                    type = 2
                        AND
                    lower(title) = lower('$folder_sql')
                LIMIT 1
            "
        )"
        if [ -z "$target_id" ]; then
            die "ERROR: bookmark folder not found: '$folder' under parent id $parent_id (folder path: $folder_path)"
        fi
        parent_id="$target_id"
    done

    sqlite3 -noheader -list "$tmpdb" "
        WITH RECURSIVE subtree(id) AS (
            SELECT id
            FROM moz_bookmarks
            WHERE
                id = $target_id

            UNION ALL

            SELECT b.id
            FROM moz_bookmarks b
            JOIN subtree s
                ON b.parent = s.id
            WHERE
                b.type = 2
        )
        SELECT p.url
        FROM moz_bookmarks b
        JOIN moz_places p
            ON b.fk = p.id
        WHERE
            b.parent IN (
                SELECT id
                FROM subtree
            )
                AND
            p.url IS NOT NULL
        ORDER BY p.url
    "

fi
