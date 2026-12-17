# VCDesign

**Five design principles for systems where AI and people act**

VCDesign (Value Continuity Design) is a set of principles for designing business systems, equipment and organizations.
It is not about how to build them. It is about how to protect their value over time, once they are built.

1. As a rule, stop.
2. Once it is in a disclosed responsibility pool, you may proceed.
3. Feed the pool back into the purpose, on a cycle you set.
4. A purpose your own loop cannot close goes to another loop, once that loop accepts it.
5. What cannot be handed over stays in your own pool.

The full text (why it is needed, where to use it, origins) is at **[vcdesign.org/en/](https://vcdesign.org/en/)**.
The Japanese original is at [vcdesign.org](https://vcdesign.org/); the site source is in [site/](site/).

## Reference: the specification (v2)

Before it returned to these five, VCDesign was written as a specification (v2). `specs/` holds that specification, kept for reference. What follows describes it as it stood.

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

### The three central files of specification v2

Specification v2 centres on these three files:

- core/core.yaml
- core/policies.yaml
- core/metrics.yaml

`core/axioms.yaml` (A1–A5) is the starting point of conformance. Schemas define the records;
the boundary pattern implements the core; the catalog is a collection of domain cases.

### The core in six parts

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

### Where to start?

See the **[Specification Map](specs/map.md)**.

1. [Value Continuity](https://github.com/value-continuity/value-continuity) — the principle
2. [specs/core/implementation.md](specs/core/implementation.md) — how VCDesign implements it, and the migration table from v1
3. [specs/core/core.yaml](specs/core/core.yaml), [policies.yaml](specs/core/policies.yaml), [metrics.yaml](specs/core/metrics.yaml) — the centre of specification v2
4. [specs/examples/](specs/examples/) — three worked examples

### Directory Structure

- **[specs/core/](specs/core/)** — the three central files, axioms, schemas, implementation guide, glossary
- **[specs/patterns/](specs/patterns/)** — the boundary pattern (guard, containment, basis_flow, revalidation)
- **[specs/catalog/](specs/catalog/)** — chapters and responsibility boundaries (B1–B17)
- **[specs/examples/](specs/examples/)** — applications
- **[specs/validation/](specs/validation/)** — conformance checklist
- **[docs/](docs/)** — explanatory frame for the AI extension (not part of the specification)

## Status

VCDesign is complete as the five design principles above. The specification (v2) in `specs/` is kept for reference. v2 is not compatible with v1; see the migration table in `specs/core/implementation.md`.

## License

This repository is licensed under the **MIT License**. See `LICENSE`.
