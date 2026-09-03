---
name: channel-failover
description: "Escala a tarefa por provedores diferentes quando o canal corrente falha"
version: "1.0.0"
steps:
  - id: classify
    agent: channel-maestro
    task: failover-cascade
    creates: [failover-plan]
  - id: retry
    agent: codex-sol-architect
    task: implement-via-channel
    requires: [classify]
    creates: [retry-report]
    on_failure: continue
  - id: reserve
    agent: agy-claude-reserve
    task: implement-via-channel
    requires: [retry]
    creates: [reserve-run]
    on_failure: abort
success_indicators:
  - "failover-log.md classifica cada falha e nao repete prompt sem o erro injetado"
  - "A cadeia para na terceira tentativa"
  - "O canal final pertence a provedor diferente do que falhou primeiro"
---

## classify

Distingue os quatro tipos de falha antes de tentar de novo. Limite de
concorrencia nao e fim de cota: tratar os dois igual queima um canal saudavel
por dias. Modelo aposentado exige troca de provedor, nao de modelo.

## retry

Sobe uma faixa de capacidade mantendo a disciplina de injetar o erro literal no
prompt. Repetir o mesmo prompt num modelo maior e apostar, nao escalar.

## reserve

Ultimo degrau, so com falha registrada nos anteriores. Roda o perfil Claude pela
cota de outro provedor e registra qual cota foi consumida, para que o custo do
escalonamento fique visivel no recibo.
