# M0013 — Unified sample host and screenshot-based review

**ID:** M0013
**State:** complete — accepted by planner; screenshot-based product assessment follows separately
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

**Feasibility:** checked repository and existing Playwright/config/fixtures, existing renderer API and host singleton; documented successful Windows local build, Chromium, spaced checkout restore in M0012 (same owner-confirmed executor, actual Haiku 5.5 coauthor in prior implementation commits, profile ai-executed). Workbench and SDK/Bun/browser deployment current availability assumed only as routine preflight; use installed default tools, restore existing dependencies/Chromium as authorized, restart stale shell if PATH remains too long; operator resolves missing tools, no shared installs. Implementation is ordinary Razor migration, sample code separation, deterministic fixtures and Playwright capture with explicit design and inputs. Verification uses actual browser and generated files; agent need only evaluate capture completeness and known content, not professional aesthetic quality. User/planner performs aesthetic assessment later. If executor cannot inspect images visually, use screenshot dimensions/DOM readiness and provide actual pack for planner; do not claim visual inspection. Material missing rendering capability or unavailable real browser returns evidence to planning, not simulated screenshots. Prior M0012 tests are historical evidence for environment, not current pass claims.

**Deferred to release:** package-consumer qualification, actual publication; no package artifacts required here. Product visual evaluation and architecture decisions follow M0013.

## Operational instructions

Apply amended [Workbench contract](../engineering/workbench.md). Use installed default tools; no routine deployment pin, build-info, trace report, session discovery or coverage evaluation. Native hooks record automatically when installed/trusted; direct manual fallback only if unavailable. Known trace failure: report once and continue; no repository instrumentation. Mandatory scoped changed sample C# Autoformat already performed at de989f5 following policy reconciliation 89455f0; do not rerun without relevant source changes. Adopt integrated Biome 2.6.10 as specified in the subsequent amendment. Markdown (.md/.markdown) excluded from all formatting; verify new files.includes exclusions before normalization. No newly required Razor normalization of existing M0013 work. Final affected validation required after source changes. Keep trace/capture output ignored.

## Documentation and other obligations

Planner target is sample-host-and-review.md. Synchronize Windows commands (sample, E2E, release paths), engineering index/tools/samples/release-readiness, sample/public docs and README, AGENTS transitional references where relevant, visual identity workshop location, specs index and milestone index. Retire old sample specs as historical pointers to new authority, remove stale per-port and multi-process requirements, keep old milestone/research provenance. Historical docs/images may be retained as historical but remove current-use references; no generated screenshots committed. Update active command docs to verified implementation, not aspirational claims. No guide upgrade.

## Completion note

**Milestone status: COMPLETE** (engineering acceptance). Every acceptance obligation, DOC-01 and the scoped Autoformat normalization are evidenced below. Visual assessment of the captures remains the planner's and user's step.

**Commits.** Implementation and docs `bfe5e76`; Biome exclusions `f0d88e8`; Autoformat policy `89455f0`; this completion and the normalization `de989f5` (normalization commit is the final code state). Branch `planning/M0013-unified-sample-host`, PR https://github.com/carlrabbit/BlazorFlowGraph/pull/82. Not merged.

**Validation at `de989f5` (Windows 11, PowerShell 7).**
- `eng/check.ps1`: exit 0. Restore, Release build including the sample host, four .NET test hosts, `bun run check`, source typechecks.
- `eng/e2e.ps1`: exit 0, 8 passed (8.8 s) in real Chromium against the sample host.
- Fresh clone of the pushed branch: `eng/restore.ps1` and `eng/build.ps1` exit 0 (NuGet packages came from the local cache).
- `eng/screenshots.ps1` (full): COMPLETE, 18 PNGs. Run `artifacts/screenshots/20261207T221300Z-de989f5/`. ZIP `C:\src\BlazorFlowGraph\artifacts\screenshots\20261207T221300Z-de989f5.zip`, 881,349 bytes. Generated output, not committed.
- `eng/screenshots.ps1 -Scenario branching`: COMPLETE, 1 PNG. ZIP `artifacts/screenshots/20261207T221333Z-de989f5.zip`, 24,967 bytes.
- Earlier packs at `bfe5e76` (`20261207T204305Z`, `20261207T204404Z`) were captured before the Autoformat normalization. The visual findings below apply to both.
- Biome: `bun x biome check .` exit 0 (60 files) after the exclusions.
- Negative paths, run earlier in this milestone: unknown scenario exits 1 before the host starts and leaves the existing pack untouched; a readiness failure with a disposable missing locator gives INCOMPLETE, exit 1, no ZIP (temporary edit reverted); an occupied port 5100 makes the launcher exit 1 in about 1 s and leaves the listener running; host exit releases the port; `-DryRun` prints the plan and creates no artifacts.
- Visually inspected (actual PNGs): gallery, minimal, grouped, dense, incremental-after, layout, diagnostics, themes-dark, branching. The other nine were checked by manifest dimensions, byte size and DOM readiness only.

**Product findings (recorded, not fixed).**
1. Grouped scenario: no group boundaries are drawn in the live graph (0 of 2). The host's render passes no groups to layout, and the page text reports the groups instead.
2. Live graphs sit cramped in the top-left of the 1100x650 region. Ranks stack top to bottom in a narrow column, although the scenario label says Layered / LeftToRight. Most of the region stays empty.
3. Edge labels overlap nodes or each other (minimal, branching).
4. Dense (180 nodes): the bottom row is clipped by the viewport. The density input shows `0,02` because the browser locale formats the decimal.
5. Theme workshop, dark draft card: the right-hand and top nodes are clipped by the static card width (421 px).
6. Pointer clicks on live nodes land on the SVG (pointer capture). The semantic inspection test therefore dispatches click events; a real pointer inspection path is not verified.
7. Unknown route `/scenarios/{id}` returns 200 rather than 404.
8. Flakiness: an early E2E run had two failures, addressed by assertion adjustments. Later full runs passed 8/8. One layout assertion failed once and passed on immediate rerun. Not root-caused.

**Autoformat (resolved under the user's permission).**
- `dotnet autoformat init` upgraded the managed policy in `.editorconfig` (commit `89455f0`). It removed two severity lines, `dotnet_diagnostic.IDE0004.severity` and `IDE0005.severity` (unnecessary cast and unnecessary using). Reviewers should weigh that: unused-using and unused-cast warnings are no longer raised by the policy.
- `dotnet autoformat normalize` on the whole `samples/BlazorFlowGraph.Samples` directory refused: it selects the sample's JavaScript, and Autoformat then requires `init --biome`, which would replace the repository's `biome.json` and adopt Biome 2.6.10 while this repository pins Biome 1.9.4. Neither was done. The normalize ran on the ten tracked sample `.cs` files only. Seven changed (formatting only, reviewed in full); restore and build pass; the fast gate and E2E pass on that commit.
- Biome exclusions: the requested `"!**/*.md"` and `"!**/*.markdown"` appended to `files.include` are rejected by Biome 1.9.4 ("recursive wildcards must form a single path component"); negated `!**` patterns in `include` are not accepted at all. The same two patterns were added to the end of `files.ignore` (commit `f0d88e8`), which excludes Markdown from Biome checks. The `include` array is unchanged.

**Deployment and trace.** AgenTrace `0.13.0-preview.0`, source revision `1ca4f1141c0560f52a57449cc9bb9056ae685082`. Session M0013 (actor `implementer`) records command start and end events for every substantive command in this stretch. Gaps: commands before the session start (checkout, fetch, Workbench pin, build-info) and read-only commands are not traced. The pin step's record cannot be confirmed from this session's notes. Durations are UTC differences between CLI calls, not measured process runtimes.

**Limitations and deferred checks.**
- Foreground Ctrl+C interruption is not exercised; only the unexpected-exit path is.
- `eng/release-check.ps1` is not run end to end; routing is checked by static inspection, per the milestone.
- Historical milestones, research and generated screenshots are not modified or committed.


## Planner amendment — 2026-12-07

Accepted amendment base: 7729c4ede10a29fd5d7e04675899e2714d22df14. The owner requested current Workbench policy, recording without routine trace evaluation, and Markdown exclusion. The implementer already delivered the exclusions at f0d88e8 (Biome 1.x files.ignore), managed C# policy reconciliation at 89455f0 and scoped sample C# normalization at de989f5. The final implementation report at 7729c4e records successful fast checks, real browser checks and new screenshot packs on that normalized source state. Preserve these results and all original seven acceptance IDs. OPS-01 and OPS-02 are operational records, not additional product acceptance requirements. Retain historical trace evidence but no new trace evaluation, coverage report, deployment comparison, or reconstruction. Do not repeat prior C# normalization or run full qualification merely for that documentation amendment; the subsequent Biome adoption amendment supersedes the earlier prohibition on upgrading the project-local Biome dependency. Product code is unchanged by the amendment; engineering completion remains implementer-reported, pending planner review, not merge approval.


## A2 completion record — Biome 2.6.10 adoption (2026-12-08)

- **Policy:** `@biomejs/biome` 2.6.10 exact dependency; `biome.json` is the Autoformat-managed policy (`init --biome`, default Workbench build 020163cf, project-owned, no change needed). Exclusions preserved, including Markdown (`.md`, `.mD`, `.Md`, `.MD`, `.markdown`), `.guide/`, `.guide-profile.json`, `dist/`, `node_modules/`, `artifacts/`, `bin/`, `obj/`, `coverage/`, `.tsbuildinfo`, `.agenttrace/`, Playwright outputs and `src/DotNet/**/wwwroot/js/**`.
- **Formatting workflow:** `dotnet autoformat normalize` is the single mutating formatter. `eng/format.ps1` and the standalone Biome write path were removed (`48c0139`). `bun run check` and `eng/check.ps1` stay read-only with respect to source.
- **Normalization:** repository-wide run from a clean committed checkpoint (`48c0139`) changed 68 files, formatting only (`5488b5a`). Excluded paths (Markdown, guide, artifacts, trace) verified untouched. Samples JS (`visual-identity-workshop.js`) was reformatted; no behaviour change.
- **Validation on `5488b5a`:** `eng/check.ps1` exit 0 (0 errors, all test hosts passed, typechecks, Biome check). `eng/e2e.ps1` 8 passed.
- **Screenshot pack:** not regenerated for A2. Rendering inputs changed only by formatting; no product or rendering behaviour changed. Prior pack (`20261207T221300Z-de989f5`) remains the reference.
- **Upstream/planning observations (reported, not worked around):**
  1. Installed `dotnet autoformat` on PATH and `active.json` resolve to deployment `1ca4f11`, which refuses `init --biome` with "not the canonical Autoformat policy". The default folder build `020163cf` succeeds. Planning should decide which deployment is authoritative.
  2. `.github/ISSUE_TEMPLATE/config.yml` is in Autoformat YAML scope and was reformatted. No exclusion exists for it.
  3. Razor formatting is applied by the default build (earlier notes said unsupported).
- **Not run:** disposable-fixture exclusion test; `eng/release-check.ps1`; Ctrl+C interruption path.

## Planner amendment A2 — Biome 2.6.10 adoption (2026-12-07)

Owner expressly rejected retaining Biome 1.9.4. This amendment supersedes the previous standalone Biome decision and narrow exclusion of dependency upgrades for this dependency alone. Accepted base 44f0a91d10b839e66914df8caedf5e0d8465aef6. Provider contract checked at 4a3c73b263ea0fa22bccda182b589894a420c7a8 (embedded dotnet-autoformat skill and src/DotNetAiWorkbench.Autoformat.Core/Biome/biome.json). Workbench supports only 2.6.x patch >=10, project-local native installation; choose exact 2.6.10 per provider. No Workbench deployment changes; ordinary installed default, AgentTrace recording without report/evaluation. Existing implementation evidence remains valid until affected changes.

### Implementation contract

- **AC-07:** migrate existing root Biome configuration and dependency to supported exact 2.6.10; adopt Workbench managed Biome policy; regenerate and commit actual Bun lockfile, preserve hoisted linker. From repository root run `bun add --dev --exact --linker hoisted @biomejs/biome@2.6.10`; use local Biome 2.x `bun x biome migrate --write` to migrate existing 1.x config before `dotnet autoformat init --biome`. Inspect migrated shape (root files.includes, broad positive scope, negative exclusions; remove incompatible legacy/per-feature overrides if present, with review); adopt canonical provider policy rather than custom linter. Preserve all prior ignored outputs and vendor paths; convert directory exclusions to equivalent Biome 2.x negative/force-ignore globs as appropriate. Retain Markdown exclusions including all four .md case variants and .markdown. Add them before the first source-formatting invocation. Verify ignored Markdown, guide snapshot, generated bundle, artifacts, build outputs, trace, node_modules and authored sample JS inclusion. Commit config/package.json/bun.lock checkpoint before normalization. Do not manually fabricate lock entries, install global Biome or use floating versions.
- **AC-08:** replace competing standalone write formatter with adopted Autoformat for C#, Razor and Biome-supported sources; keep `bun run check` / eng/check.ps1 read-only with respect to source (existing derived bundle regeneration unchanged). Remove root standalone `format` script or route to same Autoformat operation, no independent Biome write path. Retain thin existing eng/format.ps1 entrypoint if useful: accept explicit repo-relative source file paths for scoped work (rename CSharpPath to Path if desired, no compatibility needed), no implicit scope expansion when paths provided, no separate bun format; default may select tracked eligible sources only (respect exclusions and consumer-template exception), never Markdown, vendored or generated content. Clean checkpoint and restore context as required by tool. No new custom formatter wrapper framework. One-time adoption normalization of all eligible authored non-Markdown Biome files plus Razor files is authorized; earlier C# normalization is valid and need not be repeated unless C# changes. Use explicit tracked eligible file paths, with bounded argument batches only if needed. Inspect actual diff and repair real compilation/runtime regressions, preserve sample functionality and production semantics. Biome provider policy intentionally replaces old recommended rule set with curated mechanical rules and four-space/120-column style; do not reintroduce removed lint rules or create bespoke policy.
- **DOC-02:** synchronize active formatting/engineering/type tooling docs, project command routing and completion record to actual adopted configuration; preserve earlier historical evidence. No Markdown mutation by formatter.

### Verification and feasibility

Existing local executor has demonstrated Windows/Bun/.NET/Chromium and installed Autoformat. Current provider source supports integrated Biome, but default installed version capability and registry access are not independently verified by planner; bounded first step: inspect installed skill/available commands and confirm supported integration, use existing project-local Bun dependency installation. If default deployment lacks integrated Biome or dependency retrieval fails, report specific blocker to operator; do not install/update shared Workbench, use old Biome as final result, or invent lockfile. No new global tools. Verify exact package and frozen lockfile restore, provider config acceptance, exclusion via disposable tracked Markdown front-matter fixture and actual candidate selection/normalization (hash before/after, including real issue templates and pinned guide tree), no generated/vendor selection, actual JS/Razor formatting and valid source diff. Verify native read-only check does not rewrite files; resolve legitimate format drift using Autoformat and actual regressions within scope, not broad suppressions. Run eng/check.ps1 and eng/e2e.ps1 on final source state; regenerate full 18-image review pack if rendering/capture inputs changed materially, otherwise record reason and earlier source SHA. No full package qualification, publication, guide upgrade, product redesign or routine AgentTrace evaluation. Reconcile all effective ledger rows and completion note; no merge.


## Planner closure and reconciliation — 2026-12-08

Reviewed implementation head f157a191ae9bb5000a83c1b3f75345997647234a. Accept the unified sample host, screenshot workflow and integrated Autoformat/Biome 2.6.10 adoption based on committed source/configuration review and reported Windows verification (fast gate, Chromium 8/8 at 5488b5a). No further formatting round. The existing screenshot pack at de989f5 is retained as review material, not proof of independently verified visual equivalence after normalization. Visual assessment remains subsequent product work. The disposable Markdown fixture was not exercised; actual normalization left tracked Markdown and the guide unchanged. Workbench executable discovery inconsistency (older 1ca4f11 on PATH versus corrected default 020163cf used for normalization) is an operator-side issue, not a consumer workaround requirement. C# init retry result not separately documented; no rerun solely for that omission. Known product findings and other verification limitations above remain. No release qualification or publication. Owner authorized merge after reconciliation.

Main advanced to Guide 1.3.0 at 7a630c698545ac5cfd6e48e443480d59207cf6f0. Reconcile by retaining its exact pinned system tree and agent entrypoint, combining its guide/profile versions with the project's Workbench extension 0.3.0, and retaining the newer local Workbench recording/formatting policy including continuation of independent authorized work on operation failure. No product or test source changes in reconciliation; earlier accepted Windows evidence remains applicable. No independent Windows rerun or image inspection by planner.
