# Visual identity and theme iteration — recovered design

Planning evidence. Source: 2026-05-27-diagram-visual-identity.md (Diagram Visual Identity Design, May 27, 2026). Current authority: [ADR 0005](../decisions/0005-default-diagram-visual-direction.md), [experimental spec](../specs/default-visual-identity.md), [workshop milestone](../milestones/milestone-009-visual-identity-iteration-tool.md). No runtime evaluation performed here.

## Accepted objective

Create a collaborative iteration tool, NOT finalize the design. One page of separate representative diagrams, common theme import/switch/edit/export, simple intermediate format. Use actual renderer where practical; no heavy application architecture, persistence/accounts or marketplace. The experimental workshop is not a stable public theme contract.

Calm technical dataflow diagrams optimized for incremental comprehension: nodes/labels above edges, neutral canvas, restrained semantic/interaction accents, readable at normal zoom and dense context, short meaningful transitions, reduced motion. Starting ideas: rounded rectangular nodes, subtle borders/minimal shadows, system UI fonts, thin muted curved/orthogonal edges. Avoid neon, particles, heavy gradients/shadows, decorative category colors, dashboard chrome and editor affordances. Rationale is readability, not measured comparative results.

Separate semantic state from visual tokens. Renderer resolves role/state styling; do not embed raw presentation constants in domain objects. Proposed roles canvas/grid, node/header/body/metadata, port, edge/label, group/label, annotation, overview, selection/focus/search/change markers. States default/hover/selected/focused/dimmed/filtered/search/upstream/downstream; added/changed/removed/moved/relayouted/stale; normal/warning/error/unavailable. Current spec defines experimental subset/coverage; do not infer every proposed role implemented.

## Historical draft example (not final values)

The current experimental spec confirms JSON format marker blazor-flow-graph-theme-draft, version 1 and metadata/color/size/typography/motion groups. The following is the historical full light-theme example, not a release contract or a replacement for live defaults.

```json
{
  "metadata": {"format":"blazor-flow-graph-theme-draft","version":1,"name":"Default Light Draft","description":"Initial calm technical light theme draft."},
  "color": {
    "canvasBackground":"#f8fafc","canvasGrid":"#e2e8f0",
    "nodeBackground":"#ffffff","nodeBorder":"#cbd5e1","nodeText":"#0f172a","nodeMutedText":"#64748b",
    "groupBackground":"#f1f5f9","groupBorder":"#cbd5e1","groupText":"#334155",
    "portFill":"#ffffff","portBorder":"#64748b",
    "edgeDefault":"#94a3b8","edgeHighlighted":"#2563eb","edgeMuted":"#cbd5e1",
    "selection":"#2563eb","focus":"#0f766e","searchMatch":"#f59e0b",
    "stateAdded":"#16a34a","stateChanged":"#2563eb","stateRemoved":"#dc2626","stateWarning":"#d97706","stateError":"#dc2626","stateStale":"#64748b"
  },
  "size":{"nodeRadius":8,"nodeBorderWidth":1,"nodePaddingX":12,"nodePaddingY":8,"portRadius":4,"edgeWidth":1.5,"selectedEdgeWidth":2.5,"groupRadius":12,"hitAreaPadding":6},
  "typography":{"fontFamily":"system-ui, sans-serif","monoFontFamily":"ui-monospace, SFMono-Regular, Menlo, Consolas, monospace","labelSize":13,"metadataSize":11,"groupLabelSize":12},
  "motion":{"updateDurationMs":160,"selectionDurationMs":100,"reduceMotion":false}
}
```

Draft also suggested optional nodeHeaderBackground. Light/dark/high-contrast built-in drafts compare token robustness. Workshop controls: switch/reset, editable color/size/type/motion/name, JSON copy/import/export, validation feedback. Reject malformed JSON, unsupported marker/version, missing required groups/types before application; stable round-trip for supported tokens, predictable diffs; unknown-field retention only if documented. File download optional. Avoid disconnected prototype paths; identify placeholders.

## Scenario catalogue (historical draft)

| Scenario | Minimum content and purpose |
|---|---|
| Linear | 3–5 nodes, directed edges, labels and metadata/annotation; baseline spacing/readability |
| Branching | source, two branches, merge/sink, highlighted path; fan-out/in and balance |
| Grouped | group of nodes, label, crossing edge, metadata if supported; boundaries |
| Dense search | moderately dense graph, matches and readable muted context |
| Selected with paths | selected node, upstream/downstream highlights, unrelated context |
| Incremental | added/changed/removed node representation, changed edge, moved/stale/relayouted cues; animation optional |
| Diagnostics | warning and error, annotation text/icon placeholder, normal comparison context |
| Dark | same scenarios or dedicated dark example; no light assumptions |
| High contrast | visible focus/selection, warnings/errors distinguishable beyond subtle hue |

All representative diagrams on one page is user direction; exact scenario implementation and token values were drafted. Readability at normal zoom, non-color-only selection/focus where practical, distinct diagnostics, reduced motion, high-contrast comparison; no certification claim. Focused checks: valid import and round-trip, malformed input, unsupported marker/version, built-ins, sample build, small browser smoke. Avoid brittle snapshots, broad E2E permutations and sleeps.

## Open decisions

Final aesthetics, geometry, typography, palette, timing and state composition; CSS variables vs TS objects or both; draft format public compatibility; hand-authored/generated fixtures; visual regression approach (images, DOM/SVG, token contracts); actual workshop quality and supported renderer paths. Re-evaluate after engineering migration; do not finalize design from this recovered draft.
