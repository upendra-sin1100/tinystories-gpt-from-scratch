#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    printf 'Usage: %s CHECKPOINT_PATH OUTPUT_FILE\n' "$0" >&2
    exit 2
fi

resolve_path() {
    local path=$1
    if command -v cygpath >/dev/null 2>&1 && [[ "$path" =~ ^[A-Za-z]:[\\/].* ]]; then
        path=$(cygpath -u "$path")
    fi
    if [[ "$path" != /* ]]; then
        path="$PWD/$path"
    fi
    printf '%s\n' "$path"
}

checkpoint=$(resolve_path "$1")
output_file=$(resolve_path "$2")
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
llama2_dir="$script_dir/../llama2.c"
sample_script="$llama2_dir/sample.py"

if [[ ! -f "$sample_script" ]]; then
    printf 'Could not find llama2.c sample.py: %s\n' "$sample_script" >&2
    exit 1
fi
if [[ ! -f "$checkpoint" ]]; then
    printf 'Checkpoint not found: %s\n' "$checkpoint" >&2
    exit 1
fi

prompts=(
    "Once upon a time, a little fox found a shiny red balloon."
    "One sunny morning, Lily and Max decided to build a treehouse."
    "A tiny turtle wanted to visit the moon, so she made a plan."
)

: > "$output_file"
for prompt in "${prompts[@]}"; do
    {
        printf 'Prompt: %s\n' "$prompt"
        (cd -- "$llama2_dir" && python sample.py \
            "--checkpoint=$checkpoint" \
            "--start=$prompt" \
            "--tokenizer=data/tok4096.model")
        printf '\n'
    } >> "$output_file"
done
