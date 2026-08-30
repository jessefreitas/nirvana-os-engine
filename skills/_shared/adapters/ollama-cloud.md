# Adapter · Ollama Cloud (claude-ollama stack)

> Runtime adapter para dispatch via `multi_agent_dispatch.py` + `models.env`.
> Fonte única: `~/.config/claude-ollama/models.env` (CASCADE_*, ALIAS_*).

## Metadata

| Campo | Valor |
|---|---|
| `runtime` | `ollama` |
| `config_paths` | `~/.config/claude-ollama/models.env`, `~/.config/claude-ollama/keys.env` |
| `dispatch_script` | `~/.claude/hooks/multi_agent_dispatch.py` |
| `proxy` | `claude-ollama` → `http://127.0.0.1:11439` (Anthropic-compat) |

## Cascatas (models.env)

| Env | Uso |
|-----|-----|
| `CASCADE_CODE` | kimi-k2.7-code → glm-5.3 → minimax-m3 → … |
| `CASCADE_AGENT` | kimi-k2.6 → glm-5.3 → minimax-m3 → … |
| `CASCADE_TEXT` | glm-5.3 → glm-5.1 → nemotron-nano → … |
| `CASCADE_VISION` | qwen3.5:397b → minimax-m3 → gemma4:31b |
| `AUDIT_OLLAMA_MODEL` | deepseek-v4-pro |

## Nirvana integration

```bash
# project .env
LLM_CASCADE=claude-code:opus,ollama:kimi-k2.7-code,ollama:glm-5.3
NIRVANA_OLLAMA_TYPE=code   # code | agent | text | vision
```

Harness: `runHeadless({ runtime: "ollama", model: "kimi-k2.7-code", ... })`
→ `skills/harness/lib/ollama-dispatch.ts` → `multi_agent_dispatch.py`

## Regras

- **NÃO** usar `glm-5.3-flash` para tool-use agentic (bug tool-calling documentado).
- Maestro (harness routing) → Claude/Cursor; workers → Ollama.
- Fallback automático: Ollama → Groq → Haiku (no dispatch.py).
- Credenciais: `credential.api_key.ollama_cloud` no cofre — nunca em squad.yaml.

## Invoke types

| Task type | CASCADE | Squad agent |
|-----------|---------|-------------|
| `code` | CASCADE_CODE | ollama-coder |
| `agent` | CASCADE_AGENT | ollama-agent |
| `text` | CASCADE_TEXT | ollama-scribe |
| `vision` | CASCADE_VISION | ollama-vision |
| audit/reason | AUDIT_OLLAMA_MODEL | ollama-reasoner |
