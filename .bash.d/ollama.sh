#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-07 03:56:08 +0700 (Mon, 07 Dec 2026)
#
#  vim:ts=4:sts=4:sw=4:et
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

# ============================================================================ #
#                                  O l l a m a
# ============================================================================ #

export OLLAMA_API_BASE="http://localhost:11434"

if [ -n "${AI_MODEL:-}" ]; then
    export OLLAMA_MODEL="ollama/$AI_MODEL"

    export OLLAMA_CHAT_MODEL="ollama_chat/$AI_MODEL"

    # uses the ollama_chat/ prefix to find Ollama for the model
    export OLLAMA_AIDER_MODEL="$OLLAMA_CHAT_MODEL"
fi

# workaround for OSC keystrokes leak in GNU screen after ollama requests terminal colour coding but stops reading
# before the Terminal response can make it back through screen
#
# See HariSekhon/Knowledge-Base page on GNU screen:
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/screen.md
#
ollama(){
    if is_in_screen; then
        TERM=dumb command ollama "$@"
    else
        command ollama "$@"
    fi
}

# stop all models
ostop(){
    ollama ps |
    grep -v "NAME" |
    awk '{print $1}' |
    xargs -L1 --no-run-if-empty command ollama stop
}
