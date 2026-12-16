#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2020-07-02 19:11:12 +0100 (Thu, 02 Jul 2020)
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
. "$srcdir/lib/spotify.sh"

# shellcheck disable=SC2034,SC2154
usage_description="
Downloads the list of Spotify playlists

$usage_playlist_help

$usage_auth_help
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

if is_blank "${SPOTIFY_BACKUP_DIR:-}"; then
    if [[ "$PWD" =~ playlists ]]; then
        export SPOTIFY_BACKUP_DIR="$PWD"
    else
        export SPOTIFY_BACKUP_DIR="$PWD/playlists"
    fi
fi

spotify_token

SECONDS=0

mkdir -pv "$SPOTIFY_BACKUP_DIR/spotify"

playlists_txt="$SPOTIFY_BACKUP_DIR/playlists.txt"
playlists_txt_spotify="$SPOTIFY_BACKUP_DIR/spotify/playlists.txt"
playlists_txt_spotify_metadata="$SPOTIFY_BACKUP_DIR/.spotify_metadata/playlists.txt"

if file_newer_than_mins 5 "$playlists_txt"; then
    timestamp "Playlists backed up within last 5 mins, skipping re-download"
    exit 0
fi

timestamp "Dumping list of Spotify playlists to $SPOTIFY_BACKUP_DIR/.spotify_metadata/playlists.txt"
tmp="$(mktemp)"
SPOTIFY_PLAYLIST_SNAPSHOT_ID=1 "$srcdir/spotify_playlists.sh" > "$tmp"
mv -f "$tmp" "$playlists_txt_spotify_metadata"

timestamp "Stripping spotify playlist Snapshot IDs from $SPOTIFY_BACKUP_DIR/.spotify_metadata/playlists.txt => $SPOTIFY_BACKUP_DIR/spotify/playlists.txt"
awk '{$2=""; print}' "$SPOTIFY_BACKUP_DIR/.spotify_metadata/playlists.txt" |
sed 's/  / /' > "$playlists_txt_spotify"

timestamp "Stripping spotify playlist IDs from $SPOTIFY_BACKUP_DIR/spotify/playlists.txt => $SPOTIFY_BACKUP_DIR/playlists.txt"
tmp="$(mktemp)"
sed 's/^[^[:space:]]*[[:space:]]*//' "$SPOTIFY_BACKUP_DIR/spotify/playlists.txt" > "$tmp"
mv -f "$tmp" "$playlists_txt"

timestamp "Spotify playlists list downloaded"
