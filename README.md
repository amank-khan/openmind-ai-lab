# OpenMind AI Lab

A private, self-hosted AI chat lab built with **Ollama + Dolphin Llama 3 8B + Node.js**. Designed to run in GitHub Codespaces and expose a simple web chat plus an OpenAI-compatible API.

## Architecture

- **Model runtime:** Ollama
- **Base model:** `dolphin-llama3:8b`
- **Custom model:** `dolphin-openmind` (created from `Modelfile`)
- **Backend:** Node.js 22 + Express
- **Web UI:** lightweight vanilla HTML/CSS/JS
- **Ollama API:** bound to localhost port 11434; do not expose it publicly
- **App:** port 3000

## Run in GitHub Codespaces

1. Open this repository and choose **Code → Codespaces → Create codespace on main**.
2. Use a machine with at least 4 CPUs and 16 GB RAM if available. Model download needs several GB of storage and a stable connection.
3. Wait for the post-create setup to finish. It installs dependencies, installs Ollama if needed, downloads the base model, and creates `dolphin-openmind`.
4. The app starts on port 3000. Open the forwarded **OpenMind AI** port.

First-time setup can take a while because the model is several gigabytes. CPU-only inference is supported but can be slow. Codespaces availability, machine quotas, and session lifetime are controlled by GitHub.

## Local run (Debian/Ubuntu)

Requirements: Node.js 22+, curl, and Ollama.

```bash
curl -fsSL https://ollama.com/install.sh | sh
ollama serve
ollama pull dolphin-llama3:8b
ollama create openmind-uncensored -f openmind-uncensored
ollama run openmind-uncensored
npm install
npm start
```

In another terminal, start Ollama if it is not already running:

```bash
ollama serve
```

Open http://localhost:3000.

## API

Health check:

```bash
curl http://localhost:3000/health
```

Chat completion:

```bash
curl http://localhost:3000/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "dolphin-openmind",
    "messages": [
      {"role": "user", "content": "Jelaskan apa itu machine learning."}
    ],
    "stream": false
  }'
```

The endpoint accepts the common OpenAI chat-completions shape: `model`, `messages`, `temperature`, `max_tokens`, and `stream`. Streaming responses use server-sent events.

### Optional API key

Set `APP_API_KEY` in the Codespaces secret/environment or in a local `.env` file. When configured, send:

```http
Authorization: Bearer YOUR_API_KEY
```

The web UI includes an API-key field for this case. If `APP_API_KEY` is empty, API authentication is disabled. Do not use an unauthenticated public endpoint for sensitive workloads.

## Configuration

- `OLLAMA_HOST`: Ollama base URL (default `http://127.0.0.1:11434`)
- `OLLAMA_MODEL`: model name (default `dolphin-openmind`)
- `PORT`: web/API port (default `3000`)
- `APP_API_KEY`: optional bearer token
- `MAX_TOKENS`: default maximum generated tokens (default `1024`)

The custom model uses a 4096-token context to reduce memory pressure. Adjust `num_ctx` in `Modelfile` if the machine has sufficient RAM.

## Important notes

- This is a personal development environment, not a hardened production deployment.
- Keep port 11434 private. Only expose port 3000.
- Do not commit API keys, passwords, or private data.
- Dolphin is an instruction-tuned model; verify important factual, legal, medical, and financial claims independently.
