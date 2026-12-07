# Workbench execution contract

## Ordinary execution

Use the operator-installed default .NET AI Workbench and existing embedded skills (skill show if needed). Ordinary product work requires no deployment pinning, build-info comparisons, skill synchronization, tool installation/update or environment changes. Operator owns installation and hooks. No mandatory Hygiene pass.

## AgentTrace — recording, not routine evaluation

Use native hooks for Claude Code and Codex where installed and trusted by the operator. They record commands, operations and lifecycle automatically using native identities; do not duplicate them with manual events or milestone session keys. If hooks are known unavailable or runtime unsupported, directly use the manual procedure in the installed dotnet-agenttrace skill: milestone ID as session key, implementer actor (distinct concurrent actors); start before implementation, record actual commands/outcomes, stop on complete or blocked, pause on intentional pause; --repo actual repository path if needed. No tracing wrappers, scripts, custom hooks or product dependencies. Engineering commands remain independent of AgentTrace.

Recording is a session operation, not a deliverable or acceptance gate. Do not routinely run hooks status, sessions, report, export, coverage analysis or require session/deployment identity in completion notes. Inspect traces only on explicit request or for a concrete diagnostic need. Known recording failure: report once and continue authorized product work. Do not reconstruct events or repeat work solely for tracing. Keep .agenttrace/sessions/ ignored. No hook registration or capture-policy changes in ordinary milestones. Manual external-operation annotations optional.

## Autoformat

Autoformat remains mandatory for authorized changed C# source. Built-in Razor formatting is available in newer Workbench builds; use for explicitly authorized changed Razor files when supported by the installed default and specified in the milestone. Standalone project-local Biome 1.9.4 remains the TS/JS/JSON formatter/checker. Autoformat's integrated Biome requires explicit adoption and supported 2.6.x patch 10 or later; do not migrate or adopt it in ordinary milestones.

**Temporary Markdown exclusion (owner-directed 2026-12-07):** Never pass .md or .markdown files to Autoformat or Biome because the current integrated formatter can damage YAML front matter. Keep existing Biome 1.x files.ignore patterns "**/*.md" and "**/*.markdown"; do not use 2.x negated includes syntax on 1.x. Use explicit eligible source-file paths for Autoformat, not unscoped normalize or broad directory selection. Preserve Markdown except intentional author edits, including issue-template YAML front matter and guide files. If later explicitly authorized to adopt Biome 2.x, preserve exclusions via files.includes negative patterns "!**/*.md" and "!**/*.markdown" and verify effective exclusion before mixed formatting. Removal requires separately approved fix/verification.

For scoped normalization use clean committed checkpoint with valid HEAD; never stash/reset/discard unrelated work. Existing managed C# policy retained; if policy reconciliation is required, obtain permission for dotnet autoformat init, inspect and commit policy separately. No gratuitous reinit. Restore/build for semantic context as needed; use dotnet autoformat normalize <explicit source files> (or --no-restore after successful restore). Review resulting diff, repair actual regressions, then final affected-code validation. No check-only mode; do not invoke mutating Autoformat from check.ps1. Do not repeat normalization solely for reporting. Report actual formatting results and material defects; no routine tool evaluation.
