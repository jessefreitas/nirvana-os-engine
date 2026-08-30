---
name: optimize-performance
agent: performance-hunter
type: optimization
duration_estimate: 15-45 min
---

# Task: Optimize Performance

## Input
- `target` (api|frontend|db|sidekiq|docker)
- `baseline_metrics` (opcional)
- `slo_target` (opcional, ex: p95 < 200ms)

## Steps
1. Medir baseline real (não estimar)
2. Identificar top-3 gargalos com evidência
3. Aplicar fixes mínimos (skill code-excellence Fase 6)
4. Medir pós-fix e calcular delta %

## Output
`performance_report.md`

## Acceptance Criteria
- [ ] Baseline e pós-fix com números
- [ ] SLO atingido OU plano de próximos passos
- [ ] Nenhuma otimização prematura sem medição
