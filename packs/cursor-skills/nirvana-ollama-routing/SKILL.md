---
name: nirvana-ollama-routing
description: >-
  Roteia workers Nirvana para Ollama Cloud via claude-ollama (models.env cascatas).
  Maestro fica em Claude; implementação/audit em kimi-k2.7-code, glm-5.3, deepseek.
  Use quando pedir dispatch Ollama, economizar quota Anthropic, ou configurar
  LLM_CASCADE com ollama. Triggers: "usa ollama", "dispatch ollama", "worker ollama",
  "cascade code ollama", "nirvana ollama".
---

# Nirvana Ollama Routing

## Split maestro / workers

| Camada | Runtime | Modelo |
|--------|---------|--------|
| Harness (roteamento) | Claude/Cursor | Opus/Sonnet |
| Código | `ollama` + CASCADE_CODE | kimi-k2.7-code |
| Agentic | `ollama` + CASCADE_AGENT | kimi-k2.6 |
| Texto | `ollama` + CASCADE_TEXT | glm-5.3 |
| Visão/OCR | `ollama` + CASCADE_VISION | qwen3.5:397b |
| Audit reason | `ollama` + AUDIT | deepseek-v4-pro |

## Config projeto (.env)

```bash
LLM_CASCADE=claude-code:opus,ollama:kimi-k2.7-code,ollama:glm-5.3
NIRVANA_OLLAMA_TYPE=code
NIRVANA_WORKER_RUNTIME=ollama
```

## Dispatch manual

```bash
python3 ~/.claude/hooks/multi_agent_dispatch.py --prompt "..." --type code --no-audit
nrv dispatch omniforge-ollama-forge "gerar módulo X" --runtime=ollama
```

## Invocar squad

```text
Use o Nirvana-OS: despache omniforge-ollama-forge para [tarefa de código/texto/visão]
```

## Proibido

- `glm-5.3-flash` para tool-use agentic (bug documentado em models.env)
- Credenciais Ollama em squad.yaml — só cofre `credential.api_key.ollama_cloud`

Fonte: `~/.config/claude-ollama/models.env`
