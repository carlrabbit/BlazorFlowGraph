# M0013 — Unified sample host and screenshot-based review

**ID:** M0013
**State:** ready
**Type:** migration

## Goal and target capability

One local sample host and reproducible screenshot pack provide the foundation for Phase C product assessment. The owner accepted retiring the Codespaces-era multi-host requirements on 2026-12-06. Initial captures must expose current product quality, not improve it.

## Architecture and invariants

Read [sample host and review contract](../specs/sample-host-and-review.md), [Workbench](../engineering/workbench.md), [Windows commands](../engineering/windows-command-contract.md), [hosting](../architecture/blazor-hosting.md), [experimental visual identity](../specs/default-visual-identity.md). The new sample spec supersedes incompatible sample/port/launch requirements for M0013.

Checked main at f384015a0cd751c51225dff429b0fb1865ad26a9: seven sample projects, separate App/Routes/Program files; five live graph pages use Interactive Server DataflowGraph, theme workshop renders static SVG via existing browser global, index is JS registry viewer. DataflowGraph parameters expose snapshot, dimensions, layout strategy/direction and inspection callbacks; no public theme/path state parameter. Host bridge singleton means multiple independent live instances in one document are not authorized. Full document navigation and one live instance avoid changing product runtime; static workshop previews explicitly distinguished. Existing stress generator uses seed 42, 180 nodes and .020 density. Existing E2E checks service-a in MinimalViewer and real Chromium on Windows was verified in M0012. Existing release command imports SampleRegistry.psm1 and builds every sample; old solution excludes samples. Retire that dependency and add single sample project to solution. Existing README/sample docs and historic screenshots need review; old screenshots must not be presented as current evidence. Preserve actual example functions, theme draft import/export and all nine cards, graph semantics, package IDs/TFM, public APIs, renderer, layout/runtime logic and release policy. No need for internal route/port backward compatibility.

## Scope and exclusions

In scope: single host, simple shared shell and routes, sample-only deterministic fixtures, existing workshop migration and script lifecycle, launch/E2E/release routing, screenshot workflow and first artifact, affected authority and operational docs. Existing sample functionality may be reorganized, not silently deleted. Remove old seven project directories after migrating their content, old registry, index script, validator/module and detached orchestration; do not retain compatibility launchers. No changes to production code except if a narrowly necessary integration repair is explicitly approved by planner; report product flaws as assessment findings. No renderer/layout redesign, M0011 profiles, theming API, large-graph optimization, visual regression or publication. No dependency upgrades or new toolchains. No live user review required for completion; planner/user reviews actual captures next.

## Acceptance and material obligations

- **AC-01:** One non-packable Interactive Server sample host with categorized gallery and migrated examples/workshops, working navigation and isolated page state.
- **AC-02:** Deterministic review scenarios covering the agreed topology, interaction, update and theme catalogue with truthful rendering-path labels.
- **AC-03:** One-port sample launch and browser/release engineering integration; obsolete multi-process and registry machinery retired.
- **AC-04:** Explicit screenshot command with full and single-scenario capture, deterministic configuration, meaningful readiness checks and failure reporting.
- **AC-05:** Actual first screenshot review pack and concise index, generated on Windows and available to the planner/user.
- **AC-06:** Focused real browser verification of migrated behaviors, navigation isolation and screenshot failure boundaries.
- **DOC-01:** Synchronize active sample, engineering, consumer and visual-workshop documentation; retire conflicting historical requirements.

## Execution obligation ledger

.execution/M0013.md

## Validation

**Milestone:** Run on established Windows 11 / PowerShell 7 executor. After final applicable formatting, eng/check.ps1 passes including sample host build; existing .NET/TS tests preserved. Run eng/e2e.ps1 with migrated smoke and focused real Chromium checks: gallery links to every example/workshop and scenario; navigate minimal -> incremental -> semantic -> theme -> minimal using real links, verify no stale/duplicate SVG or previous graph IDs, no console/page errors; incremental Add/Remove/Reset changes actual SVG and version; semantic toggle and inspection callback continue working; layout regenerate/groups and stress seed controls still function; theme selection, valid export/import roundtrip, invalid draft rejection, reset and navigation away/back preserve expected behavior. Verify current bundle hash as existing build contract. Use small representative action checks rather than full permutations. Verify one host and port, foreground exit releases port, occupied disposable listener remains alive, dry run creates no artifacts. Test release sample-build path via check/build and static inspection of release-check routing; no complete release qualification.

Run eng/screenshots.ps1 full and -Scenario branching on Windows; inspect actual resulting PNGs via browser/tool/image viewer or ZIP contents (not just filenames). Full pack has 18 PNGs and manifest with 14 IDs plus gallery, single selection only branching, correct distinct before/after and themes, image dimensions nonzero and expected visible content; representative image inspection for capture framing, stale/blank content and clipping caused by shell. Product aesthetic defects are findings, not failures to be repaired here. Unknown ID returns nonzero and leaves existing pack untouched; exercise readiness failure with disposable missing expected locator/fixture (no production change), confirm incomplete output and nonzero exit; no unrelated process reuse. Validate fresh checkout restoration if not already demonstrated by actual clean build; use existing toolchain. Deliver full ZIP path and size; user upload is separate from engineering acceptance, no automatic transfer. Record observed product issues without redesign. No pixel comparisons or browser matrix.

**Feasibility:** checked repository and existing Playwright/config/fixtures, existing renderer API and host singleton; documented successful Windows local build, Chromium, spaced checkout restore in M0012 (same owner-confirmed executor, actual Haiku 5.5 coauthor in prior implementation commits, profile ai-executed). Workbench and SDK/Bun/browser deployment current availability assumed only as routine preflight; verify actual pin and tool versions, restore existing dependencies/Chromium as authorized, restart stale shell if PATH remains too long; operator resolves missing tools, no shared installs. Implementation is ordinary Razor migration, sample code separation, deterministic fixtures and Playwright capture with explicit design and inputs. Verification uses actual browser and generated files; agent need only evaluate capture completeness and known content, not professional aesthetic quality. User/planner performs aesthetic assessment later. If executor cannot inspect images visually, use screenshot dimensions/DOM readiness and provide actual pack for planner; do not claim visual inspection. Material missing rendering capability or unavailable real browser returns evidence to planning, not simulated screenshots. Prior M0012 tests are historical evidence for environment, not current pass claims.

**Deferred to release:** package-consumer qualification, actual publication; no package artifacts required here. Product visual evaluation and architecture decisions follow M0013.

## Operational instructions

Before ordinary implementation, pin installed Workbench via & (Join-Path $env:WORKBENCH_SOURCE 'eng/use.ps1'), verify dotnet autoformat --build-info and agenttrace --build-info, same deployment in each shell. Start agenttrace start --session M0013 --actor implementer --repo <absolute repository root>. Agent directly records each substantive invocation start/end and actual exit status (include --repo); relevant external operations per Workbench contract. No wrappers or engineering dependencies on AgentTrace. Stop on complete, pause or blocked exit, report real gaps, no reconstruction. No shared tool upgrade. Scoped C# Autoformat normalization of new/moved/changed sample C# only, clean committed checkpoint with successful solution restore/build including sample project; existing managed policy retained. Follow documented normalize invocation and inspect diff; known unused-using defect: restore required using if removed and rebuild, report, do not loop normalization of known defective rewrite or change Workbench. Biome for changed TS/JS, no Razor formatter. Final affected checks after changes. Keep trace/capture output ignored.

## Documentation and other obligations

Planner target is sample-host-and-review.md. Synchronize Windows commands (sample, E2E, release paths), engineering index/tools/samples/release-readiness, sample/public docs and README, AGENTS transitional references where relevant, visual identity workshop location, specs index and milestone index. Retire old sample specs as historical pointers to new authority, remove stale per-port and multi-process requirements, keep old milestone/research provenance. Historical docs/images may be retained as historical but remove current-use references; no generated screenshots committed. Update active command docs to verified implementation, not aspirational claims. No guide upgrade.

## Completion note

Pending. Record real command results, capture ZIP path/size/count, scenario failures/observed issues, deployment and trace/format outcomes, limitations and deferred checks.
