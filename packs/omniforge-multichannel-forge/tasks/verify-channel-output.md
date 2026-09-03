---
name: verify-channel-output
description: "Confirma por execucao real que o resultado do canal fecha, e emite o recibo."
---

# Verify Channel Output

## Input
Relatorio de implementacao e o comando de teste do projeto.

## Steps
1. Reexecutar o comando de teste num agente que NAO implementou a mudanca. Quem
   escreve nao audita: autor emitindo o proprio parecer invalida a verificacao.
2. Conferir o diff contra o escopo pedido: arquivo fora do escopo e defeito.
3. Rodar a varredura de segredos do projeto, quando existir.
4. Montar o recibo com o estado real de cada item.

## Output
`$SQUAD_RUN_DIR/verify-receipt.md` com comando, saida, arquivos no escopo e
veredito.

## Acceptance Criteria
- A saida do teste esta colada no recibo, nao parafraseada.
- O veredito e binario: APROVADO ou REPROVADO.
- REPROVADO nomeia o erro exato e o canal sugerido para o escalonamento.
