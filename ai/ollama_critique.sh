#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 17:55:03 +0700 (Tue, 08 Dec 2026)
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
Launches a local AI Agent to critique a given script

Uses Ollama and the following environment variables:

    AI_AGENT - should be set to one of the Ollama supported AI agents
    AI_MODEL
    AI_MODEL_NAME
    AI_MODEL_VERSION

See the HariSekhon/Knowledge-Base page on Ollama:


"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<filename>"

help_usage "$@"

num_args 1 "$@"

filename="$1"

if ! [ -f "$filename" ]; then
    die "File not found: $filename"
fi

filename="$(readlink -f "$filename")"

AI_AGENT="${AI_AGENT:-opencode}"

# move this to an ai-prompts template in either this repo or HariSekhon/Knowledge-Base to abstract from the code
PROMPT="

Please read the file located at \"$filename\" from disk, analyze its dependencies, and provide a professional code review.

Focus on:

Potential bugs or edge-case failures.
Security vulnerabilities (e.g., injection, unsafe variable expansion).
Adherence to its language best practices.
Readability and maintainability.
"

"$srcdir/ollama_launch.sh" "$PROMPT"
