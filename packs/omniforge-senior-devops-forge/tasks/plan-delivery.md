---
name: plan-delivery
agent: forge-tech-lead
type: planning
duration_estimate: 5-10 min
---

# Task: Plan Delivery

## Input
- Intent aceito no repo alvo: `python3 scripts/intent_home.py resolve --for-build`
- `brief` só como fallback se o repo ainda não tiver `intent/` (legado)
- `acceptance_criteria` (opcional)

## Steps
1. No repo alvo, rodar `python3 scripts/intent_home.py resolve --for-build`.
   Se exit != 0, **halt** — não planejar a partir do brief da conversa.
2. Decompor o intent aceito (não o brief) em épicos: código, testes, deploy, DNS
3. Mapear agentes e skills OmniForge por épico
4. Definir trace_id e output paths em `.nirvana/outputs/<trace>/`
5. Escrever `plan.json` com DAG de steps, gates e o path do intent

## Output
`plan.json` em output/ (campo `intent_path` obrigatório)

## Acceptance Criteria
- [ ] `intent_path` aponta para um intent `accepted` validado
- [ ] Cada step tem agente e task atribuídos
- [ ] Gates definidos entre implementação e deploy
- [ ] trace_id UUID presente
