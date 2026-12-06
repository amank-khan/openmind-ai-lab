import "dotenv/config";
import express from "express";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { chatWithOllama, ollamaHealth } from "./ollama.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();
const PORT = Number(process.env.PORT || 3000);
const MODEL = process.env.OLLAMA_MODEL || "dolphin-openmind";
const MAX_TOKENS = Number(process.env.MAX_TOKENS || 1024);
const API_KEY = process.env.APP_API_KEY || "";

app.disable("x-powered-by");
app.use(express.json({ limit: "1mb" }));
app.use(express.static(path.join(__dirname, "../public")));

function authenticate(req, res, next) {
  if (!API_KEY) return next();
  const supplied = req.get("authorization") || "";
  if (supplied !== `Bearer ${API_KEY}`) {
    return res.status(401).json({ error: { message: "Invalid or missing API key", type: "authentication_error" } });
  }
  next();
}

app.get("/health", async (_req, res) => {
  try {
    const data = await ollamaHealth();
    res.json({
      status: "ok",
      service: "openmind-ai-lab",
      model: MODEL,
      ollama: "connected",
      available_models: (data.models || []).map((item) => item.name)
    });
  } catch (error) {
    res.status(503).json({ status: "degraded", service: "openmind-ai-lab", error: error.message });
  }
});

app.post("/v1/chat/completions", authenticate, async (req, res) => {
  const { messages, stream = false } = req.body || {};
  if (!Array.isArray(messages) || messages.length === 0) {
    return res.status(400).json({ error: { message: "messages must be a non-empty array", type: "invalid_request_error" } });
  }
  if (!messages.every((m) => m && typeof m.role === "string" && typeof m.content === "string")) {
    return res.status(400).json({ error: { message: "Each message needs string role and content fields", type: "invalid_request_error" } });
  }

  const controller = new AbortController();
  res.on("close", () => {
    if (!res.writableEnded) controller.abort();
  });

  const requestedModel = typeof req.body.model === "string" ? req.body.model : MODEL;
  const options = {};
  if (Number.isFinite(Number(req.body.temperature))) options.temperature = Number(req.body.temperature);
  if (Number.isFinite(Number(req.body.max_tokens))) options.num_predict = Math.min(8192, Math.max(1, Number(req.body.max_tokens)));
  else options.num_predict = MAX_TOKENS;

  try {
    const upstream = await chatWithOllama({
      model: MODEL,
      messages,
      stream: Boolean(stream),
      options
    }, { signal: controller.signal });

    if (stream) {
      res.status(200);
      res.set({
        "Content-Type": "text/event-stream; charset=utf-8",
        "Cache-Control": "no-cache, no-transform",
        "Connection": "keep-alive",
        "X-Accel-Buffering": "no"
      });
      const decoder = new TextDecoder();
      let buffer = "";
      for await (const chunk of upstream.body) {
        buffer += decoder.decode(chunk, { stream: true });
        const lines = buffer.split("\n");
        buffer = lines.pop() || "";
        for (const line of lines) {
          if (!line.trim()) continue;
          let item;
          try { item = JSON.parse(line); } catch { continue; }
          if (item.message?.content) {
            res.write(`data: ${JSON.stringify({
              id: "chatcmpl-openmind",
              object: "chat.completion.chunk",
              model: requestedModel,
              choices: [{ index: 0, delta: { content: item.message.content }, finish_reason: null }]
            })}\n\n`);
          }
          if (item.done) {
            res.write(`data: ${JSON.stringify({
              id: "chatcmpl-openmind",
              object: "chat.completion.chunk",
              model: requestedModel,
              choices: [{ index: 0, delta: {}, finish_reason: "stop" }]
            })}\n\n`);
            res.write("data: [DONE]\n\n");
          }
        }
      }
      buffer += decoder.decode();
      if (buffer.trim()) {
        try {
          const item = JSON.parse(buffer);
          if (item.message?.content) {
            res.write(`data: ${JSON.stringify({
              id: "chatcmpl-openmind",
              object: "chat.completion.chunk",
              model: requestedModel,
              choices: [{ index: 0, delta: { content: item.message.content }, finish_reason: null }]
            })}\n\n`);
          }
          if (item.done) res.write("data: [DONE]\n\n");
        } catch {}
      }
      return res.end();
    }

    const data = await upstream.json();
    const content = data.message?.content || "";
    return res.json({
      id: "chatcmpl-openmind",
      object: "chat.completion",
      created: Math.floor(Date.now() / 1000),
      model: requestedModel,
      choices: [{ index: 0, message: { role: "assistant", content }, finish_reason: "stop" }],
      usage: {
        prompt_tokens: data.prompt_eval_count || 0,
        completion_tokens: data.eval_count || 0,
        total_tokens: (data.prompt_eval_count || 0) + (data.eval_count || 0)
      }
    });
  } catch (error) {
    if (res.headersSent) return res.end();
    if (error.name === "AbortError") return;
    return res.status(502).json({ error: { message: error.message, type: "upstream_error" } });
  }
});

app.get("*", (_req, res) => res.sendFile(path.join(__dirname, "../public/index.html")));

app.listen(PORT, "0.0.0.0", () => {
  console.log(`[OpenMind] Web/API listening on port ${PORT}`);
});
