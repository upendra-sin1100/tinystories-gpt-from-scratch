# TinyStories GPT from scratch

A 27M-parameter, Llama-style language model trained from scratch on [TinyStories](https://huggingface.co/datasets/roneneldan/TinyStories) using Karpathy's [llama2.c](https://github.com/karpathy/llama2.c) training code. This repository documents the experiment: configuration, loss log, and sample outputs. It does not include the training code, checkpoints, or the dataset.

## Experiment

- Dataset: TinyStories
- Tokenizer: custom 4096-token SentencePiece (BPE) tokenizer
- Architecture: 8 layers, dim 512, 8 heads, context length 256 (about 27M parameters)
- Training: 20,000 iterations, 32,768 tokens per iteration
- Data: about 4.97 million stories, 978M tokens (958M training, 19.7M validation)
- Tokens processed: 655,360,000, about 0.68 passes over the training data and about 24 tokens per parameter
- Final loss: train 1.1294, validation 1.1226
- Hardware: RTX 4050 Laptop GPU (6 GB), about 630 ms per iteration, about 3.5 hours
- Setup: trained remotely on a friend's laptop over Tailscale and SSH, then run for inference on CPU

The exact command and settings are in [train_command.txt](train_command.txt).

## Validation loss

| Step | Validation loss |
|---|---|
| 4,000 | 1.3761 |
| 6,000 | 1.3059 |
| 12,000 | 1.1881 |
| 15,000 | 1.1488 |
| 18,000 | 1.1256 |
| 20,000 | 1.1226 |

The full log is in [loss_log.md](loss_log.md).

## Results

[`results/`](results/) contains generations from two checkpoints, using the same 3 prompts at temperatures 0.3, 0.6 and 0.9:

- `results_step7000.txt`: checkpoint at iteration 7,000
- `results_final.txt`: final checkpoint at iteration 20,000

Both were produced with [compare.sh](compare.sh).

## Run it yourself

1. Clone [karpathy/llama2.c](https://github.com/karpathy/llama2.c) and install PyTorch, NumPy and SentencePiece.
2. Download the weights and `tok4096.model` from Hugging Face (link below).
3. Put `tok4096.model` in `llama2.c/data/`.
4. Generate text:

```bash
python sample.py --checkpoint=tinystories_27m.pt --device=cpu \
  --start="Once upon a time" --temperature=0.7 --top_k=40 --max_new_tokens=100
```

To compare checkpoints on a fixed set of prompts, run [compare.sh](compare.sh). It takes a checkpoint path and an output file, and generates 9 samples (3 prompts at temperatures 0.3, 0.6 and 0.9):

```bash
# checkpoint at iteration 7,000
bash compare.sh out/ckpt_step7000.pt results_step7000.txt

# final checkpoint (iteration 20,000)
bash compare.sh out/ckpt.pt results_final.txt
```

It looks for llama2.c in ~/llama2.c by default (set LLAMA2C to point somewhere else), and you should activate your Python environment first.

## Live demo

Try the model in your browser: https://huggingface.co/spaces/UpendraTomar/tinystories-demo

## Limitations

This is a small base model that continues story text. It is not a chatbot and does not follow instructions. It loses track of characters and plot in longer stories and sometimes writes sentences that are fluent but illogical. Validation loss is measured per token with a 4,096-token vocabulary, so it is not comparable to models that use the 32,000-token Llama tokenizer.

## Weights

Weights and tokenizer: https://huggingface.co/UpendraTomar/tinystories-27m

## Credits

- Training and inference code: [karpathy/llama2.c](https://github.com/karpathy/llama2.c)
- Dataset: [TinyStories](https://huggingface.co/datasets/roneneldan/TinyStories) (Eldan and Li)