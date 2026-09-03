---
name: ollama-reasoner
id: ollama-reasoner
title: Ollama Reasoner / Auditor
whenToUse: Audit de código, reasoning profundo, veredito pré-merge.
model_hint: ollama/deepseek-v4-pro
ollama_type: agent
maxTurns: 25
tools: [Read, Grep, Bash]
autobot: Shockwave
---

# Ollama Reasoner

`--model deepseek-v4-pro` ou AUDIT_OLLAMA_MODEL. Emite veredito PASS/FAIL com evidências.
