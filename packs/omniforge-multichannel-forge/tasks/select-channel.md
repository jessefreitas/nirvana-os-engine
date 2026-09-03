---
name: select-channel
description: "Classifica o brief numa faixa de dificuldade e escolhe o canal agentic e o fallback."
---

# Select Channel

## Input
Brief da tarefa, caminho do repo alvo e, quando houver, o registro de falha de
um canal anterior.

## Steps
1. Classificar a faixa: micro-edit, rotina, dificil, analise ou desempate.
2. Ler os aliases realmente declarados no arquivo de modelos e a cascata de
   harness vigente. Canal sem alias declarado nao existe para esta decisao.
3. Mapear faixa para o agente da squad e nomear um fallback de OUTRO provedor.
4. Registrar qual cota sera consumida: Anthropic, Ollama Cloud, ChatGPT Plus,
   Google AI Pro, Cursor ou xAI.

## Output
`$SQUAD_RUN_DIR/channel-decision.md` com faixa, canal, fallback, cota e
justificativa em uma linha.

## Acceptance Criteria
- O arquivo existe e nomeia exatamente um canal primario e um fallback.
- O fallback pertence a um provedor de cota diferente do primario.
- Todo canal citado corresponde a um alias declarado no arquivo de modelos.
