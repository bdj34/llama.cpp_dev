#!/usr/bin/env python3
"""
calibrate_ratio.py -- measure the real chars/token ratio for a task's inputs.

Byte-size caps are a proxy: the safe cap is (input budget) x (chars per token), and that ratio
varies with the text. This samples lines across the SIZE RANGE (always including the largest,
which is the one that decides the budget), tokenizes each the way the runtime will, and reports
the MINIMUM ratio seen -- the conservative value to size a byte cap with.

    ./calibrate_ratio.py -i inputs_1.txt -m models/ggml-vocab-gemma-4.gguf --budget 18661
"""
import argparse, subprocess, sys
from pathlib import Path

_HERE = Path(__file__).resolve()


def ntok(binary, model, text):
    # --no-escape + our own \n substitution == convertEscapedNewlines(), exactly (see count_tokens.py)
    r = subprocess.run([binary, "-m", model, "--stdin", "--show-count", "--ids", "--no-escape"],
                       input=text.replace("\\n", "\n").encode(), capture_output=True)
    if r.returncode != 0:
        sys.exit(f"llama-tokenize failed:\n{r.stderr.decode()[-1500:]}")
    for line in reversed(r.stdout.decode().splitlines()):
        if "Total number of tokens" in line:
            return int(line.rsplit(":", 1)[1].strip())
    sys.exit("could not parse a token count")


def main():
    ap = argparse.ArgumentParser(description="Measure chars/token across an inputs file.")
    ap.add_argument("-i", "--inputs", required=True)
    ap.add_argument("-m", "--model", required=True)
    ap.add_argument("--bin", default=str(_HERE.parents[2] / "build/bin/llama-tokenize"))
    ap.add_argument("-n", "--sample", type=int, default=25, help="lines to tokenize (default 25)")
    ap.add_argument("--budget", type=int, help="input budget in tokens; prints the safe byte cap")
    a = ap.parse_args()

    lines = Path(a.inputs).read_text(encoding="utf-8").splitlines()
    if not lines:
        sys.exit("empty inputs file")
    # Rank by size and sample evenly across the range, always keeping the largest line.
    order = sorted(range(len(lines)), key=lambda i: len(lines[i]), reverse=True)
    k = min(a.sample, len(order))
    picks = sorted({order[0]} | {order[i * (len(order) - 1) // max(k - 1, 1)] for i in range(k)})

    print(f"{'line':>7} {'chars':>9} {'tokens':>8} {'c/tok':>7}")
    worst = (float("inf"), None)
    for i in picks:
        c = len(lines[i]); t = ntok(a.bin, a.model, lines[i]); r = c / max(t, 1)
        print(f"{i+1:>7} {c:>9,} {t:>8,} {r:>7.2f}")
        if r < worst[0]:
            worst = (r, i + 1)
    print(f"\nminimum ratio seen: {worst[0]:.2f} c/tok (line {worst[1]}) -- size caps with THIS value")
    print(f"largest line: {len(lines[order[0]]):,} chars -> {ntok(a.bin, a.model, lines[order[0]]):,} tokens")
    if a.budget:
        print(f"safe byte cap at budget {a.budget:,} tok: {int(a.budget * worst[0]):,} B")


if __name__ == "__main__":
    main()
