# OmniForge Senior DevOps Forge

Squad sênior full-stack do ecossistema OmniForge — bug-zero, performance, GitOps, Proxmox, Portainer, Cloudflare.

## Time (10 agentes)

| Agente | Foco | Skills mapeadas |
|--------|------|-----------------|
| **forge-tech-lead** | Maestro interno | omniforge-dev-flow, omniforge-agent-orchestrator |
| **zero-bug-qa-architect** | 7 gates + TDD | omniforge-quality-gates, systematic-debugging |
| **performance-hunter** | Profiling + SLO | code-excellence, omniforge-perf-analyzer |
| **gitops-platform-engineer** | Forgejo + CI | forgejo-api-client, worktree-dev-flow |
| **proxmox-infra-engineer** | VMs Proxmox | docker-ops, omniforge-system-analysis |
| **portainer-stack-architect** | Docker/Swarm/Traefik | portainer-stack-full-control, docker-site-portainer |
| **cloudflare-edge-engineer** | DNS + edge | docker-ops (regras MCP/SSE) |
| **fullstack-senior-dev** | Laravel/Node/React | code-excellence, backend-dev, laravel-portainer-deploy |
| **stack-health-sentinel** | Auditoria 9 camadas | stack-health-audit, sidekiq-swarm-healthcheck |
| **security-sre** | OWASP + credenciais | pentest-layers, credentials-canonical |

## 8 Capabilities

| ID | Trigger exemplo |
|----|-----------------|
| `engineering.feature.zero_bug_delivery` | "Implementar API com deploy Portainer" |
| `devops.stack.gitops_deploy` | "Deploy stack no Portainer com DNS Cloudflare" |
| `infrastructure.proxmox.provision_vm` | "Criar VM Proxmox para novo serviço" |
| `infrastructure.cloudflare.edge_configure` | "Apontar DNS para novo IP" |
| `quality.code.full_audit` | "Rodar quality gates antes do merge" |
| `engineering.performance.optimize` | "API lenta — otimizar performance" |
| `observability.stack.health_audit` | "Auditar saúde do cluster" |
| `security.infra.harden_stack` | "Hardening antes de produção" |

## Como invocar

No Cursor/Claude Code:

```text
Use o Nirvana-OS: despache omniforge-senior-devops-forge para [seu brief]
```

Ou via CLI:

```bash
nrv find "deploy stack portainer cloudflare"
nrv dispatch omniforge-senior-devops-forge "Auditar saúde do OmniChat produção"
```

Prefixo slash: `*osf deliver`, `*osf deploy`, `*osf audit`, `*osf health`, `*osf perf`, `*osf secure`, `*osf vm`

## Validar

```bash
bun ~/.nirvana/skills/squads/scripts/validate-squad.ts omniforge-senior-devops-forge
nrv index
nrv list-squads
```
