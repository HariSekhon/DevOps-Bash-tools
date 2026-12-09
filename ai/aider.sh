#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 16:41:58 +0700 (Wed, 09 Dec 2026)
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
Runs Aider with a default model from the environment and without auto-commit
so I can use git_diff_commit.sh

Uses environment variable AI_MODEL,
or if not set OLLAMA_AIDER_MODEL_DEFAULT if ollama is installed and in \$PATH
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<prompt> [<aider_args>]"

help_usage "$@"

min_args 1 "$@"

check_bin aider

prompt="$1"
shift || :

if ! is_blank "${AIDER_MODEL:-}"; then
    timestamp "Using default Aider model from environment: $AIDER_MODEL"
else
    if ! is_blank "${OLLAMA_AIDER_MODEL_DEFAULT:-}" &&
       type -P ollama &>/dev/null; then
        timestamp "Using default Ollama model from environment: $OLLAMA_AIDER_MODEL_DEFAULT"
        AIDER_MODEL="$OLLAMA_AIDER_MODEL_DEFAULT"
    fi
fi

#if [ -f "$prompt" ]; then
#    timestamp "File passed to Aider, reading contents into prompt"
#    prompt="$(cat "$prompt")"
#fi

aider \
      --model "$AIDER_MODEL" \
      --no-auto-commits \
      --message "$prompt"
