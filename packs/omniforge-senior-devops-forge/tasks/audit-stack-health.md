---
name: audit-stack-health
agent: stack-health-sentinel
type: observability
duration_estimate: 5-10 min
---

# Task: Audit Stack Health

## Input
- `ssh_alias`, `ssh_port` (default 60022)
- `public_endpoints[]` (opcional)

## Steps
1. SSH probe: `ssh -o BatchMode=yes -o ConnectTimeout=8 <alias> 'printf ssh_read_ok'`
2. Invocar skill `stack-health-audit` — pipeline 9 camadas
3. Classificar achados CRÍTICO/AVISO/OK
4. Priorizar recomendações

## Output
`health_matrix.md`

## Acceptance Criteria
- [ ] SSH probe executado (evidência registrada)
- [ ] 9 camadas reportadas
- [ ] Zero modificações em produção
