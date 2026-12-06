# Planning Extension — .NET AI Workbench

ID: dotnet-ai-workbench
Version: 0.1.0
Provenance: project-authored from user-approved adoption and Workbench operating instructions/CLI skills inspected at carlrabbit/dotnet-ai-code-hygiene (main observed at f2c7991f9b186f2ae644c706e9f6f613b7e77424). No upstream extension was found in the inspected tree.

## Applicability

All implementation and correction sessions require AgentTrace. Code-changing work requires Autoformat for C# in the authorized scope; TS retains Biome, Razor markup remains outside Autoformat coverage. Do not install tools automatically or introduce semantic Hygiene reviews as an additional gate.

## Workflow points

- Initialization: establish local Workbench availability, record deployment identity, configure ignored trace storage, initialize managed C# policy and review normalization in a clean checkpoint.
- Planning: resolve actual executor availability and scope, and reference docs/engineering/workbench.md in applicable milestones. Specify explicit entry, completion and exit ordering in the handoff and generated implementation/correction prompts.
- Implementation: pin deployment before work, start trace at session entry, record engineering command invocations and relevant external operations, apply Autoformat before final affected-code checks, inspect resulting diffs and repair defects within scope. AgentTrace is operated directly by the agent and traces invocations, not internal execution steps. Engineering tooling works without AgentTrace; repository-owned tracing wrappers, helpers or instrumentation are not permitted.
- Review: inspect reported tool revision, formatting scope/results, trace coverage and actual final validation. Do not infer completion from tool exit codes alone.
- Session exit: stop trace for complete, blocked or paused sessions; preserve truthful failure/coverage notes.
- Release: retain explicit authorization for publication; tracing never stores credentials.

Required unavailable tools block affected work; resolve with planning/operator rather than silently skipping. No extra evidence registry. Concrete execution details live in docs/engineering/workbench.md.
