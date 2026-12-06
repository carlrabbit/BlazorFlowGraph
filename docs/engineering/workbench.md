# Workbench execution contract

## Environment and session entry

Use the operator-installed local deployment of carlrabbit/dotnet-ai-code-hygiene. No consumer tool manifest, vendored binaries or automatic installation/update. WORKBENCH_SOURCE and WORKBENCH_HOME are workstation environment configuration. From the repository, run & (Join-Path $env:WORKBENCH_SOURCE 'eng/use.ps1') to pin the active deployment. Record WORKBENCH_REVISION, deployment ID and source revision from dotnet autoformat --build-info and agenttrace --build-info; both must agree. Set the same WORKBENCH_REVISION in every independent shell. Missing tools or mismatch block required operations; report to the operator.

AgentTrace is operated directly by the implementing agent, not by repository tooling. Use the milestone ID as the trace session key (M0012 for the migration) with actor `implementer`; corrections and resumes reuse the milestone key with a distinct actor (for example `correction`). Start the session at session entry, before ordinary implementation activity: `agenttrace start --session <id> --actor <actor> --repo <repo>`.

Trace engineering command invocations, not their internal execution steps. For each invocation the agent runs, record `agenttrace command start --session <id> --actor <actor> --repo <repo> --command "<exact text>"` before execution, then `agenttrace command end` with identical text, the actual native exit code (`--exit-code <n>`) and `--status complete` or `--status failed`. Use operation start/end for relevant MCP or external operations. Do not trace the trace commands themselves. Use `--sensitive` on both events for sensitive commands and never include secrets in labels. Default JSONL storage `.agenttrace/sessions/` is ignored by Git and must not be committed.

Engineering tooling (`eng/*.ps1` and everything they invoke) must work independently of AgentTrace. Repository code, scripts and configuration contain no repository-owned tracing wrappers, helpers or instrumentation, and engineering commands never call AgentTrace.

Stop the session with `agenttrace stop --session <id> --actor <actor> --repo <repo>` on normal, paused or blocked exit, and record material failures and coverage limitations in the completion note. Record gaps honestly. A missing record is an agent execution failure; it is not reconstructed after the fact. Unexpected exits are not fabricated; resume with a new start and note the gap.

## Formatting

Autoformat is mandatory for C#; Biome remains mandatory for TS/JS. Razor markup is not covered; do not invent a replacement formatter. The initial migration authorizes repository-wide C# policy initialization and normalization of tracked product, sample and test C# files, including mechanical repairs necessary to retain compilation and behavior. Later milestones format only their authorized C# files/directories. Do not format unrelated user edits, generated output or vendored content.

Use a clean committed checkpoint with a valid HEAD. Never stash/reset/discard someone else's changes. Run dotnet autoformat init when initializing or repairing managed policy, inspect and commit that policy separately before normalization. Restore/build before normalization to provide semantic context; if build fails, resolve the failure first. Run dotnet autoformat normalize <authorized paths> --no-restore; with initial repository-wide adoption omit paths only after confirming the selection is within authorized scope. Inspect all edits and reported failures, repair formatting-induced compile errors without changing behavior. If repair invalidates formatting, checkpoint and repeat the affected operation. Commit reviewed formatting changes. Apply Biome formatting before final checks, preserving a clean checkpoint when Autoformat runs. Validate the final state, not the pre-format checkpoint.

Autoformat has no check-only mode. Do not call it from check.ps1 (which regenerates only the derived browser build artifact); do not keep dotnet format as a competing C# policy gate. Any required unavailable or failed operation must be resolved or reported as blocked, not waived. Trace is required even if formatting does not apply; formatting is conditional on C# changes or explicit initialization. No mandatory semantic Hygiene pass.

Record deployment identity, relevant formatting outcome and trace exit/coverage limitations in the milestone completion note. Trace reports remain local unless explicitly requested.
