#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: ollama show {model}
#
#  Author: Hari Sekhon
#  Date: 2026-12-10 02:17:24 +0700 (Thu, 10 Dec 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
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
Executes a command for every Ollama model found

All arguments become the command template


WARNING: do not run any command reading from standard input, otherwise it will consume the model names
         and exit after the first iteration.
         If you really need to read from the terminal read from /dev/tty or similar instead


The command template replaces {model} with the model name in each iteration

eg.
    ${0##*/} ollama show {model}
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<command> <args>"

help_usage "$@"

#num_args 1 "$@"

while read -r model; do
    echo "# ============================================================================ #" >&2
    echo "# $model" >&2
    echo "# ============================================================================ #" >&2
    echo >&2
    cmd=("$@")
    cmd=("${cmd[@]//\{model\}/$model}")
    # need eval'ing to able to inline quoted script
    # shellcheck disable=SC2294
    #eval "${cmd[@]}"
    "${cmd[@]}"
    echo >&2
done < <(
    ollama list |
    tail -n +2 |
    awk '{print $1}'
)
