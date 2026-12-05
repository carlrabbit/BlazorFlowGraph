# Product and runtime design — recovered rationale

Planning research, not an implementation contract. Sources: 2026-05-09-dataflow-architecture-tooling-and-agent-guidance.md (May 8–9 conversation), 2026-05-28-layout-path-highlighting-and-domain-profiles.md, recovered from transfer/blazorflowgraph on 2026-12-05; reconciled against repository main 5daaf5cecd356bad6f09e8b2fd884b6899eb127c. The source exports themselves contain partial transcript coverage.

## Product direction

User-stated: a .NET 10 Blazor graph library exclusively targeting Interactive Server, narrowed to a TypeScript dataflow visualizer with a .NET/Blazor semantic backend. Graphs represent evolving dataflows, business/process dependencies and similar systems, not statistical charts. A visualization/inspection component rather than a generic editor. Workflow topology, ETL, event pipelines and distributed dependencies were suggested applications, not a feature checklist.

Concrete user scenario: a host owns a large annotated JSON-like domain structure. Objects and annotations describe relationships. Blazor projects graph data to the browser. The browser handles selection, search and grouping; it emits messages to the host. A consumer may open its own edit dialog, mutate its domain data, and cause .NET to compute a diff. Browser reconciliation preserves interaction context; specifically selected nodes should remain visible after updates. Automatic layout is preferred with algorithm selection and optional node-position hints. JSON is a motivating representation, not a requirement to replace established semantic APIs.

## Ownership and rationale

Current authority: [system overview](../architecture/system-overview.md), [hosting](../architecture/blazor-hosting.md), [diffs](../specs/graph-diffs.md), [reconciliation](../specs/browser-runtime-reconciliation.md), [viewport](../specs/viewport-and-navigation.md), [stable identifiers](../specs/stable-identifiers.md).

.NET owns semantic models, annotations/extraction, deterministic disposable projection, validation, snapshots/diffs, orchestration. Blazor is the thin hosting/interop bridge. TS owns reconciliation, layout, rendering, viewport, selection, search/filter/grouping, and high-frequency interaction. Keep semantic objects separate from visualization DTOs; stable deterministic IDs and ordered/versioned changes support continuity. Avoid pointer-event round trips over SignalR, deep graph-rendering Razor trees and duplicate browser semantic authority. Semantic commands/events cross the bridge. Generic drag/drop authoring, whiteboard, Visio/BPMN editing and standalone SPA were rejected directions or non-goal elaborations, not new prohibitions on consumer applications.

### Unresolved continuity issue

The user's visibility objective is stronger than preserving selection IDs. Current specs preserve viewport absent an explicit semantic command. If automatic layout moves a selected node offscreen, these can conflict. Distinguish an initially visible selection displaced by an update from deliberate user panning, filtering, deletion and multiple selection. These cases are planner questions, not newly accepted rules. Evaluate actual runtime before defining behavior.

## TypeScript rationale and engineering history

TypeScript working direction followed reconsideration of plain JavaScript after scope narrowing. Recorded rationale: typed protocol/state boundaries, safer refactoring/reconciliation and clearer agent feedback. Exact JS/TS comparison and compiler survey were not recovered. Strict interfaces, discriminated unions and immutable-style state updates were recommendations, not universally binding. Earlier draft options ES2022/ESNext/Bundler, strict, noUncheckedIndexedAccess, exactOptionalPropertyTypes, skipLibCheck are historical examples; inspect actual tsconfig before changing. Avoid type gymnastics, extra frontend frameworks and duplicating semantics. Logical responsibilities need not imply maximal physical package separation.

Early Node/pnpm/Vite/Vitest and GitLab proposals are superseded by current GitHub, Bun/Biome, bun build/test and tsc. Independent TS/.NET compilation plus packaging integration was proposed to avoid tightly coupled MSBuild/frontend complexity. Current packages and bundling are described by repository authority, not historical draft names. No benchmarks, graph-size guarantees or verified renderer comparisons recovered. The illustrative 10,000-node generator is not a performance threshold.

Proposed test allocation: .NET extraction/projection/diff consistency; TS reconciliation/layout/viewport; Playwright real browser and interop. Custom projection/layout/protocol/performance agents were exploratory, not committed. Legacy Copilot required-reading and guide process proposals are superseded by current guide 1.2.0 and Workbench policy.

## Revalidation

Before roadmap changes, inspect actual architecture, hosting compatibility, UI state ownership, identity and update continuity, bundling and representative integration tests. See [layout](layout-and-graph-comprehension.md), [visual identity](visual-identity-and-theme-iteration.md), [samples](samples-and-development-workflow.md).
