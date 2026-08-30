---
name: impact-analysis
type: qa
duration_estimate: 3-10 min
# agent: resolvido em runtime pelo language_routing do squad.yaml
---

# Task: Raio de impacto

## Quando
Toda vez que o diff altera assinatura de funcao, metodo, rota ou schema publico.

## Passos
1. find_symbol no simbolo alterado para obter a posicao exata.
2. find_referencing_symbols para listar os chamadores reais.
3. Verifique cada chamador contra a assinatura nova.
4. Se algum chamador esta fora do diff, isso e bloqueio: a mudanca quebra
   codigo que o autor nao tocou.

## Saida
Lista de chamadores com caminho e linha, marcando quais estao fora do diff.
