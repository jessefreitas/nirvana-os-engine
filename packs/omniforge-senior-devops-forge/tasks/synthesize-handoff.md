---
name: synthesize-handoff
agent: forge-tech-lead
type: handoff
duration_estimate: 3-5 min
---

# Task: Synthesize Handoff

## Input
- Artefatos de todos os steps anteriores
- `trace_id`

## Steps
1. Consolidar `HANDOFF.json` com paths, verdicts, receipts
2. Emitir recibo operacional OmniForge (Git, Forgejo, PR, produção)
3. Registrar audit: `gate_passed` + `delivered`

## Output
`HANDOFF.json` + `RECIBO.md`

## Acceptance Criteria
- [ ] Todos os gates referenciados com status
- [ ] Recibo com linhas verificáveis (SHA, stack, DNS)
- [ ] Audit chain completa no harness log
