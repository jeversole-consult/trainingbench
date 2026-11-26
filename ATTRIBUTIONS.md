# Attributions

TrainingBench is Apache-2.0 licensed source code authored by
Eversole Learning, LLC. The `LICENSE` and `NOTICE` files at the
repo root cover TrainingBench's own code and the attribution
pattern for the Python packages installed via
`requirements.txt`.

This file documents TrainingBench's relationship with
third-party research datasets that operators may optionally
download to reproduce example workflows. **No third-party
dataset content ships with TrainingBench.**

## GSM8K (optional, operator-downloaded)

[GSM8K](https://github.com/openai/grade-school-math) is a
public dataset of grade-school math word problems released by
OpenAI under the MIT license.

**Citation**:

> Cobbe, K., Kosaraju, V., Bavarian, M., Chen, M., Jun, H.,
> Kaiser, L., Plappert, M., Tworek, J., Hilton, J., Nakano, R.,
> Hesse, C., & Schulman, J. (2021).
> *Training Verifiers to Solve Math Word Problems*.
> arXiv:2110.14168.

**How TrainingBench uses it**: the `math-example` demo
workflow uses GSM8K problems as its training and evaluation
content. The helper scripts in `scripts/` download GSM8K from
HuggingFace and reformat it into TrainingBench's harness
contract:

- `scripts/download_gsm8k.py` — fetches the dataset into
  `datasets/math/` on the operator's workstation
- `scripts/prep_math_example_jsonl.py` — produces the
  training/eval JSONL files locally

**What TrainingBench ships**:

- The scripts (TrainingBench-authored)
- No GSM8K content

**What TrainingBench does NOT ship**:

- GSM8K source data
- Any reformatted / derivative GSM8K content

Operators who want the `math-example` demo run the two scripts
on their own workstation; the output JSONL files are explicitly
gitignored so they stay local. GSM8K is downloaded under its
own MIT license via HuggingFace; TrainingBench is not a
distribution channel for it.

If you are using TrainingBench with a different dataset of your
own choosing, this section does not apply. TrainingBench is
dataset-agnostic — `math-example` is one example configuration.

---

## LLM providers and model weights

TrainingBench is LLM-agnostic. The operator configures the LLM
of their choice via `.env` (see `.env.example` for the options
and the Install guide for the walkthrough). Options include
downloaded models from HuggingFace, local inference servers
such as Ollama, and flagship API providers.

TrainingBench does not ship, redistribute, or endorse any
specific LLM. Operators who download a model or call an API
agree to that model/provider's own terms at the source
(HuggingFace license gate, API provider signup, etc.).

Attribution and license compliance for LLM choice is the
operator's responsibility and lives outside this file.
