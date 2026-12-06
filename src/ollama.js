const OLLAMA_HOST = (process.env.OLLAMA_HOST || "http://127.0.0.1:11434").replace(/\/$/, "");

export async function chatWithOllama(payload, { signal } = {}) {
  const response = await fetch(`${OLLAMA_HOST}/api/chat`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload),
    signal
  });

  if (!response.ok) {
    const detail = await response.text().catch(() => "");
    throw new Error(`Ollama error (${response.status}): ${detail || response.statusText}`);
  }

  return response;
}

export async function ollamaHealth() {
  const response = await fetch(`${OLLAMA_HOST}/api/tags`, {
    signal: AbortSignal.timeout(2500)
  });
  if (!response.ok) throw new Error(`Ollama returned HTTP ${response.status}`);
  return response.json();
}
