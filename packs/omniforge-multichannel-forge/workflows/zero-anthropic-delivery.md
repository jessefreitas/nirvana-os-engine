---
name: zero-anthropic-delivery
description: "Entrega um lote de tarefas de codigo sem consumir quota Anthropic nem Ollama"
version: "1.0.0"
steps:
  - id: split
    agent: codex-luna-scout
    task: select-channel
    creates: [batch-plan]
  - id: swarm
    agent: gemini-flash-swarm
    task: implement-via-channel
    requires: [split]
    creates: [swarm-batch]
    on_failure: continue
  - id: patch
    agent: codex-spark-fixer
    task: implement-via-channel
    requires: [swarm]
    creates: [spark-fix]
    on_failure: continue
  - id: receipt
    agent: channel-maestro
    task: verify-channel-output
    requires: [patch]
    creates: [verify-receipt]
    on_failure: abort
success_indicators:
  - "Nenhuma etapa consumiu quota Anthropic ou Ollama Cloud"
  - "Cada item do lote tem verify proprio no recibo"
  - "Item vermelho aparece como vermelho no recibo final"
---

## split

Quebra o lote em unidades independentes e verificaveis, uma por invocacao.
Dependencia entre itens vira ordem, nao paralelismo: itens dependentes rodando
juntos produzem estado pela metade.

## swarm

Roda o lote na cota Google AI Pro. O ponto do passo e cobertura de volume sem
tocar Anthropic nem Ollama — os dois provedores que ja cairam no mesmo dia.

## patch

Recolhe os itens que falharam por pouco e cabem em poucas linhas com alvo
nomeado. O que exigir investigacao nao e reparado aqui: volta para a cascata.

## receipt

Consolida o lote num recibo unico. Um item vermelho mantem o lote vermelho —
media de sucesso esconde exatamente o item que vai quebrar em producao.
