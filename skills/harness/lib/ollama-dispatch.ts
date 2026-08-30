#!/usr/bin/env bun
// ollama-dispatch.ts — bridge Nirvana harness → claude-ollama multi_agent_dispatch.py
import { spawnSync } from "node:child_process";
import * as fs from "node:fs";
import * as os from "node:os";
import * as path from "node:path";

const DISPATCH_PY = path.join(os.homedir(), ".claude/hooks/multi_agent_dispatch.py");

export type OllamaTaskType = "code" | "agent" | "text" | "vision";

export interface OllamaDispatchOpts {
  prompt: string;
  type?: OllamaTaskType;
  model?: string;
  timeoutMs?: number;
  outFile?: string;
}

export interface OllamaDispatchResult {
  ok: boolean;
  output: string;
  modelUsed: string | null;
  exitCode: number;
  stderr: string;
  durationMs: number;
  fallback?: string | null;
}

export function ollamaAvailable(): boolean {
  return fs.existsSync(DISPATCH_PY);
}

export function inferOllamaType(model?: string | null): OllamaTaskType {
  const m = (model || "").toLowerCase();
  if (m.includes("vision") || m.includes("qwen3.5") || m.includes("vl")) return "vision";
  if (m.includes("deepseek") || m.includes("nemotron") || m.includes("reason")) return "agent";
  if (m.includes("kimi-k2.7-code") || m.includes("coder") || m.includes("code")) return "code";
  if (m.includes("kimi-k2.6") || m.includes("minimax-m2")) return "agent";
  return "text";
}

export function dispatchOllama(opts: OllamaDispatchOpts): OllamaDispatchResult {
  const started = Date.now();

  if (!ollamaAvailable()) {
    return {
      ok: false,
      output: "",
      modelUsed: null,
      exitCode: 2,
      stderr: "missing dispatch.py",
      durationMs: Date.now() - started,
    };
  }

  const type = opts.type ?? inferOllamaType(opts.model);
  const args = [DISPATCH_PY, "--prompt", opts.prompt, "--type", type, "--no-audit"];
  if (opts.model) args.push("--model", opts.model);
  if (opts.outFile) {
    args.push("--out", opts.outFile);
  } else {
    args.push("--json-out");
  }

  const result = spawnSync("python3", args, {
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
    timeout: opts.timeoutMs,
  });

  const durationMs = Date.now() - started;
  let output = (result.stdout || "").trim();
  let modelUsed: string | null = null;
  let fallback: string | null = null;

  if (result.error) {
    return {
      ok: false,
      output,
      modelUsed,
      exitCode: result.error.code === "ENOENT" ? 127 : 1,
      stderr: result.error.message,
      durationMs,
    };
  }

  const exitCode = result.status ?? (result.signal ? 124 : 1);

  if (!opts.outFile && output.startsWith("{")) {
    try {
      const parsed = JSON.parse(output);
      const row = parsed.results?.[0];
      output = row?.output ?? output;
      modelUsed = row?.model_used ?? null;
      fallback = row?.fallback ?? null;
    } catch {
      /* keep stdout as output */
    }
  }

  return {
    ok: exitCode === 0 && output.length > 0,
    output,
    modelUsed,
    exitCode,
    stderr: (result.stderr || "").trim(),
    durationMs,
    fallback,
  };
}