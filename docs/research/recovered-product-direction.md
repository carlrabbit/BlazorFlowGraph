# Recovered product direction

Status: curated historical planning evidence, not an implementation contract. Sources: available May 8–14 2026 BlazorFlowGraph planning conversations, May 27 visual identity workshop request, and repository main at 5daaf5cecd356bad6f09e8b2fd884b6899eb127c. Conversation access is partial; no claim of exhaustive reconstruction. Repository behavior has not been runtime-tested in this recovery.

## Product scope and architecture

The historical pivot narrowed a general Blazor diagram library to “A Typescript dataflow visualizer engine with a .NET blazor semantic backend.” A consuming application owns the domain model (envisaged as a large annotated JSON structure), handles selection/inspection callbacks and any editing dialogs, then updates semantic state. .NET projects snapshots/diffs; browser handles interaction and visualization, preserving context when updates arrive. Automatic layout is preferred with optional hints.

The current system-overview, graph-diffs, stable-identifiers and browser-runtime-reconciliation specs substantiate the central ownership and state-preservation conclusions. The original JSON representation is a motivating concept, not a requirement to replace current semantic APIs. Avoid generic diagram editing, browser-authoritative mutation, whiteboard or BPMN modeling.

## TypeScript rationale

TypeScript was chosen for the focused browser engine: typed protocol and state boundaries, maintainability of layout/reconciliation and browser interaction. This is not a mandate for another application framework, elaborate abstraction layers or duplicated semantic models. The repository currently uses Bun/Biome and separate runtime packages. Historical rationale is consistent with the architecture; exact original compiler/tooling discussion was not recovered in full.

## Layout and readability

Current ADRs establish SVG-first rendering, ELK layout, diff protocol and renderer backend separation. M0010 records an initial implementation slice with Grid, Layered, ManualHints, directions, position hints/prior-position preservation and path highlighting; do not assume every original acceptance outcome is fulfilled. M0011 proposes domain-aware layout profiles, primary/secondary context placement and explicit semantic hints. Treat it as candidate work, not an implemented capability or ready handoff. Review actual samples and tests before resuming.

## Visual identity

The May 27 request explicitly wanted an interactive workshop, not a final design: representative diagrams on one page, import/switch/edit/export design-token themes through a simple intermediate format. ADR 0005 confirms the calm technical direction, nodes/labels above edges, restrained semantic accents, light/dark/high-contrast comparisons, and deferred public theming API. Keep the workshop experimental until evidence supports a stable contract.

## Follow-up questions

Review actual product state, layout quality, incremental selection/viewport continuity, browser UI state and representative E2E tests after the local engineering migration. Recover additional old conversations when available only if they materially change planning. No new behavior is authorized by this document.
