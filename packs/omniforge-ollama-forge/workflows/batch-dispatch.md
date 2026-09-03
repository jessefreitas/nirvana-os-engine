---
name: batch-dispatch
steps:
  - id: batch
    agent: ollama-maestro
    task: batch-dispatch
    meta:
      phase: implementation
extensions:
  id: batch-dispatch
  type: parallel
  title: Ollama Batch Dispatch
---
