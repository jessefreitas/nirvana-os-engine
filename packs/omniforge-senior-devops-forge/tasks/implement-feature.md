---
name: implement-feature
agent: fullstack-senior-dev
type: implementation
duration_estimate: 15-60 min
---

# Task: Implement Feature

## Input
- `plan.json` do forge-tech-lead (deve carregar `intent_path`)
- Intent aceito no repo alvo — não implementar só com brief de chat

## Steps
1. Invocar skill `code-excellence` para calibrar profundidade
2. TDD: testes → implementação → refactor
3. Migrations, env example (sem secrets)
4. Self-verify: linter + testes locais

## Output
Código + testes no repositório alvo

## Acceptance Criteria
- [ ] Testes passam localmente
- [ ] Diff mínimo e focado
- [ ] Nenhum secret no diff
