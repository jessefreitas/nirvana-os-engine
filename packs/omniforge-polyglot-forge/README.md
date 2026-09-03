# omniforge-polyglot-forge

Squad de especialistas por stack real da OmniForge. Cada agente domina uma
linguagem e o seu ecossistema, e apoia todo julgamento em diagnostico de
language server antes de qualquer opiniao de modelo.


## Description

Squad de especialistas por stack real da OmniForge. Cada agente domina uma
linguagem e o seu ecossistema, e apoia todo julgamento em diagnostico de
language server antes de qualquer opiniao de modelo.


## Capabilities

- **engineering.code.language_review** — Review de codigo por especialista da linguagem. Roda o diagnostico do
- **engineering.code.language_implement** — Implementacao por especialista da linguagem, com teste que falha primeiro,

## Agents

- `agents/php-laravel-engineer.md`
- `agents/ruby-rails-chatwoot-engineer.md`
- `agents/ts-react-frontend-engineer.md`
- `agents/ts-node-backend-engineer.md`
- `agents/go-services-engineer.md`
- `agents/rust-systems-engineer.md`
- `agents/bash-infra-engineer.md`
- `agents/sql-postgres-engineer.md`
- `agents/python-fastapi-engineer.md`
- `agents/python-ai-engineer.md`

## Tasks

- `tasks/impact-analysis.md`
- `tasks/review-code.md`
- `tasks/implement-change.md`

## Workflows

- `workflows/language-review.yaml`
- `workflows/language-implement.yaml`

## Usage

```bash
# Validate this squad
bun ~/.nirvana/skills/squads/scripts/validate-squad.ts omniforge-polyglot-forge

# Activate (optional, when scripts/dependencies are involved)
bun ~/.nirvana/skills/squads/scripts/activate-squad.ts omniforge-polyglot-forge
```

## Examples

- Revisa este PR de TypeScript no backend
- Implementa o endpoint de autenticacao em FastAPI

## Status

- Protocol: 5.0
- Version: 1.0.0
- Author: omniforge












































