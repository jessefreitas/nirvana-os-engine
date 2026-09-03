---
name: code-generate
steps:
  - id: gen
    agent: ollama-coder
    task: generate-code
    meta:
      phase: implementation
  - id: audit
    agent: ollama-reasoner
    task: audit-output
    requires:
      - gen
    meta:
      phase: verification
extensions:
  id: code-generate
  type: pipeline
  title: Ollama Code Generate
---
