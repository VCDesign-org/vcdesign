# VCDesign specification v2 (archive)

> **Archive.** This is specification v2, as it stood before VCDesign returned to the [five design principles](https://vcdesign.org/en/). It is kept for reference and is no longer developed. The same content is fixed at the tag [`spec-v2`](https://github.com/VCDesign-org/vcdesign/tree/spec-v2). Why the specification was let go is told in the [lineage](https://vcdesign.org/en/lineage/).

Explanations of each part are on the site: [the specification explained (v2)](https://vcdesign.org/en/v2/).

VCDesign (Value Continuity Design) implements
[Value Continuity](https://github.com/value-continuity/value-continuity) on the side of
**judgment and responsibility**.

Value Continuity is *keeping the ability to create the next value, even through change and failure*.
Its central principle, the **Value Asymmetry Principle**, is: *make upside propagable; do not let downside propagate.*
Those definitions live in the canonical repository and are not redefined here.
VCDesign specifies who decides, on what basis, with which of the six decisions, and who keeps holding what remains.

These specifications are an **executable design language** for humans and automation:
design assistance, judgment support, and code generation.
Implementation must not begin unless the locus of judgment and the attribution of responsibility are explainable
(**Implementation Boundary Predefinition**).

## The three central files of specification v2

Specification v2 centres on these three files:

- core/core.yaml
- core/policies.yaml
- core/metrics.yaml

`core/axioms.yaml` (A1–A5) is the starting point of conformance. Schemas define the records;
the boundary pattern implements the core; the catalog is a collection of domain cases.

## The core in six parts

| Part | What VCDesign specifies |
| --- | --- |
| Δ | The gap from the declared expectation (premises and value), with polarity: Negative Δ is not propagated; Positive Δ is made propagable |
| Responsibility | Owner, human final decider, custody across handovers (gate starts responsibility; tenure sustains it) |
| Boundary | Losses are stopped (containment), basis passes (basis_flow), conclusions are revalidated |
| Decision | Only the six words — Proceed, Expand, Limit, Reframe, Defer, Retire — through one judgment gate |
| Declaration | Per case: what remains (with a holder), spread signals, max loss, reversibility, dependencies |
| Metrics | Seventeen core metrics ordered by the five principles of Value Continuity: keep, find, close, try, pass on |

AI governance (AI never holds final responsibility, LLM placement, temporal separation, agent execution gates)
is kept as a VCDesign-specific **extension** outside the core.

## Where to start?

See the **[Specification Map](specs/map.md)**.

1. [Value Continuity](https://github.com/value-continuity/value-continuity) — the principle
2. [specs/core/implementation.md](specs/core/implementation.md) — how VCDesign implements it, and the migration table from v1
3. [specs/core/core.yaml](specs/core/core.yaml), [policies.yaml](specs/core/policies.yaml), [metrics.yaml](specs/core/metrics.yaml) — the centre of specification v2
4. [specs/examples/](specs/examples/) — three worked examples

## Directory Structure

- **[specs/core/](specs/core/)** — the three central files, axioms, schemas, implementation guide, glossary
- **[specs/patterns/](specs/patterns/)** — the boundary pattern (guard, containment, basis_flow, revalidation)
- **[specs/catalog/](specs/catalog/)** — chapters and responsibility boundaries (B1–B17)
- **[specs/examples/](specs/examples/)** — applications
- **[specs/validation/](specs/validation/)** — conformance checklist
- **[docs/](docs/)** — explanatory frame for the AI extension (not part of the specification)

## Compatibility

v2 is not compatible with v1; see the migration table in [specs/core/implementation.md](specs/core/implementation.md). Earlier material is on the site under [v1](https://vcdesign.org/en/v1/).
