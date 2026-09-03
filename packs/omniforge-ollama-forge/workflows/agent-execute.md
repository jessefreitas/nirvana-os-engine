---
name: agent-execute
steps:
  - id: plan
    agent: ollama-agent
    task: agent-plan
    meta:
      phase: planning
extensions:
  id: agent-execute
  type: pipeline
  title: Ollama Agent Execute
---
