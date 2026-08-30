---
name: deploy-gitops-stack
agent: portainer-stack-architect
type: deployment
duration_estimate: 10-30 min
---

# Task: Deploy GitOps Stack

## Input
- `stack_compose.yml` ou código pronto para containerizar
- `domain`, `portainer_target`, `cloudflare_zone`

## Steps
1. Validar compose: healthcheck, labels Traefik, volumes external
2. Auth Portainer API via cofre (`credential.portainer.*`)
3. Deploy stack (Full control) — skill `docker-site-portainer`
4. Delegar DNS ao cloudflare-edge-engineer
5. Verificar HTTPS + `/health`

## Output
`deploy_receipt.json`

## Acceptance Criteria
- [ ] Stack status running, replicas matched
- [ ] SSL válido
- [ ] Health endpoint 200
