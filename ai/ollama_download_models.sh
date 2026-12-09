#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 16:36:55 +0700 (Tue, 08 Dec 2026)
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

kb_page="https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md"
local_page="$srcdir/../../knowledge/ollama.md"

# shellcheck disable=SC2034,SC2154
usage_description="
Downloads the best free models in Ollama

By default dynamically uses the list published in my HariSekhon/Knowledge-Base repo's Ollama page

Automatically switches to the MLX optimized models if running on Apple Silicon hardware

Can override which models to download by supplying your own list of models as arguments


See Also:

    https://github.com/HariSekhon/Knowledge-Base

    $kb_page

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<models>"

help_usage "$@"

#min_args 1 "$@"

check_bin curl
check_bin awk
check_bin ollama

bash4_required

timestamp "Checking the Ollama server is running"
echo
ollama --version
echo

declare -A models

num_failed_downloads=0

download_models(){
    if [[ ${#models[@]} -eq 0 ]]; then
        die "ERROR: No models extracted"
    fi

    local models_ordered
    models_ordered="$(
        tr '[:space:]' '\n' <<< "${models[@]}" |
        sed '/^[[:space:]]*$/d' |
        sort -u
    )"

    timestamp "Total Models selected: ${#models[@]}"
    timestamp "Models to be installed:
    "
    echo "$models_ordered"
    echo

    export CHECK_INTERNET_IMPORTANT_WEBSITES="
        ollama.com
        ollama.ai
    "
    if is_blank "${NO_INTERNET_CHECK:-}"; then
        "$srcdir/../checks/check_internet.sh"
        echo
    fi

    # want splitting because we take multi-model environment variables
    # and models never have spaces in the names
    # shellcheck disable=SC2068
    while read -r model; do
        timestamp "Pulling model: $model"
        if ! ollama pull "$model"; then
            ((num_failed_downloads+=1))
        fi
        echo
    done <<< "$models_ordered"

    if [ "$num_failed_downloads" -gt 0 ]; then
        timestamp "ERROR: $num_failed_downloads models failed to download"
        exit 1
    fi
    timestamp "All Ollama AI Model Downloads Completed Successfully"
}

is_ollama_model(){
    local arg="$1"
    # allow arbitrarily deep registry/namespace paths (e.g. registry:port/user/model) plus an optional :tag
    [[ "$arg" =~ ^([[:alnum:]_][[:alnum:]_.:-]*/)*[[:alnum:]_][[:alnum:]_.-]*(:[[:alnum:]_][[:alnum:]_.-]*)?$ ]]
}

if [ $# -gt 0 ]; then
    # build an associative array the same as the markdown load for compatibility
    for model; do
        if ! is_ollama_model "$model"; then
            die "Invalid model name given: $model"
        fi
        models["$model"]="$model"
    done
    # run the download and quit, thereby avoiding the complexity in the rest of the script
    download_models
    exit 0
fi

markdown_tmp="$(mktemp)"
trap_cmd "rm -f '$markdown_tmp'"
if [ -f "$local_page" ]; then
    timestamp "Using local markdown page: $local_page"
    cp "$local_page" "$markdown_tmp"
else
    timestamp "Fetching latest list of top free models published at: $kb_page"
    raw_url="$("$srcdir/../github/github_url_to_raw_url.sh" "$kb_page")"
    timestamp "Using raw page: $raw_url"
    curl -fsSL "$raw_url" -o "$markdown_tmp"
fi

models_default_tmp="$(mktemp)"
trap_cmd "rm -f '$markdown_tmp' '$models_default_tmp'"
models_mlx_tmp="$(mktemp)"
trap_cmd "rm -f '$markdown_tmp' '$models_default_tmp' '$models_mlx_tmp'"

# have pinned block extraction between HTML comments MODELS_START and MODELS_END specifically put as anchors
# so the code block indexes will not change as the rest of the markdown doc is updated
timestamp "Parsing Markdown Notes for Models"
"$srcdir/../bin/html_extract_between_tags.sh" "$markdown_tmp" MODELS_START MODELS_END |
"$srcdir/../markdown/markdown_extract_block.sh" 1 shell |
"$srcdir/../bin/decomment.sh" |
tee "$models_default_tmp" |
debug_pipe_dump ||
die "Parse Failure on Models"

if ! [ -s "$models_default_tmp" ]; then
    die "ERROR: Failed to extract default model definition block from markdown"
fi

timestamp "Parsing Markdown Notes for MLX Models"
"$srcdir/../bin/html_extract_between_tags.sh" "$markdown_tmp" MODELS_START MODELS_END |
"$srcdir/../markdown/markdown_extract_block.sh" 2 shell |
"$srcdir/../bin/decomment.sh" |
tee "$models_mlx_tmp" |
debug_pipe_dump ||
die "Parse Failure on Models MLX"

if ! [ -s "$models_mlx_tmp" ]; then
    die "ERROR: Failed to extract MLX model definition block from markdown"
fi

upsert_model(){
    line="$1"
    env_var="${line%%=*}"
    value="${line#*=}"
    value="${value##\"}"
    value="${value%%\"}"
    value="${value##\'}"
    value="${value%%\'}"
    if ! [[ "$env_var" =~ ^[[:alnum:]_]+_MODELS?$ ]]; then
        die "Invalid Model Environment Variable '$env_var' Detected in line: $line"
    fi
    # because MODELS environment variables have space separated models so split a test and append each one
    if [[ "$env_var" =~ ^[[:alnum:]_]+_MODELS$ ]]; then
        for sub_value in $value; do
            if ! is_ollama_model "$sub_value"; then
                die "Invalid Model Value '$sub_value' Detected in line: $line"
            fi
            models["$env_var"]+="$sub_value "
        done
    else
        if ! is_ollama_model "$value"; then
            die "Invalid Model Value '$value' Detected in line: $line"
        fi
        models["$env_var"]="$value"
    fi
}

# '|| [ -n "$line" ]' so a final line lacking a trailing newline is still processed
while read -r line || [ -n "$line" ]; do
    if [[ "$line" =~ _MODELS=\"[[:space:]]*$ ]]; then
        while read -r line2 || [ -n "$line2" ]; do
            if [[ "$line2" =~ ^[[:space:]]*\"[^\"]*$ ]]; then
                break
            fi
            line+="$line2 "
        done
    fi
    upsert_model "$line"
done < "$models_default_tmp"

if type -P sysctl &>/dev/null && sysctl -n machdep.cpu.brand_string 2>/dev/null | grep -q '^Apple M'; then
    timestamp "Apple Silicon detected - applying MLX overrides"
    echo >&2
    while read -r line || [ -n "$line" ]; do
        if [[ "$line" =~ _MODELS_MLX=\"[^\"]*$ ]]; then
            while read -r line2 || [ -n "$line2" ]; do
                if [[ "$line2" =~ ^[[:space:]]*\"[[:space:]]*$ ]]; then
                    break
                fi
                line+="$line2 "
            done
        fi
        upsert_model "$line"
    done < <(grep -E "_MODELS?_MLX=" "$models_mlx_tmp" | sed 's/\(_MODELS*\)_MLX=/\1=/' || :)
fi

download_models
