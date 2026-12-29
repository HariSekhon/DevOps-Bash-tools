#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: /Users/hari/Dock_Apps/"Web Browsers" "/Applications/Brave Browser.app"
#
#  Author: Hari Sekhon
#  Date: 2026-12-29 03:10:04 +0800 (Tue, 29 Dec 2026)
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
Sets the folder icon to be the icon of the given app, using Swift

Useful to easily customize the icon of a Dock folder described in HariSekhon/Knowledge-Base's Mac page:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/mac.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="</path/to/folder> </Applications/NAME.app>"

help_usage "$@"

num_args 2 "$@"

mac_only

export folder_path="$1"
export app_path="$2"

folder_path="${folder_path%%/}"
app_path="${app_path%%/}"

if ! [ -d "$folder_path" ]; then
    die "Folder not found; $folder_path"
fi

if ! [[ "$app_path" =~ \.app$ ]]; then
    die "App path does not end in .app: $app_path"
fi

if ! [ -d "$app_path" ]; then
    die "App not found: $app_path"
fi

timestamp "Setting folder icon for: $folder_path"
timestamp "Using app icon from: $app_path"
swift -e '
    import AppKit
    import Foundation

    let env = ProcessInfo.processInfo.environment
    let folder = env["folder_path"]!
    let app = env["app_path"]!

    let icon = NSWorkspace.shared.icon(forFile: app)
    guard NSWorkspace.shared.setIcon(icon, forFile: folder, options: []) else {
        fputs("Could not set folder icon\n", stderr)
        exit(1)
    }
'
timestamp "Folder Icon Set"
