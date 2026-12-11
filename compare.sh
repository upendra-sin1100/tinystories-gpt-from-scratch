#!/bin/bash
# usage: bash compare.sh <checkpoint.pt> <output_file.txt>
# Paths are relative to the llama2.c folder. Set LLAMA2C to override its location.
CKPT=$1
OUT=$2
LLAMA2C=${LLAMA2C:-$HOME/llama2.c}
cd "$LLAMA2C" || exit 1
: > "$OUT"
for PROMPT in "Once upon a time" "One day, a little girl named Mia" "The dog and the cat"; do
  for TEMP in 0.3 0.6 0.9; do
    echo "=== prompt: $PROMPT | temp: $TEMP ===" >> "$OUT"
    python sample.py --checkpoint="$CKPT" --device=cpu --start="$PROMPT" --temperature=$TEMP >> "$OUT" 2>&1
    echo "" >> "$OUT"
  done
done
echo "saved to $OUT"
