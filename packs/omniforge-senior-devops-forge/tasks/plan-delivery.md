---
name: plan-delivery
agent: forge-tech-lead
type: planning
duration_estimate: 5-10 min
---

# Task: Plan Delivery

## Input
- `brief` (verbatim do usuário)
- `acceptance_criteria` (opcional)

## Steps
1. Decompor brief em épicos: código, testes, deploy, DNS
2. Mapear agentes e skills OmniForge por épico
3. Definir trace_id e output paths em `.nirvana/outputs/<trace>/`
4. Escrever `plan.json` com DAG de steps e gates

## Output
`plan.json` em output/

## Acceptance Criteria
- [ ] Cada step tem agente e task atribuídos
- [ ] Gates definidos entre implementação e deploy
- [ ] trace_id UUID presente
