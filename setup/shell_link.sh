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
#  If you're using my code you're welcome to connect with me on LinkedIn
#  and optionally send me feedback to help steer this or other code I publish
#
#  https://www.linkedin.com/in/HariSekhon

# ============================================================================ #
#                              S h e l l   L i n k
# ============================================================================ #

# Links the config files in setup/files.txt to $HOME, and injects sourcing of
# the shell startup files (.bashrc, .zshrc etc) into the $HOME equivalents

set -euo pipefail
[ -n "${DEBUG:-}" ] && set -x
srcdir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

conf_files=()
while IFS= read -r line; do
    conf_files+=("$line")
done < <(
    "$srcdir/../bin/decomment.sh" "$srcdir/files.txt"
)

# unreliable that HOME is set, ensure shell evaluates to the right thing before we use it
#[ -n "${HOME:-}" ] || HOME=~
HOME="${HOME:-$(cd && pwd)}"

if grep -q Darwin <(uname -s); then
    readlink(){
        command greadlink "$@"
    }
    export -f readlink
fi

bash_tools="$(readlink -f "$srcdir/..")"

setup_file(){
    local filename="$1"
    local filepath
    filepath="$(readlink -f "$bash_tools/$filename")"
    if grep -Eq "^[[:space:]]*(source|\\.)[[:space:]]+$filepath" "$HOME/$filename" 2>/dev/null; then
        echo "$filename already sourced in $HOME/$filename"
    else
        echo "injecting into ~/$filename: source $filepath"
        echo "source $filepath" >> "$HOME/$filename"
    fi
}

setup_file .bashrc
setup_file .bash_profile
setup_file .bash_logout

setup_file .zshrc
setup_file .zprofile
setup_file .zshenv
setup_file .zlogin
setup_file .zlogout

echo
echo "Symlinking dot files to \$HOME directory: $HOME"
echo

opts=""
if [ -n "${FORCE:-}" ]; then
    opts="-f"
fi

fix_link(){
    local path="$1"
    local target="$2"
    local current
    local canonical_current

    if [ -L "$path" ]; then
        current="$(readlink "$path")"
        canonical_current="$(readlink -f "$path" 2>/dev/null || :)"
        if [ "$canonical_current" = "$target" ]; then
            return 0
        fi
        echo "WARNING: Replacing symlink with noncanonical target: $path -> $current"
        rm -f -- "$path"
    fi
    return 1
}

link_config(){
    local dest_rel="$1"
    local source_rel="${2:-$1}"
    local sourcepath="$bash_tools/$source_rel"
    local destpath="$HOME/$dest_rel"
    local destdir

    if [ ! -e "$sourcepath" ]; then
        echo "WARNING: Config source does not exist, skipping: $sourcepath" >&2
        return 0
    fi

    destdir="$(dirname "$destpath")"
    mkdir -p "$destdir"
    sourcepath="$(readlink -f "$sourcepath")"
    if fix_link "$destpath" "$sourcepath"; then
        echo "Symlink already correct: $destpath -> $sourcepath"
        return 0
    fi
    # want opt expansion
    # shellcheck disable=SC2086
    ln -sv $opts -- "$sourcepath" "$destpath" || :

    # if we link .vimrc then run the vundle install and get plugins to prevent vim errors every startup
    if [ "$dest_rel" = .vimrc ]; then
        install_vundle="$bash_tools/install/install_vundle.sh"
        if [ -x "$install_vundle" ]; then
            "$install_vundle" || :
        fi
    fi
}

for filename in "${conf_files[@]}"; do
    if [[ "$filename" =~ \* ]]; then
        for expanded_filename in "$bash_tools"/$filename; do
            if [[ "$expanded_filename" =~ \* ]]; then
                echo "ERROR: failed to expand glob: $bash_tools/$filename" >&2
                exit 1
            fi
            # shellcheck disable=SC2295
            expanded_filename="${expanded_filename#$bash_tools/}"
            link_config "$expanded_filename"
        done
    else
        # the leading directory component is an organizational subdirectory of
        # this repo (e.g. aws/, gcp/) rather than a $HOME subdirectory - strip
        # it so the file links into $HOME under its own name
        link_config "${filename#*/}" "$filename"
    fi
done

link_config .gitignore_global .gitignore

# drop my personal Git username and email local file in this repo into home dir
if [[ "${USER:-}" =~ ^(hari|harisekhon|hsekhon)$ ]]; then
    link_config .gitconfig.local
fi
