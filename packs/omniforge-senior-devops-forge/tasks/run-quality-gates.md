---
name: run-quality-gates
agent: zero-bug-qa-architect
type: verification
duration_estimate: 5-15 min
---

# Task: Run Quality Gates

## Input
- Repositório com mudanças implementadas

## Steps
1. Invocar `omniforge-quality-gates` → `run-all-gates.sh`
2. Se gate falhar: reportar blocker com arquivo:linha
3. Invocar `superpowers:systematic-debugging` se bug encontrado
4. Emitir `qa_verdict.json`

## Output
`qa_verdict.json` com status por gate

## Acceptance Criteria
- [ ] 7/7 gates passam OU blockers documentados
- [ ] Gitleaks limpo
- [ ] Semgrep sem findings críticos
