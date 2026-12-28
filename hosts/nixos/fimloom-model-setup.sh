#!/usr/bin/env bash
# Import the exact upstream recommended base GGUF into the local Ollama daemon.
set -euo pipefail

if [[ $# -gt 1 ]]; then
  echo "Usage: fimloom-model-setup [existing-gguf-path]" >&2
  exit 2
fi

export OLLAMA_HOST=http://127.0.0.1:11434
model="${1:-$HOME/.local/share/fimloom/models/qwen2.5-coder-7b-q4_k_m.gguf}"
model="$(realpath -m -- "$model")"
expected_sha=c1096c17c7f49aff6f82ec4b1ff36b87a52893a4a37e2cf644019e192930dcab
url=https://huggingface.co/nerve4/Qwen2.5-Coder-7B-GGUF/resolve/main/qwen2.5-coder-7b-q4_k_m.gguf
tag=qwen2.5-coder:7b-fimloom

# Match the upstream FROM syntax. Directory names may contain spaces.
filename="$(basename -- "$model")"
if [[ ! "$filename" =~ ^[A-Za-z0-9._-]+$ ]]; then
  echo "Use a GGUF filename containing only letters, digits, dots, underscores or hyphens." >&2
  exit 1
fi
model_dir="$(dirname -- "$model")"
verify() {
  (cd -- "$model_dir" && printf '%s  %s\n' "$expected_sha" "$1" | sha256sum --check -)
}

# Fail before the large download if the daemon is unavailable.
if ! ollama list >/dev/null; then
  echo "Ollama is not reachable. Check systemctl status ollama." >&2
  exit 1
fi
mkdir -p -- "$model_dir"
if [[ ! -f "$model" ]]; then
  if [[ $# -eq 1 ]]; then
    echo "The supplied GGUF does not exist: $model" >&2
    exit 1
  fi
  curl --fail --location --continue-at - --output "$model.part" "$url"
  verify "$filename.part"
  mv -- "$model.part" "$model"
else
  verify "$filename"
fi

# Keep the Modelfile beside the GGUF so Ollama resolves the relative path.
modelfile="$(mktemp "$(dirname -- "$model")/fimloom.Modelfile.XXXXXX")"
trap 'rm -f -- "$modelfile"' EXIT
printf 'FROM ./%s\n\n' "$filename" > "$modelfile"
cat >> "$modelfile" <<'MODELFILE'
TEMPLATE """{{ if .Suffix }}<|fim_prefix|>{{ .Prompt }}<|fim_suffix|>{{ .Suffix }}<|fim_middle|>{{ else }}{{ .Prompt }}{{ end }}"""

PARAMETER num_ctx 8192
PARAMETER stop "<|endoftext|>"
PARAMETER stop "<|fim_prefix|>"
PARAMETER stop "<|fim_suffix|>"
PARAMETER stop "<|fim_middle|>"
PARAMETER stop "<|fim_pad|>"
PARAMETER stop "<|repo_name|>"
PARAMETER stop "<|file_sep|>"
PARAMETER stop "<|im_end|>"
MODELFILE

ollama create "$tag" -f "$modelfile"
ollama show "$tag" >/dev/null
echo "Ready: $tag (restart Neovim if it was already open)."
