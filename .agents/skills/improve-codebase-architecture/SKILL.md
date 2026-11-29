---
name: improve-codebase-architecture
description: Inspect architectural friction and propose refactors that concentrate related behavior behind a useful interface. Use for architecture reviews, refactoring opportunities, and testability analysis. Implement or update project documentation only when requested.
---

## Scope

Review the requested area and return evidence-based opportunities. A review or design discussion does not authorize code changes or edits to domain documents and architecture decision records. Follow a later request to implement or document a selected decision.

## Explore

Read relevant project documentation and existing decisions. Use CONTEXT.md, CONTEXT-MAP.md, and docs/adr/ when they exist. Their absence does not block review. Follow the project's document format if an update is requested; this skill requires no external domain-model package.

Inspect relevant source and call sites with available search and navigation tools. Use an independent exploration agent only when the environment permits delegation and the work benefits from it. Local exploration is sufficient otherwise.

Look for related behavior spread across files, interfaces that expose implementation details, repeated coordination, and tests that miss the behavior users depend on. Describe concrete friction before recommending a refactor. A small wrapper or a single implementation is not by itself a defect.

Before proposing control flow, identify core domain types, dominant access patterns, and ownership of mutable state. Keep clear, local data shapes simple.

For code that is hard to trace, follow a representative use case to find where values originate and what can change them. Reduce indirection and hidden mutable state where this simplifies understanding. Preserve boundaries that hide meaningful complexity or protect a useful contract, regardless of caller count.

Inspect coupling between business behavior and transport or framework details. Separate them when this improves ownership, testing, or reuse; do not require pure-function extraction without a concrete benefit.

Use project terminology and familiar technical terms. Read [LANGUAGE.md](LANGUAGE.md) when the distinction between interface, implementation, and hidden complexity matters. The glossary explains concepts; it does not restrict the user's vocabulary.

## Compare designs

When a new requirement strains the current design, consider how the affected area would be modeled if that requirement had been present from the start. Use that comparison to find a simpler design within the requested scope; it does not justify a broader rewrite.

When alternatives involve a material tradeoff, compare them against the same concrete use cases, including the smallest change to the current design. Use small competing prototypes within the authorized scope only when inspection cannot resolve an important uncertainty about behavior, integration, or interaction. State what the prototypes should establish and use the result to choose an approach.

Assess alternatives from the consumer's perspective, including API callers and maintainers. Explain effects on their workflow, required knowledge, and failure handling alongside implementation cost.

## Recommend

For each useful opportunity, identify the files, observed problem, proposed change, and expected effect on maintenance and testing. Include only candidates supported by the code. Do not add refactors to fill a list.

Respect existing architecture decisions. Explain a conflict only when current evidence justifies revisiting it. Recommend a preferred candidate when the evidence supports one. Ask the user to choose only when competing goals materially affect the result.

For internal API replacements, identify all callers and whether external consumers or independent deployments require compatibility. Recommend removing the old API after callers and useful behavior coverage have migrated. Give any necessary temporary compatibility an explicit removal condition.

Use [DEEPENING.md](DEEPENING.md) to assess dependency and test boundaries for a selected refactor. Use [INTERFACE-DESIGN.md](INTERFACE-DESIGN.md) when comparing alternative interfaces would resolve a real tradeoff. Do not load every reference for a routine review.

For an explicitly requested design interview, ask material decisions in dependency order. For an implementation request, carry the selected change through the relevant checks. Create or update domain documents and decision records only within the authorized scope.
