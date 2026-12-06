#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p logs

if ! curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  echo "[OpenMind] Starting Ollama..."
  nohup ollama serve > logs/ollama.log 2>&1 < /dev/null &
fi

for attempt in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

if ! curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  echo "[OpenMind] Ollama is not ready; inspect logs/ollama.log"
  exit 1
fi

if ! pgrep -f '[n]ode src/server.js' >/dev/null 2>&1; then
  echo "[OpenMind] Starting web/API server..."
  nohup npm start > logs/app.log 2>&1 < /dev/null &
fi

echo "[OpenMind] Services started. App: http://localhost:3000"
