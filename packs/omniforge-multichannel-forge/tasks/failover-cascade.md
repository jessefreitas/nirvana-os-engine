---
name: failover-cascade
description: "Escala a tarefa pela cascata de canais quando o canal corrente falha, injetando o erro."
---

# Failover Cascade

## Input
Registro da falha anterior com o erro literal, e a decisao de canal original.

## Steps
1. Classificar a falha: erro de codigo, indisponibilidade do provedor, limite de
   concorrencia ou modelo aposentado. Limite de concorrencia nao e fim de cota e
   nao queima o canal.
2. Modelo aposentado ou provedor fora: trocar de PROVEDOR, nao apenas de modelo.
3. Erro de codigo: manter o provedor e subir uma faixa de capacidade, colando o
   erro literal no prompt.
4. Parar na terceira tentativa e reportar, em vez de seguir escalando.

## Output
`$SQUAD_RUN_DIR/failover-log.md` com a cadeia tentada, a classificacao de cada
falha e o resultado final.

## Acceptance Criteria
- Cada tentativa registra canal, classificacao da falha e erro literal.
- Nenhuma tentativa repete prompt sem o erro anterior injetado.
- No maximo tres tentativas no total.
