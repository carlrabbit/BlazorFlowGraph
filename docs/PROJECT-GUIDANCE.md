# Project guidance

## Planning objectives

BlazorFlowGraph is a semantic dataflow visualization library, not a generic editor. Preserve the .NET semantic authority and browser-local visualization/interaction ownership defined in architecture and specs. Favor incremental comprehension and stable identity over feature breadth.

Development is agent-first, locally on Windows 11 using PowerShell 7, Git, .NET CLI and Bun. Visual Studio is not an execution prerequisite. No hosted CI or tag-triggered publishing. Keep the existing .NET 10 baseline for the migration; Workbench installation may separately require .NET 11.

Mandatory Autoformat and AgentTrace integration is governed by the registered local planning extension and docs/engineering/workbench.md. Prefer a trusted local 80/20 workflow rather than enterprise deployment infrastructure.

Plan coherent agent-scale outcomes; resolve material design choices and validation boundaries before handoff. Preserve focused browser integration checks for browser behavior. Avoid creating additional generic process documentation or validation machinery without demonstrated value.

Historical product rationale is curated under docs/research/; operative architecture, behavior and decisions remain in their current authority layers. M0011 is proposed, not a commitment to implement next. Reassess the roadmap after local engineering migration and a review of actual product behavior.

The baseline executor model has not yet been confirmed for this project; do not assume planner capability or declare substantive work ready until its actual execution and verification prerequisites are resolved.
