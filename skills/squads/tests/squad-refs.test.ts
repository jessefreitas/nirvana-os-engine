// squad-refs.test.ts — referências quebradas têm de REPROVAR o squad.
//
// Contexto (defeito D3): um squad cujo `capabilities[].invoke.ref` aponta para um
// workflow inexistente passava com `valid: true` — o ref quebrado virava apenas
// warning, e `result.valid` só olhava `errors`. Um squad assim é irrotável: o
// harness despacharia para um arquivo que não existe. Falso verde é pior que
// não ter validador, porque o operador para de olhar.
//
// Roda com: bun test skills/squads/tests
import { describe, expect, test, beforeEach, afterEach } from "bun:test";
import { mkdtempSync, writeFileSync, mkdirSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";

import { validateAll } from "../lib/capability-validator.js";
import { collectFindings } from "../lib/squad-doctor.ts";

interface Finding {
  code: string;
  severity: string;
}

let dir = "";

/**
 * Escreve um squad v5 mínimo e válido no diretório temporário corrente.
 * `extra` sobrescreve/estende campos do manifesto (aplicado por spread).
 * `files` sobrescreve/cria arquivos adicionais após os arquivos-base.
 */
function writeSquad(extra: Record<string, unknown> = {}, files: Record<string, string> = {}) {
  for (const sub of ["agents", "tasks", "workflows"]) {
    mkdirSync(join(dir, sub), { recursive: true });
  }

  writeFileSync(join(dir, "agents", "reviewer.md"), "# reviewer\n", "utf8");
  writeFileSync(join(dir, "tasks", "review.md"), "# review\n", "utf8");
  writeFileSync(
    join(dir, "workflows", "review.yaml"),
    "name: review\nsteps:\n  - task: review.md\n",
    "utf8",
  );

  for (const [rel, body] of Object.entries(files)) {
    const target = join(dir, rel);
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, body, "utf8");
  }

  const manifest = {
    name: "test-squad",
    version: "1.0.0",
    protocol: "5.0",
    description: "squad de teste para validação de referências",
    components: { agents: ["reviewer.md"], tasks: ["review.md"], workflows: ["review.yaml"] },
    capabilities: [
      {
        id: "engineering.code.review",
        description: "revisa código em qualquer linguagem suportada",
        domains: ["code_review"],
        invoke: { type: "workflow", ref: "workflows/review.yaml" },
        examples: ["revisar este diff", "faz code review disso"],
      },
    ],
    ...extra,
  };
  // JSON é YAML válido (YAML 1.2): o manifesto é legível tanto por parser YAML
  // quanto por JSON, então o teste não depende de como o validador carrega.
  writeFileSync(join(dir, "squad.yaml"), JSON.stringify(manifest, null, 2), "utf8");
  return manifest;
}

beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), "squad-refs-"));
});

afterEach(() => {
  if (dir) rmSync(dir, { recursive: true, force: true });
});

describe("capability-validator: referências quebradas reprovam", () => {
  test("baseline — squad íntegro é válido", () => {
    writeSquad();
    const r = validateAll(dir);
    expect(r.errors).toEqual([]);
    expect(r.valid).toBe(true);
  });

  test("invoke.ref de workflow inexistente REPROVA (não é só warning)", () => {
    writeSquad({
      capabilities: [
        {
          id: "engineering.code.review",
          description: "revisa código em qualquer linguagem suportada",
          domains: ["code_review"],
          invoke: { type: "workflow", ref: "workflows/nao-existe.yaml" },
          examples: ["revisar este diff", "faz code review disso"],
        },
      ],
    });
    const r = validateAll(dir);
    expect(r.valid).toBe(false);
    expect(r.errors.join("\n")).toContain("nao-existe.yaml");
  });

  test("invoke.type agent com ref inexistente também REPROVA", () => {
    // O validador isentava `type: agent` da checagem por inteiro, então um
    // agente fantasma nunca era detectado.
    writeSquad({
      capabilities: [
        {
          id: "engineering.code.review",
          description: "revisa código em qualquer linguagem suportada",
          domains: ["code_review"],
          invoke: { type: "agent", ref: "agents/fantasma.md" },
          examples: ["revisar este diff", "faz code review disso"],
        },
      ],
    });
    const r = validateAll(dir);
    expect(r.valid).toBe(false);
    expect(r.errors.join("\n")).toContain("fantasma.md");
  });

  test("step de workflow apontando para task inexistente REPROVA", () => {
    writeSquad(
      {},
      { "workflows/review.yaml": "name: review\nsteps:\n  - task: tasks/sumiu.md\n" },
    );
    const r = validateAll(dir);
    expect(r.valid).toBe(false);
    expect(r.errors.join("\n")).toContain("sumiu.md");
  });
});

describe("squad-doctor: não dá atestado de saúde sobre referência quebrada", () => {
  test("fix-squad reporta finding de erro quando invoke.ref não resolve", () => {
    writeSquad({
      capabilities: [
        {
          id: "engineering.code.review",
          description: "revisa código em qualquer linguagem suportada",
          domains: ["code_review"],
          invoke: { type: "workflow", ref: "workflows/nao-existe.yaml" },
          examples: ["revisar este diff", "faz code review disso"],
        },
      ],
    });
    const findings = collectFindings(dir) as Finding[];
    const broken = findings.filter((f) => f.code === "broken-reference");
    expect(broken.length).toBeGreaterThan(0);
    expect(broken[0].severity).toBe("error");
  });

  test("squad íntegro não produz finding de referência", () => {
    writeSquad();
    const findings = collectFindings(dir) as Finding[];
    expect(findings.filter((f) => f.code === "broken-reference")).toEqual([]);
  });
});