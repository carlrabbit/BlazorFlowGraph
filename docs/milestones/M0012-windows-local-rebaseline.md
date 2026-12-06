# M0012 — Windows-local development migration

**ID:** M0012
**State:** done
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

**Final disposition: COMPLETE.** All nine obligations are delivered and evidenced below. The E2E gate was initially blocked by a workstation environment defect, which the operator authorized and corrected (see the workstation correction below). The unmodified `eng/e2e.ps1` then passed.

**Workstation correction (operator-authorized, user scope only).** The user-level PATH had grown to 8,034 characters over 77 entries, largely from temporary Workbench, smoke-test and SDK-update directories (`dotnet/sdk#56512`). This pushed `PATH` above the 8,191-character limit `cmd.exe` accepts; past that limit `cmd.exe` cannot resolve external programs, which blocked the Playwright `webServer`. 62 obsolete temporary entries were removed. `DOTNET_ADD_GLOBAL_TOOLS_TO_PATH=false` was set at user level. The Machine PATH and the Workbench `bin` directory were not changed. No temporary directories were deleted. Before and after values:

| Scope | Before (length / entries) | After (length / entries) |
|---|---|---|
| User | 8,034 / 77 | 707 / 15 |
| Machine | 701 / 17 | 701 / 17 (unchanged) |
| Fresh logon-style environment (expanded machine + user) | n/a | 1,400 |

Verified in a fresh `cmd.exe`: `hostname` and `dotnet` resolve; `agenttrace`, `dotnet-autoformat` and `dotnet-hygiene` resolve from `%WORKBENCH_HOME%\bin` and run.

**Deployment identity.** Workbench revision recorded at session entry: `f2c7991f9b186f2ae644c706e9f6f613b7e77424-20261205T100816Z-c568bd93`. Not re-verified with `--build-info` in the final shell, where `WORKBENCH_REVISION` was unset.

**Autoformat and trace.**
- Managed policy: `5f8ff01`.
- Normalization of 21 tracked C# files: `1400a59`. `tests/package-smoke/consumer-program.cs` is excluded because it is not owned by an SDK project.
- Regression: Autoformat's unused-using removal deleted `using BlazorFlowGraph.Protocol;` from `samples/LargeGraphStress/SyntheticGraphGenerator.cs`, and the sample stopped compiling. The sample is outside `eng/check.ps1`, so the gate did not catch it. Accepted workaround: restore the using after formatting and before final build validation (`5e6c3b8`). Autoformat, its policy, file eligibility and the build gate are unchanged; the workbench defect is tracked separately.
- AgenTrace: invocation-level only, per the clarification. No tracing code is in the repository. Coverage is incomplete through agent failure, not tool limitation; see the gaps recorded below.

**Sample registry validation (negative evidence).** Previously unexecuted; run for this closeout with the existing validator (`tooling/scripts/validate-samples-registry.ps1`), no samples started, actual registry unmodified:

| Input | Exit | Diagnostic |
|---|---|---|
| `samples/SAMPLES.json` (real registry, positive control) | 0 | "Sample registry validation passed" |
| Disposable fixture with duplicate port | 1 | `Duplicate port 5101: 'minimal-viewer' and 'incremental-updates'.` and a launchSettings binding mismatch for `incremental-updates` |
| Disposable fixture with missing project | 1 | `Entry 4 projectPath does not exist: samples/DoesNotExist/DoesNotExist.csproj`; registry entry pointing to missing project |

**AgenTrace evidence (`agenttrace report --session M0012`).**
- Observed window: 2026-12-05T20:45:52Z to 23:22:20Z (02:36:28). Command coverage 00:14:17.790 across 24 paired commands, all by actor `implementer`. 8 commands reported failed or interrupted. Declared-operation coverage 0. Unattributed observed gaps 02:22:10.290. The report states that all activity is agent-reported and that durations are UTC differences between separate CLI calls.
These gaps are agent tracing failures, not limitations of AgenTrace. Tracing engineering command invocations was the implementing agent's responsibility, and it was not carried out completely.
- Gap 1 (agent failure): the trace was not started at session entry, so activity before 20:45:52 (session entry, baseline and the earliest commits) is outside the recorded window.
- Gap 2 (agent failure): after the failed `eng/samples.ps1 -Detach` at 21:11:47, the agent stopped wrapping engineering commands in `agenttrace command start/end` until the stop annotation at 23:22:20. The LargeGraphStress repair, the sample lifecycle and index checks, release-check and package smoke, the prepare-release and publish dry-run checks, the E2E pass and the workstation PATH correction are therefore not in the trace. The cause of the stop (a tooling fault or an omitted wrap) has not been established from the transcript.
- Gap 3 (consequence of 1 and 2): only commands wrapped by `agenttrace command start/end` appear, so any unwrapped invocation is invisible.
- These events were not reconstructed. Their results are carried by the command table and the ledger, which record actual results. The trace must not be presented as complete evidence of the session.

**Windows commands executed (final state, on `planning/M0012-windows-local-rebaseline`).**

| Command / check | Result |
|---|---|
| `eng/check.ps1` (on `5e6c3b8`) | Pass |
| `eng/release-check.ps1 -Version 0.0.0-local` | Pass (non-publishing) |
| `eng/package-smoke.ps1 -Version 0.0.0-local` | Pass after two script fixes (`7999fbd`) |
| `eng/package-smoke.ps1 -Version 9.9.9-missing` (negative) | Exit 1, names every missing artifact |
| `eng/prepare-release.ps1 -Tag v1.2.3` (malformed) | Rejected (format) |
| `eng/prepare-release.ps1 -Tag v1.2.3.4` on this branch | Rejected: commit not reachable from `origin/main` (checked on a clean tree); no tag created |
| `eng/publish.ps1 -Version 0.0.0-local -DryRun` (no `NUGET_API_KEY`) | Selected 5 packages, nothing pushed |
| `eng/samples.ps1 -DryRun` / `-Detach` | Pass: all seven ready on 127.0.0.1:5100–5106 |
| `eng/samples.ps1 -Detach` repeated | No-op |
| Occupied port (disposable listener on 5103) | `-Detach` exits 1 before any launch; listener survives |
| Partial failure (owned `layout-playground` tree killed) | `-Detach` exits 1 naming the six owned survivors; `-Stop` cleans the rest; all ports released |
| Foreground (one owned child killed) | Launcher exits 1; all ports released; state removed |
| `-Stop` | Pass; state cleared |
| Browser check of every index link (real Chromium) | 7 of 7 pass (HTTP 200, rendered content); MinimalViewer shows 6 SVG nodes |
| Served bundle | `dataflow-visualizer.js` SHA256 `C946AED4…AB20` matches host output |
| `eng/e2e.ps1` (unmodified) after the workstation correction | Pass: 1 test passed; MinimalViewer SVG rendered in real Chromium via the Playwright `webServer` |
| `eng/e2e.ps1` before the correction | Failed before any test ran: `cmd.exe` could not resolve external programs (PATH length) |

**E2E blocker (AC-04), resolved.** Playwright's `webServer` runs its command through `cmd.exe`. The user PATH had exceeded the 8,191-character limit `cmd.exe` accepts, so `cmd.exe` expanded `%PATH%` to nothing and could not resolve external programs. After the workstation correction, the repository gate needed no change; no test infrastructure was redesigned. The earlier per-process trim was diagnostic only and is superseded by the passing run above.

**Running processes.** Shells and agent processes started before the correction still hold the old environment (PATH 8,923 characters). They must be restarted to inherit the corrected user environment.

**Fixes made during qualification.**
- `eng/package-smoke.ps1`: `dotnet add --source local-candidate` resolved as a folder path. The explicit `--source` was dropped; the generated `NuGet.Config` mapping now drives resolution.
- The smoke consumer never restored Projection or Semantics, which the expected-package check requires. It now references them explicitly. The smoke consumer's code is unchanged.

**Residual risks.**
- Autoformat may strip the restored using again; the samples are outside the build gate. Both are open; the workbench defect is tracked separately.
- Autoformat does not cover `tests/package-smoke/consumer-program.cs` or Razor files.
- Release qualification passes locally only; no public release is qualified, and no publish or tag was run.

**Deferred.** Publication, tag creation, and actual release qualification for a future release candidate.

## Correction (baseline `70137e6`)

Scope: publication version safety (AC-05), sample process ownership (AC-03), restore prerequisites for the sample and browser commands (AC-01, AC-03, AC-04), and the durable AgentTrace clarification (AC-02). Earlier evidence above is preserved. Trace session `M0012`, actor `correction`. Workbench deployment pinned to `f2c7991f9b186f2ae644c706e9f6f613b7e77424-20261205T100816Z-c568bd93`; `agenttrace` and `dotnet-autoformat` / `dotnet-hygiene` report the same deployment identity.

**Publication (`eng/publish.ps1`).**
- Default release tag is `v` plus the original four-segment version (`1.2.3.0` gives `v1.2.3.0`), not the normalized package version.
- An explicit `-Tag` must equal `v<Version>` exactly; a mismatch fails before any other work.
- The ID and version of all five selected artifacts are read from their nuspecs and checked before any push. `Read-NupkgIdentity` in `eng/common.ps1` provides the check.
- Eleven disposable-fixture cases (`scratchpad\publish-fixtures`): matching and mismatching tags, trailing-zero normalization, a missing artifact, a wrong package ID, and an unnormalized metadata version. The no-key real runs stopped before any push. Nothing was published and no tag was created.

**Sample lifecycle (`eng/samples.ps1`).**
- Ownership is exact: PID plus the recorded start ticks. The two-second tolerance is removed.
- Termination is confirmed by exact identity. `-Stop` clears state only when every owned process is confirmed gone; otherwise it keeps the records and fails.
- A failed detached-state write stops the launched processes and fails the command. Start identity is captured immediately after each launch.
- The repository path is quoted explicitly for `dotnet run`, so paths with spaces work.
- `eng/restore.ps1` runs before `eng/build.ps1`. The dry run prints the actual sequence and performs no restore, build or launch.

**Restore prerequisites (`eng/samples.ps1`, `eng/e2e.ps1`).** Both call `eng/restore.ps1` before `eng/build.ps1`, keeping the restore-before-build contract.

**Workbench contract.** `docs/engineering/workbench.md` and `.guide/extensions/dotnet-ai-workbench/EXTENSION.md` now state that the agent operates AgentTrace directly, traces engineering command invocations (not their internal steps), that engineering tooling works without AgentTrace, that no repository-owned tracing wrappers exist, and that local traces stay ignored by Git. The upstream Workbench repository and the pinned guide snapshot are unchanged.

**Focused verification (disposable checkouts, tracked files only, paths containing spaces, no `bin`, `obj` or `node_modules`).**

| Check | Result |
|---|---|
| Publication fixtures (11 cases) | All behaved as specified (see above) |
| `eng/samples.ps1 -DryRun` (unrestored checkout) | Exit 0; no restore, build or output created |
| `eng/samples.ps1 -Detach` (unrestored checkout) | Exit 0; all seven samples and the index return HTTP 200 |
| `eng/samples.ps1 -Detach` repeated | No-op, exit 0 |
| `eng/samples.ps1 -Stop` with one recorded start time off by one tick | Six owned processes stopped and confirmed; the mismatched one was left running and reported as not owned, as designed. Its PID was then stopped manually as test cleanup |
| `eng/samples.ps1 -Detach` with the state path blocked by a directory | Exit 1 with the state-write error; all sample ports released; blocker removed |
| `eng/e2e.ps1` from a fresh unrestored checkout, first attempt | Failed before any test ran: the shell still held the pre-correction PATH (8,923 characters), which exceeds the `cmd.exe` limit. The failure is recorded as an environment failure, not a code result |
| `eng/e2e.ps1` from a fresh unrestored checkout, retry in a process with the registry PATH (1,400 characters) | Exit 0; restore ran first; 1 test passed (8.0s) |
| Parse check of `eng/publish.ps1`, `eng/samples.ps1`, `eng/e2e.ps1`, `eng/common.ps1` | All parse |

**Not exercised.** A real `taskkill` failure (the termination-failure branch) was not induced. The foreground mode was not re-run after these edits; its previous evidence stands. `eng/check.ps1` and the full migration were not rerun, as the correction did not require them.

**Formatting.** Autoformat and Biome: not applicable. The correction changed PowerShell and Markdown only, with no C# or TypeScript changes. Autoformat was not initialized or normalized again. The accepted LargeGraphStress using-directive repair remains in place, and the underlying Autoformat defect remains out of scope.

**AgentTrace coverage for the correction session.**
- Recorded: every engineering command invocation, every fixture and publication case, the disposable checkout copies, the taskkill cleanup, and both E2E runs. Each has an exact start and end, with the real exit code.
- Failure marked: the first fixture generation ran before its start record was accepted, because the command omitted `--repo`. This is marked as a gap in the trace.
- Paired across calls: the state-write failure launch was started in one call and run in a later call. The start and end are paired by identical text, so the recorded duration spans both calls.
- Not recorded as commands: inline inspections (port probes, the process PATH refresh, creating the blocking directory, log reads, `git status`). Their effects are described above.
- Historical gaps: the original session gaps remain as recorded above. They are accepted as agent execution failures, have not been reconstructed, and are not repeated here.

**Residual limitations.**
- Autoformat may strip the restored using again; the samples remain outside `eng/check.ps1`.
- Release qualification and publication remain deferred. Nothing was published or tagged.
- Any shell started before the PATH correction must be restarted to inherit the corrected user environment.

**Planner review disposition (2026-12-06).** Accepted with bounded local-development limitations: foreground cleanup logs unconfirmed termination without retaining ownership records or independently propagating a cleanup failure; detached termination confirms the recorded root process identity is gone but does not independently confirm every descendant has exited after a partial taskkill failure. These failure paths were not exercised on Windows. The owner authorized merge after review. No additional process-supervision infrastructure or correction round is required for M0012; revisit only if relevant to subsequent sample redesign. Historical trace gaps remain accepted agent execution failures, not reconstructed evidence.
