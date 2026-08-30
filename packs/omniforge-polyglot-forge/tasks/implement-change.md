---
name: implement-change
type: implementation
duration_estimate: 15-60 min
# agent: resolvido em runtime pelo language_routing do squad.yaml
---

# Task: Implementar mudanca com verificacao

## Passos
1. Teste que falha primeiro, reproduzindo o comportamento desejado.
2. Rode o teste e confirme que falha pelo motivo certo.
3. Implementacao minima.
4. Rode o gate deterministico completo do agente da linguagem.
5. Rode a suite inteira, nao apenas o teste novo, como guarda de regressao.

## Saida
Diff, saida do gate e confirmacao de que a suite inteira passou.
