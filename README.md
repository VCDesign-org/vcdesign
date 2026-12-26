# VCDesign

**Five design principles for systems where AI and people act**

An online store, equipment maintenance, work handed to AI. Systems break less when they are built than after they start running.
Gaps at handoffs, monitoring that has stopped without anyone noticing, promises no one has taken on.

VCDesign (Value Continuity Design) is a set of principles for finding these before you accept a design. It works for business systems, equipment and organizations alike.
It is not about how to build them. It is about how to protect their value over time, once they are built.

1. As a rule, stop.
2. Once it is in a disclosed responsibility pool, you may proceed.
3. Feed the pool back into the purpose, on a cycle you set.
4. A purpose your own loop cannot close goes to another loop, once that loop accepts it.
5. What cannot be handed over stays in your own pool.

## Read

- **[vcdesign.org/en/](https://vcdesign.org/en/)** — the full text: what it is, why it is needed, how to use it, and the five principles with what the words mean ([Japanese original](https://vcdesign.org/))
- **[Design review questions](https://vcdesign.org/en/use/)** — why it works, and a request you can paste to AI together with a design or a few lines describing it
- **[How far to trust an AI agent](https://vcdesign.org/en/ai-agents/)** — five things to decide before handing work to an AI agent: permissions, handovers and the responsibility that stays with you
- **[Examples](https://vcdesign.org/en/examples/)** — five flows it was applied to (an online store, equipment maintenance, an AI agent, expense claims, incident response) and what they showed
- **[Lineage](https://vcdesign.org/en/lineage/)** — how twenty years of work in places that cannot stop became a specification, and then these five principles
- **[Value Continuity](https://vcdesign.org/en/value-continuity/)** — the thinking behind VCDesign ([canonical repository](https://github.com/value-continuity/value-continuity))
- **[Related projects](https://vcdesign.org/en/projects/)** — VC-AD, TDDD and other practices around VCDesign

## What is in this repository

| Path | What it is |
| --- | --- |
| [site/](site/) | Source of vcdesign.org (Japanese at the root, English under `site/en/`). Static HTML, no build |
| [archive/v2/](archive/v2/) | Specification v2 (YAML), kept for reference and no longer developed. Also fixed at the tag [`spec-v2`](https://github.com/VCDesign-org/vcdesign/tree/spec-v2) |
| [scripts/](scripts/), [deploy/](deploy/), [.github/](.github/) | Checks and deployment. A change to `site/` on `main` is checked and published by GitHub Actions ([DEPLOY.md](DEPLOY.md)) |

To preview the site locally: `python3 -m http.server -d site 8000`.
To run the checks: `bash .github/scripts/validate_docs.sh`.

## Status

VCDesign is complete as the five design principles above.
The specification (v2) in `archive/v2/` is kept for reference; earlier material (v1) is on the site.

## License

This repository is licensed under the **MIT License**. See [LICENSE](LICENSE).
Value Continuity, which VCDesign builds on, is published under CC BY 4.0 in its own repository.
