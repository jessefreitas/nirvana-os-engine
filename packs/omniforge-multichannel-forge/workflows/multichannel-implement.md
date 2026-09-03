---
name: multichannel-implement
description: "Escolhe o canal agentic, implementa a mudanca no repo e prova por execucao real"
version: "1.0.0"
steps:
  - id: select
    agent: channel-maestro
    task: select-channel
    creates: [channel-decision]
  - id: scout
    agent: codex-luna-scout
    task: select-channel
    requires: [select]
    creates: [scout-report]
  - id: implement
    agent: cursor-first-hand
    task: implement-via-channel
    requires: [scout]
    creates: [implement-report]
    on_failure: continue
  - id: verify
    agent: gemini-pro-analyst
    task: verify-channel-output
    requires: [implement]
    creates: [verify-receipt]
    on_failure: abort
success_indicators:
  - "channel-decision.md nomeia um canal primario e um fallback de outro provedor"
  - "verify-receipt.md contem a saida literal do comando de teste"
  - "O veredito do recibo e APROVADO"
---

## select

Le o brief e o repo alvo e decide a faixa antes de qualquer leitura de codigo
cara. A saida e uma decisao curta, nao uma analise: canal primario, fallback de
provedor diferente e a cota que sera consumida.

## scout

Localiza o alvo barato antes de acionar canal caro: arquivo e linha, chamadores
do simbolo e qual comando de teste cobre a area. Se nao houver teste na area, e
aqui que isso aparece — e o passo seguinte muda de natureza.

## implement

Aplica a mudanca pelo canal decidido, sempre com o comando de verificacao junto.
Falha aqui nao aborta o fluxo: ela vira entrada do passo de verificacao, que
decide entre reprovar e escalar. O erro literal e o produto util da falha.

## verify

Reexecuta o teste de forma independente de quem implementou e confere o diff
contra o escopo. Aprova apenas com a saida do comando colada no recibo; caso
contrario reprova nomeando o erro e o canal sugerido para o escalonamento.
