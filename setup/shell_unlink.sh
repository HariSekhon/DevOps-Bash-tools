#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2019-09-18 23:21:50 +0100 (Wed, 18 Sep 2019)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn and optionally send me feedback to help steer this or other code I publish
#
#  https://www.linkedin.com/in/HariSekhon

# ============================================================================ #
#                            S h e l l   U n l i n k
# ============================================================================ #

# Removes the symlinks and injected sourcing lines added by shell_link.sh -
# the inverse of shell_link.sh

set -euo pipefail
[ -n "${DEBUG:-}" ] && set -x
srcdir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

conf_files=()
while IFS= read -r line; do
    conf_files+=("$line")
done < <(
    "$srcdir/../bin/decomment.sh" "$srcdir/files.txt"
)

if grep -q Darwin <(uname -s); then
    readlink(){
        command greadlink "$@"
    }
fi

HOME="${HOME:-$(cd && pwd)}"
bash_tools="$(readlink -f "$srcdir/..")"

# resolve both live and dangling symlinks. -m canonicalizes missing path
# components too, which lets us safely remove links to deleted repo files.
canonicalize(){
    readlink -m "$1"
}

unlink_config(){
    local dest_rel="$1"
    local source_rel="${2:-$1}"
    local sourcepath="$bash_tools/$source_rel"
    local destpath="$HOME/$dest_rel"
    local linktarget
    local resolvedtarget
    local canonical_source

    [ -L "$destpath" ] || return 0

    linktarget="$(readlink "$destpath")"
    if [[ "$linktarget" = /* ]]; then
        resolvedtarget="$linktarget"
    else
        resolvedtarget="$(dirname "$destpath")/$linktarget"
    fi

    canonical_source="$(canonicalize "$sourcepath")"
    resolvedtarget="$(canonicalize "$resolvedtarget")"
    if [ "$resolvedtarget" = "$canonical_source" ]; then
        rm -fv -- "$destpath"
    else
        echo "Keeping unrelated symlink: $destpath -> $linktarget"
    fi
}

echo "Removing symlinks to dot files in HOME directory: $HOME"
echo

for filename in "${conf_files[@]}"; do
    if [[ "$filename" =~ \* ]]; then
        for expanded_filename in "$bash_tools"/$filename; do
            if [[ "$expanded_filename" =~ \* ]]; then
                echo "WARNING: failed to expand glob: $bash_tools/$filename" >&2
                continue
            fi
            unlink_config "${expanded_filename#"$bash_tools"/}"
        done
    else
        unlink_config "${filename#*/}" "$filename"
    fi
done

unlink_config .gitignore_global .gitignore
# unlink my personal .gitconfig.local which is only dropped in by shell_link.sh under this same condition
if [[ "${USER:-}" =~ ^(hari|harisekhon|hsekhon)$ ]]; then
    unlink_config .gitconfig.local
fi

remove_sourcing(){
    local filename="$1"
    if ! grep -Eq "^[[:space:]]*(source|\\.)[[:space:]]+$bash_tools/$filename" ~/"$filename" 2>/dev/null; then
        echo "$filename not currently sourced in ~/$filename"
    else
        echo "in-place editing ~/$filename to remove sourcing of $bash_tools/$filename"
        local bash_tools_escaped="${bash_tools//\//\\/}"
        local filename_escaped="${filename//\//\\/}"
        perl -ni".bak-$(date '+%F_%H%M')" -e "print unless /(source|\\.)[[:space:]]+$bash_tools_escaped\\/$filename_escaped/" ~/"$filename"
    fi
}

remove_sourcing .bashrc
remove_sourcing .bash_profile
remove_sourcing .bash_logout

remove_sourcing .zshrc
remove_sourcing .zprofile
remove_sourcing .zshenv
remove_sourcing .zlogin
remove_sourcing .zlogout
