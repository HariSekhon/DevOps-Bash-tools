#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: trav korea
#
#  Author: Hari Sekhon
#  Date: 2026-12-10 18:23:01 +0700 (Thu, 10 Dec 2026)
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

# Add prompt template locations here
prompt_template_locations=(
    "$srcdir/prompts"
    "$srcdir/../../ai/prompts"
    "$srcdir/../../ai-configs/prompts"
)

# we also search the \$PATH as this is an easy way to find scripts to QA
filename_locations=(
    "$srcdir/../"
    "$PWD"
    "$srcdir/../../knowledge"
    "$srcdir/../../knowledge/travel"
)

for ((i=0; i < "${#prompt_template_locations[@]}"; i++)); do
    prompt_template_locations["$i"]="$(readlink -f "${prompt_template_locations[$i]}")" || :
done

for ((i=0; i < "${#filename_locations[@]}"; i++)); do
    filename_locations["$i"]="$(readlink -f "${filename_locations[$i]}")" || :
done

# shellcheck disable=SC2034,SC2154
usage_description="
Prints and clipboards an AI prompt from template for pasting straight into an AI Agent

Uses simple substitution of tags like:

- {{FILENAMES}} - all args passed before --
- {{FILE1}}, {{FILE2}} .. {{FILEn}} - first, second or Nth file arg passed before --
  These can be partial file basename substring matches
  Find the code file from \$PATH or markdown template from a list of adjacent directories
- {{ARG1}}, {{ARG2}} .. {{ARGn}} - first, second or Nth explicit arg passed after --
- {{ENV_NAME}} - replaced with the value of the exported environment variable \$NAME
  eg. {{ENV_PWD}} is replaced with the contents of \$PWD

Encountering a token for which no matching file, arg or environment variable is set causes an error


Written primarily for the AI prompts I keep here:

    https://github.com/HariSekhon/AI-Configs/tree/main/prompts


Searches for the fully qualified template and filename paths in \$PWD,
then the following directories,
then the prompt template directories,
then all directories in \$PATH (on the assumption we want QA code scripts in our \$PATH):

$(
    for dir in "${filename_locations[@]}"; do
        echo "    $dir"
    done
)


Prompt template locations:

$(
    for dir in "${prompt_template_locations[@]}"; do
        echo "    $dir"
    done
)


Examples, assuming https://github.com/HariSekhon/AI-Configs is checked out to ~/github/ai
and https://github.com/HariSekhon/Knowledge-Base is checked out to ~/github/knowledge:

    ${0##*/} travel korea

        Resolves to the AI prompt template: ~/github/ai/prompts/travel_review.md
        and the Knowledge-Base local repo checkout file: ~/github/knowledge/travel/south-korea.md
        which both get injected into the template before it's copied into the clipboard for AI pasting

    ${0##*/} push

        Generates an AI prompt for pasting to an agent instructing it to generate the outgoing Git
        push changeset for the current repo and review it according to the instructions at:
        ~/github/ai/prompts/git_push_review.md.
        Fills in the local repo directory into the template from environment variable PWD


See Also - the HariSekhon/Knowledge-Base AI section starting here:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<template_substring> [<filename_substrings> -- <args>]"

help_usage "$@"

min_args 1 "$@"

template_substring="$1"
shift || :

find_filepath(){
    local search_term="$1"
    shift || :
    local search_locations=("$@")
    # search for exact dir + file name first because it's cheaper and faster
    for dir in "${search_locations[@]}"; do
        if [ -f "$dir/$search_term" ]; then
            readlink -f "$dir/$search_term"
            return 0
        fi
    done
    # fall back to more expensive full find search
    for dir in "${search_locations[@]}"; do
        local result
        result="$(
            # silence some \$PATH we might not have permission to read eg. /usr/sbin
            find "$dir" -maxdepth 2 -type f -iname "*${search_term}*" 2>/dev/null |
            sed '
                /\/\.[^\/]*$/d;
                /\.swp$/d;
                /#$/d;
            ' |
            sort |
            head -n 1 || :
            # the sort here both ensures predictability as well as sorts '.bak.*' files lower
            # so we get the main file and not a '.bak' or similar file passed to the AI agent
        )"
        if ! is_blank "$result"; then
            readlink -f "$result"
            return 0
        fi
    done
    die "FAILED to find matching filename: $search_term"
}

timestamp "Looking for template matching search term: *${template_substring}*"
template="$(find_filepath "$template_substring" "${prompt_template_locations[@]}")"
timestamp "Found template path: $template"
echo >&2

paths_string="$(
    tr ':' '\n' <<< "$PATH" |
    # from DevOps-Perl-tools - use it if it's available in the \$PATH
    if type -F uniq_order_preserved.pl &>/dev/null; then
        uniq_order_preserved.pl
    else
        # loses order so not as good as priority ordered more determinate list my above tool gives
        sort -u
    fi |
    while read -r dir; do
        # only collect paths if they are found on disk to save some iterations in each call of find_filepath()
        if [ -d "$dir" ]; then
            echo "$dir"
        fi
    done
)"
paths=()
while read -r path; do
    paths+=("$path")
done <<< "$paths_string"

quoted_filepaths=""
file_basenames=()

if [ $# -gt 0 ]; then
    for arg; do
        if [ "$arg" = "--" ]; then
            shift || :
            break
        fi
        timestamp "Looking for file matching search term: *${arg}*"
        filepath="$(find_filepath "$arg" "${filename_locations[@]}" "${prompt_template_locations[@]}" "${paths[@]}")"
        timestamp "Found file path: $filepath"
        quoted_filepaths+=$'\t'"\"$filepath\""
        file_basenames+=( "$( basename "$filepath" )" )
        shift || :
    done
fi
echo >&2

timestamp "Outputting file and prompt template basenames in first line"
timestamp "because these instruct the session names in AI agents"
echo >&2
timestamp "Replacing environment variables and then filenames in template"

echo >&2
echo >&2

# collect the template in a variable rather than piping it directly so that if there is a failure
# a partial result is not copied to the system clipboard as we now error out
# on {{ENV_VAR}} if $VAR is missing in the environment
# discards trailing blank lines
completed_template="$(

    # Strip template path and file extension to make session name shorter
    # and more readable in AI chats pane
    short_template=${template##*/}
    short_template="${short_template%.*}"

    # Shorten PWD to make session name shorter and more readable in AI chats pane
    case "$PWD" in
        "$HOME")   short_pwd="~" ;;
        "$HOME"/*) short_pwd="~${PWD#"$HOME"}" ;;
        *)         short_pwd="$PWD" ;;
    esac
    # make it even shorter by removing the ~/github or ~/git prefixes which are just wasted chars
    short_pwd="${short_pwd#\~/github/}"
    short_pwd="${short_pwd#\~/git/}"

    cat << EOF
SESSION_NAME="$short_template ${file_basenames[*]:-$short_pwd}"

Set the current conversation's title to the complete quoted value of SESSION_NAME or as close to it as you can.
You can use an increment of ' #<number>' if the session name is already taken.
If the session is already named correctly, do not mention session naming at all.
Only report a limitation if you cannot rename the session AND it is not already named correctly.


Instructions for this chat:


EOF

    # efficient one-shot way to do all {{ENV_VAR}} replacements with contents of $VAR
    # and {{ARGn}} with position args
    perl -pe '
        BEGIN {
            @args = @ARGV[0..$#ARGV - 1];
            $filenames = shift @ARGV;
            @filenames = split(/\t/, $filenames);
            while($#ARGV > 0){
                shift @ARGV;
            }
        }

        if ($ENV{"DEBUG"}){
            print STDERR "ARGV: @ARGV\n";
            print STDERR "args: @args\n";
            print STDERR "filenames: @filenames\n";
            print STDERR $args[1] . "\n";
            print STDERR $args[2] . "\n";
            print STDERR $filenames[1] . "\n";
            print STDERR $filenames[2] . "\n";
        }

        s{\{\{ARG([1-9][0-9]*)\}\}}{
            # @args is being 1 indexed instead of zero indexed
            #my $index = $1 - 1;
            my $index = $1;
            if ($ENV{"DEBUG"}){
                my $value = defined $args[$index] ? $args[$index] : "UNDEF";
                print STDERR "DEBUG: Match $1 detected. Index required: $index. Value found: $value\n";
            }
            exists $args[$index] ? $args[$index] : die "Missing argument number $1 to this script\n"
        }gex;

        s{\{\{ENV_([A-Za-z_][A-Za-z0-9_]*)\}\}}{
            exists $ENV{$1} ? $ENV{$1} : die "Missing environment variable: $1\n"
        }gex;

        s{\{\{FILE([1-9][0-9]*)\}\}}{
            exists $filenames[$1] ? $filenames[$1] : die "Missing filename arg: $1\n"
        }gex;

        $filenames =~ s/^\s+//;
        $filenames =~ s/\s+$//;
        $filenames =~ s/\t+/\n/g;
        s/\{\{FILENAMES\}\}/$filenames/;


    ' -- "${quoted_filepaths:-}" "$@" "$template"
)"

echo "$completed_template"

# <<< adds on trailing newline which is insignificant
"$srcdir/../bin/copy_to_clipboard.sh" <<< "$completed_template"

echo >&2
echo >&2

timestamp "AI prompt copied to clipboard for"
timestamp "Template: $template"
timestamp "Args: $*"
while read -r filepath; do
    [ -z "$filepath" ] && continue
    timestamp "Files: $filepath"
done < <(tr '\t' '\n' <<< "$quoted_filepaths")
