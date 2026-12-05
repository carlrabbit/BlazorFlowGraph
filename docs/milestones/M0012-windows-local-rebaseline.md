# M0012 — Windows-local development migration

**ID:** M0012
**State:** ready
**Type:** migration

## Goal

Establish a functioning Windows-local, agent-first engineering workflow for the existing BlazorFlowGraph product. Planning has already removed hosted workflows, installed exact guide 1.2.0 and recovered historical product knowledge in PR #81. Implementation must not redo guide adoption or decide product direction.

## Authority and boundaries

Read [Windows command contract](../engineering/windows-command-contract.md), [Workbench contract](../engineering/workbench.md), [sample launch spec](../specs/sample-workspace-launch.md), [registry](../specs/sample-port-registry.md), [index](../specs/sample-index.md), [package contract](../specs/package-and-release-contract.md), [hosting](../architecture/blazor-hosting.md), and relevant live scripts/tests. The Windows target contract supersedes legacy engineering command rules for this migration.

Preserve current semantic projection, protocol, diff/reconciliation, browser ownership, renderer/layout behavior, public APIs, package IDs, target frameworks, existing tests and sample scenarios. Interactive Server is the historical target; do not introduce new hosting modes or remove existing integration code in this milestone. Historical selection visibility vs viewport preservation is a later product decision. M0010/M0011 design work is excluded.

Authorized changes: PowerShell tooling, necessary build/asset integration and test harness fixes, sample development launch settings, tool configuration, mechanical C# normalization and narrowly necessary repairs, affected engineering/operational docs. No .NET major upgrade, unrelated dependency modernization, runtime redesign, broad UI changes, CI replacement service, package publication, tag creation, credential/branch-protection mutation or automatic workstation software deployment. Keep GitHub branches/PRs. The local Workbench is an external operator-installed dependency, not vendored.

## Acceptance and material obligations

- **AC-01:** Windows-native restore/build/test/check commands and reliable browser asset generation.
- **AC-02:** Mandatory Workbench initialization, scoped normalization and local trace operation.
- **AC-03:** Registry-driven sample launch, lifecycle and index navigation on Windows.
- **AC-04:** Existing browser integration smoke test runnable against the actual rebuilt sample.
- **AC-05:** Local versioned packaging, isolated consumer smoke and explicit publication command.
- **AC-06:** Retire obsolete Linux/Codespaces/Actions execution paths.
- **AC-07:** Preserve runtime/protocol/package behavior and establish focused migration verification.
- **DOC-01:** Reconcile affected active engineering and consumer-facing operational documentation.
- **DOC-02:** Record actual Windows capabilities, command launchers and migration completion evidence.

### Migration classification

Required: Windows commands, generated browser bundle path, Workbench policy, sample launch, E2E entry, local packaging/release tooling and active operational documentation. Deprecated: eng/*.sh, tooling/scripts/*.sh, old Actions-dependent prepare-release.mjs, .devcontainer configurations, Codespace.md and obsolete Node version file if unused; no dual Bash/PowerShell maintenance. Preserve historical milestone/design records. Conditional: existing sample index Codespaces resolver can be simplified to local direct-port logic only, no product changes. Manual review: required GitHub status checks are inaccessible to planner; owner handles if needed. No-op: exact pinned guide, product framework/dependency versions, protocol/public package identities and unrelated product specs. Existing historical documentation need not be rewritten into new milestones.

## Validation

Run on the actual Windows executor, with installed .NET 10, Bun, PowerShell 7, Git, pinned Workbench and Chromium. Repository inspection confirmed existing scripts, solution, registry, test packages, committed bundle and packaging checks; no Windows commands have been executed by planner. The user confirmed on 2026-12-05 that this uses the same local Windows development machine, Workbench installation and baseline implementation model as the other current projects. The Workbench repository's current .guide-profile.json documents ai-executed implementation and tested Windows 11/PowerShell. Environmental feasibility: documented/user-confirmed workstation and tool deployment; project-specific .NET 10 SDK resolution, Bun, Git, PowerShell and Chromium availability remain assumed pending bounded preflight. Implementation feasibility: native CLI/script migration using existing scripts and explicit target contracts, no visual-design judgment required. Verification feasibility: local Windows shell, repository checkout, loopback HTTP, actual Chromium, NuGet restore and local artifacts; no CI or external publication needed. Preflight: verify pwsh, git, dotnet --version (from repo, resolves global.json), bun --version, Workbench deployment identity and ability to run commands. Restore E2E dependencies and install Chromium via existing Playwright tooling when needed. If required executable, access or permissions are missing, report BLOCKED to operator; do not substitute a different SDK or mock the browser. Actual Windows test status is recorded only after execution.

- Establish baseline using existing direct native .NET/Bun commands where Bash is unavailable; record preexisting failures, do not pretend old Linux scripts ran on Windows. Do not make full old release qualification a prerequisite.
- After migration and formatting, run eng/check.ps1; confirm all existing .NET and TS test invocations and typechecks complete, no swallowed native failures. Exercise representative negative path (e.g. invalid registry or missing required artifact) and confirm nonzero result. Ensure bundle copy hash equals fresh host output, then actual sample serves current asset; no successful stale bundle.
- Run eng/e2e.ps1 against actual MinimalViewer port 5101; assert rendered SVG/known node, not merely container. Browser is real Chromium with Blazor Interactive Server.
- Validate registry on real entries plus disposable invalid duplicate-port/missing-project fixture; dry-run leaves processes untouched. Launch all seven registered apps, check HTTP endpoints and index links, foreground cleanup; detach, repeat no-op, stop one owned process to exercise partial failure, -Stop cleans remaining owned hosts. Exercise occupied port using disposable listener, verify it survives failure. Use bounded readiness and cleanup; no shared process termination.
- Run eng/release-check.ps1 -Version 0.0.0-local after final code state; this is justified infrastructure qualification, not product release. Verify five package identities/version and exact generated static asset, isolated consumer compile, real sample builds, declaration/public-doc checks. Check release prep invalid tag/non-main rejection and publish selection without pushing. Do not run real publish or tag.
- Inspect final diff for unrelated semantic changes, untracked source formatting, generated/vendored guide edits, legacy launch paths and active documentation conflicts. Confirm pinned snapshot tree unchanged and no hosted workflows. Update actual supportedLaunchers/testedPlatforms in metadata based on evidence, not aspiration.

No additional evidence registry, broad browser suite, benchmark run, compatibility audit or formal human gate. Actual public release qualification for a future release candidate remains deferred. Planner readiness review: target and failure behavior specified, actual existing test/asset/package paths inspected, runtime semantics protected, Workbench operations ordered, obligation IDs match ledger. Remaining local tool checks are routine preflight given confirmed execution locus. No claim that existing Windows build or release checks already pass.

## Operational instructions

Pin local deployment and record identity using Workbench contract before ordinary implementation activity. Start agenttrace session M0012 actor implementer; trace commands and relevant external operations, stop on complete/blocked/paused exit. Preserve same deployment across independent shells and report gaps truthfully. If required tool unavailable, do not skip. Initialize Autoformat managed policy from clean checkpoint, review/commit separately; ensure successful restore/build before normalization. Normalize authorized C# repository scope explicitly; no unrelated user edits, generated or vendored artifacts. Apply Biome and inspect all mutations; checkpoint as necessary before Autoformat. Resolve mechanical errors without behavior changes. Final checks follow last source mutation, not pre-format checkpoint. Trace storage ignored. No mandatory Hygiene review.

## Documentation

Planner-defined target behavior above and referenced target contracts are binding. Implementation synchronizes command names/status with the actual scripts and removes active stale Linux/CI instructions in engineering docs, README, samples.md, Nuget.md, relevant public docs and legacy guardrails/workflow routing. Do not rewrite historical milestone content except marking it historical. Keep distinct product authority. Update docs/MILESTONES.md status and metadata only with actual completion evidence. Planner retains ownership of material contract decisions. No generic documentation expansion.

## Ledger

.execution/M0012.md

## Completion note

Pending. Record delivered outcome, deployment identity, trace/format results, Windows commands actually executed and results, known residual risks, deferred release qualification and final disposition.
