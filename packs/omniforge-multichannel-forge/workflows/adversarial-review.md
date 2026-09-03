---
name: adversarial-review
description: "Submete um resultado ao contraditorio de um provedor independente"
version: "1.0.0"
steps:
  - id: review
    agent: grok-adversary
    task: adversarial-review
    creates: [adversarial-verdict]
  - id: arbitrate
    agent: channel-maestro
    task: verify-channel-output
    requires: [review]
    creates: [arbitration]
    on_failure: abort
success_indicators:
  - "O revisor pertence a provedor diferente do autor do artefato"
  - "O veredito e SUSTENTA ou DERRUBA"
  - "A secao do que nao foi verificado existe e nao esta vazia"
---

## review

Tenta derrubar o resultado com evidencia, num provedor que nao participou da
producao. Concordancia sem tentativa de refutacao nao conta como revisao: o
parecer precisa dizer o que examinou e o que nao conseguiu checar.

## arbitrate

Confronta o veredito com a execucao real do teste. DERRUBA com evidencia
reproduzivel manda a tarefa de volta para a cascata; DERRUBA sem evidencia
reproduzivel e registrado como opiniao e nao bloqueia.
