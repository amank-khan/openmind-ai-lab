#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

mkdir -p logs
echo "[OpenMind] Installing Node dependencies..."
npm install

if ! command -v ollama >/dev/null 2>&1; then
  echo "[OpenMind] Installing Ollama..."
  curl -fsSL https://ollama.com/install.sh | sh
fi

echo "[OpenMind] Starting Ollama temporarily for model setup..."
if ! curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  nohup ollama serve > logs/ollama.log 2>&1 &
fi

for attempt in $(seq 1 60); do
  if curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

if ! curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  echo "[OpenMind] Ollama did not become ready. See logs/ollama.log"
  exit 1
fi

if ! ollama list | awk 'NR > 1 {print $1}' | grep -qx 'dolphin-llama3:8b'; then
  echo "[OpenMind] Downloading dolphin-llama3:8b (this may take several minutes)..."
  ollama pull dolphin-llama3:8b
fi

if ! ollama list | awk 'NR > 1 {print $1}' | grep -qx 'dolphin-openmind:latest'; then
  echo "[OpenMind] Creating custom OpenMind model..."
  ollama create dolphin-openmind -f Modelfile
fi

echo "[OpenMind] Setup complete."
