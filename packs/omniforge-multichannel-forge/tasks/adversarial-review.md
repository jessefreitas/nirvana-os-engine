---
name: adversarial-review
description: "Contraditorio independente sobre um resultado ja produzido, em provedor diferente."
---

# Adversarial Review

## Input
Artefato sob revisao, diff correspondente e o canal que o produziu.

## Steps
1. Ler o artefato e o codigo antes de opinar.
2. Tentar derrubar o resultado com evidencia: teste que nao cobre, caso de borda,
   chamador esquecido, suposicao nao verificada.
3. Separar o parecer em confirmado por leitura, refutado com evidencia e nao
   verificavel.
4. Emitir veredito com a razao em uma linha.

## Output
`$SQUAD_RUN_DIR/adversarial-verdict.md`.

## Acceptance Criteria
- O revisor pertence a provedor diferente de quem produziu o artefato.
- As tres secoes existem, inclusive a do que nao foi verificado.
- O veredito e SUSTENTA ou DERRUBA, sem meio-termo.
