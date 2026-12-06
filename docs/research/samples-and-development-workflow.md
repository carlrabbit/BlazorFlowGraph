# Samples and development workflow — recovered rationale

Planning evidence. Source: 2026-05-18-workspace-samples-and-development-milestones.md (May 16–18, 2026), historical issue #41. Reconciled against [sample port registry](../specs/sample-port-registry.md), [sample index](../specs/sample-index.md), [sample workspace launch](../specs/sample-workspace-launch.md), and current engineering migration direction. No live sample validation.

## Durable user objective

All samples runnable concurrently on distinct fixed ports, one plain static Blazor index listing every sample and linking from the URL serving the index. Originally intended for GitHub workspace and secondary auto-starting sample devcontainer. Preserve convenient executable documentation and navigation locally; containers and forwarded-port automation are now superseded, not product capabilities. User delegated missing details of old milestone to planner.

Registry samples/SAMPLES.json is current authority: id, name, description, projectPath, port, path; 5100–5199, index 5100, one entry per sample, unique ports, existing project paths. Historical examples MinimalViewer 5101, IncrementalUpdates 5102, LayoutPlayground 5103 were illustrative; inspect actual registry. SampleIndex is independent of graph runtime, centralized URL resolver derives protocol/host from current browser location, maps target port/path; never hardcode one absolute host. Old Codespaces hostname substitution was heuristic, no verified external contract. Local direct-port resolution is the new relevant scenario.

Launch goals: validate registry and port availability before start, restore/build before execution, print URLs, deterministic HTTP-only endpoints, foreground ownership/cleanup, detached start/logs and idempotence added by later spec. Old Linux /tmp, PID files, nohup, 0.0.0.0 and public port forwarding were workspace implementation choices, not immutable user objectives. Preserve sample identity/navigation, move operational semantics to M0012 Windows contract. No production hosting, reverse proxy, authentication, dynamic discovery or sample product changes authorized.

## Evaluation and historical roadmap

Verify all registered samples build and run, links reach corresponding sample, duplicate/invalid ports and missing entries fail, lifecycle cleanup works. Sample fixtures are useful for assessing product behavior: MinimalViewer, IncrementalUpdates, LayoutPlayground, LargeGraphStress, SemanticAnnotations, visual identity workshop. Actual inventory in registry. Earlier assistant assessment of milestone 3 and issue #35–37 (public contract/release hardening, overlays/inspection, large graph/multi-view) is historical only; no verified status from exports. Reassess actual source/tests before roadmap.

Early pnpm/Node/CI examples and old setup/engineering guides are superseded. Standalone milestone handoff, lightweight tracking issue referencing milestone and directly relevant research (historical under 150 words, no duplicate tasks), and explicit implementation vs documentation scope are useful user preferences; new guide governs current handoff.
