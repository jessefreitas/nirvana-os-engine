---
name: implement-via-channel
description: "Executa a mudanca de codigo pelo canal escolhido, sempre com comando de verificacao."
---

# Implement Via Channel

## Input
Decisao de canal, brief da mudanca e o comando de teste do projeto.

## Steps
1. Localizar o arquivo alvo e confirmar o comando de teste. Sem comando de
   teste, parar e reportar que nao ha como provar o resultado.
2. Invocar o harness de codigo na camada do canal escolhido, com verificacao.
3. Ler a saida da verificacao — nunca o codigo de retorno do CLI.
4. Falhou: registrar o erro exato e devolver para escalonamento, sem
   reprocessar com o mesmo prompt.

## Output
`$SQUAD_RUN_DIR/implement-report.md` com arquivos alterados, comando de
verificacao, saida real e canal usado.

## Acceptance Criteria
- O relatorio contem a saida literal do comando de verificacao.
- Cada arquivo listado como alterado existe em disco com a alteracao aplicada.
- Nenhum segredo, chave ou credencial aparece no relatorio.
