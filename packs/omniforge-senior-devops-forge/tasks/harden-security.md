---
name: harden-security
agent: security-sre
type: security
duration_estimate: 10-20 min
---

# Task: Harden Security

## Input
- `target` (repo|stack|endpoint)
- `scope` (read-only audit | pre-deploy check)

## Steps
1. Gitleaks + Semgrep no repositório
2. Pentest em camadas (skill pentest-layers) — escopo interno
3. Validar política credenciais (nenhuma rotação sem autorização)
4. Headers Traefik e TLS config review
5. Documentar findings por severidade

## Output
`security_report.md`

## Acceptance Criteria
- [ ] Zero secrets no working tree
- [ ] Findings críticos bloqueiam deploy
- [ ] Remediação acionável por item
