---
name: review-code
type: qa
duration_estimate: 5-15 min
# agent: resolvido em runtime pelo language_routing do squad.yaml
---

# Task: Review de codigo por especialista

## Entrada
- diff ou lista de arquivos alterados
- linguagem detectada pela extensao dominante do diff

## Passos
1. Detecte a linguagem e selecione o agente correspondente.
2. Ative o projeto no Serena com activate_project apontando para a raiz do repo.
3. Para cada arquivo do diff, rode get_diagnostics_for_file.
4. Rode o gate deterministico declarado no agente da linguagem.
5. Se houver mudanca de assinatura publica, execute a tarefa de raio de impacto.
6. Envie ao modelo apenas o que sobrou apos os passos 3 e 4.

## Saida
Duas listas separadas: confirmados por ferramenta, com o comando que confirmou; e
hipoteses, com o que falta para confirmar. Nunca misture.
