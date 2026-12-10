#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-10 01:46:48 +0700 (Thu, 10 Dec 2026)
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
Launches each installed Ollama AI Model against a given prompt to test them

Prints a table of models vs total runtimes in ascending time order,
which includes their startup overhead for the same prompt


This shows which models have heavyweight startup costs vs lighter models


By default iterates the list of installed AI Models determined from adjacent script but omits desktop apps
that cannot take a prompt and exit such as ChatGPT desktop and DeepSeek Harness:

    ollama_models_installed_with_tooling.sh


User can specify a list of models on the command line as args,
in which case it is the user's responsibility to check they are actually installed and working


If the environment variable MARKDOWN_OUTPUT_FILE is set to any value, will ask the AI agent to generate a markdown file
of that name and the model and agent suffixed, with markdown tick boxes next to each recommended fix


Used by adjacent script:

    ollama_critique.sh


Uses adjacent scripts:

    ollama_launch.sh

    ollama_agents_installed.sh


Lists the prioritized agent list:

    ollama_agents_installed.sh --help


See HariSekhon/Knowledge-Base AI Ollama page for reasonings:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md


Environment Variables:

    AI_AGENT            the Ollama name of an installed AI Agent. Assumes you have installed this agent already
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<prompt> [<models>]"

help_usage "$@"

min_args 1 "$@"

original_prompt="$1"
shift || :

# had left this to ollama_launch.sh but because I want to be explicit in the markdown output file suffix it's better to
# have this set early and interpolated explicitly into the markdown filename for consistency
agent="${AI_AGENT:-}"
if is_blank "$agent"; then
    timestamp "No AI agent specified, will pick first available agent"
    agent="$(
        "$srcdir/ollama_agents_installed.sh" |
        head -n 1 || :
    )"
    if is_blank "$agent"; then
        die "No installed AI agents detected! Is your Ollama setup incomplete?"
    fi
    timestamp "Using detected AI agent: $agent"
fi

models=()
if [ "${#@}" -gt 0 ]; then
    models=("$@")
else
    models_output="$(
        "$srcdir/ollama_models_installed_with_tooling.sh" |
        # Devstral was a RAM hog
        # DeepSeek had issues with both Claude Code and OpenCode
        # Mistral has Ollama warnings it doesn't work with Copilot and had a terroibly bad hallucination result for a trivial prompt
        # glm-ocr had horrible hallucinations for a trivial prompt
        grep -Fvi \
             -e devstral \
             -e deepseek-coder \
             -e mistral \
             -e glm-ocr \
        || :
    )"
    while IFS= read -r model; do
        models+=("$model")
    done <<< "$models_output"
fi

export NON_INTERACTIVE=1

timestamp "Testing ${#models[@]} Ollama AI Models"
echo

bash4_required
declare -A timings=()

succeeded=0
failed=0

for model in "${models[@]}"; do

    if ! is_blank "${MARKDOWN_OUTPUT_FILE:-}"; then
        markdown_output_file="$MARKDOWN_OUTPUT_FILE.$model.$agent.md"
        prompt="$original_prompt

    Run silently and output all recommendations to a markdown file called '$markdown_output_file'
    without writing to any other files or editing anything else.
    At the top of the file record how long you spent in total on everything.
    At the end you should have output only a single line:

    Markdown Results written to: <full_path_to_the_output_markdown_file>

    There should be no other output unless there are warnings or errors.
    "
    fi

    hr
    echo "Model: $model"
    hr
    echo
    if [ -f "$markdown_output_file" ]; then
        timestamp "Markdown output file already exists, skipping this model"
        echo
        echo
        continue
    fi
    export AI_MODEL="$model"
    model_start_time="$SECONDS"
    if time "$srcdir/ollama_launch.sh" "$prompt"; then
        ((succeeded+=1))
        model_end_time="$SECONDS"
        model_seconds="$((model_end_time - model_start_time))"
        timings["$model"]="$model_seconds"
        echo
        timestamp "Model '$model' completed successfully in $model_seconds seconds"
    else
        ((failed+=1))
        echo
        timestamp "Model '$model' FAILED"
        timings["$model"]="FAILED"
    fi
    echo
    echo
done

echo
timestamp "$succeeded Ollama AI Model Tests Completed Successfully after $SECONDS seconds"
if [ "$failed" -gt 0 ]; then
    timestamp "$failed Ollama AI Models FAILED"
fi
echo

echo
{
    printf 'Model\tTime_in_Seconds\n'
    for model in "${models[@]}"; do
        printf '%-s\t%s\n' "$model" "${timings[$model]}"
    done
} |
column -t |
{
    # trick to not sort the header
    IFS= read -r header
    printf '%s\n' "$header"
    sort -k2n
}
