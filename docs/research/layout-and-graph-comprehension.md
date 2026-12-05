# Layout and graph comprehension — recovered design

Planning evidence, not a ready implementation contract. Source: 2026-05-28-layout-path-highlighting-and-domain-profiles.md (May 27–28, 2026), including generated drafts M0010/M0011. Reconciled against current [layout provider contract](../specs/layout-provider-contract.md), [layout architecture](../layout/architecture.md), ADRs 0001–0004 and [M0010](../milestones/0010-layout-quality-and-path-highlighting.md), [M0011](../milestones/0011-domain-aware-flow-layout.md). Repository records M0010 as implemented initial slice and M0011 as proposed. No runtime verification during recovery.

## Motivating example

Explicit user direction: a few datasources and processors, main flow branches and converges, one central edge type represents/highlights the flow. Many additional inputs and relationships must remain visible but not dominate layout. Configuration, schemas, rules, reference data, metadata and diagnostics may attach as secondary context. Primary flow is a subgraph, not necessarily a single path. Semantic hints are supplied by the host rather than inferred from labels/colors. Domain-aware behavior is optional.

    Data A ─┐
            ├─ Normalize ─┬─ Transform A ─┐
    Data B ─┘             └─ Transform B ─┴─ Aggregate ─ Export
                               ↑                  ↑
                             Schema              Rules

## M0010 design evidence

Accepted scope: automatic layout quality and path highlighting. Draft strategy semantics: Layered directional default, deterministic with splits/joins and small/medium overlap avoidance; Grid deterministic fallback for disconnected/cyclic/incomplete layouts; ManualHints honors explicit positions and deterministically fills missing ones. LeftToRight/TopToBottom directions, left-to-right suggested default. Provider owns positioning, node dimensions, hints, prior positions, diagnostics and failure behavior; keep adapter small. Force-directed experiments deferred. Current provider spec is async LayoutGraph -> LayoutResult with policies Never, Incremental, Full, GroupLocal, Manual, Local, Frozen; do not conflate policy, strategy and future profile. ELK is an existing ADR, not a new library-selection question inferred from old brainstorms.

Stability goals: unchanged nodes and selected positions preserved where practical; insert near neighbors; avoid global reshuffle on removals; keep viewport and selected/highlighted context inspectable on snapshots/diffs. Best effort, not mathematical optimality. See [product continuity issue](product-and-runtime-design.md).

Path highlighting independent of selection: clearing highlight does not clear selection. Directed upstream includes ancestors/connecting edges, downstream descendants/connecting edges, between one deterministic directed path (shortest by edge count suggested; draft minimum deterministic path, wording not fully consistent). Cycles, missing/removed endpoints, disconnected components handled safely; deterministic traversal. Illustrative state: mode none/upstream/downstream/between; sourceNodeId?, targetNodeId?. Normal/highlighted/dimmed/selected visual states; selection remains distinguishable. Inspector/context menu/modifier/host API were alternative interaction proposals, not required permanent editing UI.

Representative checks: linear, branching, joining, diamond, fan-in/out, cyclic, disconnected, long labels, insert/remove, selected nodes, all traversal modes, fallback, hints. Test layout/traversal invariants and real rendering, not pixel-perfect screenshots as sole oracle. M0010 records Grid/Layered/ManualHints, direction, hints/prior-position preservation, path traversal/visual state and Blazor strategy/direction parameters. Reassess coverage rather than assuming entire draft fulfilled.

## M0011 explicit user choice and draft semantics

User rejected limiting initial profiles to generic/dataflow: all four selectable profiles were requested for M0011. Preserve this when revisiting that milestone, but do not assume M0011 is next or ready. Draft:
- generic: neutral layout, comparable relevance absent importance; fallback for incompatible/missing hints.
- dataflow: configured primary edge types/roles drive rank; sources -> processors -> sinks, branches/joins, context near attachment.
- dependency: configured dependency types/roles, reveal shared requirements/dependents; auxiliary edges less influential; direction must be explicit, not silently inverted.
- hierarchical: ownership/containment edges rank by depth, children near parents, cross-links secondary; no advanced nested containers required initially.

A profile is semantic interpretation, a strategy is placement algorithm. Primary edges determine rank before secondary edges; secondary influences local placement. Primary-flow emphasis differs from interactive highlighting. Do not mutate semantic graph. Directional cross-axis context (above/below for LTR, left/right for TTB), compact supporting clusters, deterministic ordering, minimal primary movement when context changes are draft goals.

Illustrative serialized configuration:
```json
{"layout":{"profile":"dataflow","direction":"left-to-right","primaryEdgeTypes":["dataflow"]}}
```
Other draft fields: secondaryEdgeTypes, nodeRoles/edgeRoles maps, nodeImportance/edgeImportance. Node roles source, processor, sink, context, group, external, diagnostic. Edge roles primary-flow, secondary-flow, dependency, metadata, diagnostic, hierarchy, ownership. Mapping from consumer-specific types, not hardcoded domain names. Importance optional numeric/ordinal/named hint, not automatic hard constraint. Draft permits some concepts merely prepared for support; clarify before readiness.

Fallback for missing/unknown/unsupported profile, no matching edges, conflicting hints, unsupported roles, difficult cycles. Valid graphs should still render. Preserve disconnected primary components, splits/joins and existing stability. Representative profile comparisons: same graph generic vs dataflow, split-converge with many side inputs, shared dependencies, hierarchy cross-links, incomplete hints, cyclic graph.

## Open planning decisions

Profile/strategy/policy composition (wrapper, configuration or variants); dependency and hierarchy orientation; hint precedence/defaults/fallback; importance representation; cycle ranking (layout-only cycle break, secondary ranking, generic fallback); context attachment (adjacency, nearest primary, explicit hint, source/target, multi-attachment and secondary-only chains); previous-position ownership; highlight host/runtime ownership; public API/wire naming and switching controls. No final performance thresholds or engine comparison evidence. Resolve material decisions in planning rather than copying the old implementation-delegated draft.

Excluded/deferred: user-authored layout plugins, optimal obstacle routing/constraints, persisted manual editing, advanced compound containers, implicit semantic inference, graph query language and unrelated diagram types. Potential later experiments routing, animation, pinned positions, profile comparison/tuning and performance.
