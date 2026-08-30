---
name: provision-proxmox-vm
agent: proxmox-infra-engineer
type: infrastructure
duration_estimate: 15-30 min
---

# Task: Provision Proxmox VM

## Input
- `vm_name`, `cpu`, `ram_gb`, `disk_gb`, `network`, `purpose`

## Steps
1. Selecionar template e node Proxmox
2. Clone + cloud-init (SSH key, hostname, IP estático ou DHCP reservado)
3. Instalar Docker + Portainer agent
4. Configurar backup job
5. Registrar no cofre (não em chat)

## Output
`vm_spec.json`

## Acceptance Criteria
- [ ] VM acessível via SSH probe
- [ ] Docker daemon running
- [ ] Backup job ativo
