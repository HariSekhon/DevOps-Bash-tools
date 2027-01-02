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
#                 A r t i f i c i a l   I n t e l l i g e n c e
# ============================================================================ #

# want this expanded once up front
# shellcheck disable=SC2139,SC2154
alias ai="cd $bash_tools/ai"
alias aic="cd $github/ai"
alias aip="ai_prompt_template.sh"

export AI_MODEL_NAME_DEFAULT="qwen4"
export AI_MODEL_VERSION_DEFAULT="35b-a3b-nvfp4"

export AI_MODEL_DEFAULT="$AI_MODEL_NAME_DEFAULT:$AI_MODEL_VERSION_DEFAULT"

export AI_MODEL="$AI_MODEL_DEFAULT"

# for devin-desktop command
add_PATH ~/.codeium/windsurf/bin

# Devin suffers from the same issue as Ollama in terminal escape sequence leakage in Screen
# this is the workaround
#
# See HariSekhon/Knowledge-Base page on GNU screen:
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/screen.md
#
devin(){
    if is_in_screen; then
        TERM=dumb command devin "$@"
    else
        command devin "$@"
    fi
}
