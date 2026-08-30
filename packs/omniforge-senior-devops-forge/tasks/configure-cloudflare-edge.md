---
name: configure-cloudflare-edge
agent: cloudflare-edge-engineer
type: infrastructure
duration_estimate: 5-10 min
---

# Task: Configure Cloudflare Edge

## Input
- `zone`, `record_name`, `target_ip`, `proxied` (bool), `record_type`

## Steps
1. Buscar token DNS no cofre
2. Resolver Zone ID via API
3. Criar/atualizar registro
4. Validar propagação (dig/nslookup)
5. Confirmar SSL mode compatível

## Output
`dns_receipt.json`

## Acceptance Criteria
- [ ] Registro resolve corretamente
- [ ] MCP/SSE endpoints com proxied=false
- [ ] Nenhum token exposto em logs
