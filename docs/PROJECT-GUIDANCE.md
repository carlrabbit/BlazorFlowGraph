# Project guidance

## Planning objectives

BlazorFlowGraph is a semantic dataflow visualization library, not a generic editor. Preserve the .NET semantic authority and browser-local visualization/interaction ownership defined in architecture and specs. Favor incremental comprehension and stable identity over feature breadth.

Development is agent-first, locally on Windows 11 using PowerShell 7, Git, .NET CLI and Bun. Visual Studio is not an execution prerequisite. No hosted CI or tag-triggered publishing. Keep the existing .NET 10 baseline for the migration; Workbench installation may separately require .NET 11.

Mandatory scoped Autoformat and AgentTrace recording are governed by the registered local planning extension and docs/engineering/workbench.md. Trace recording is not routine evaluation or a completion gate. Markdown is temporarily excluded from all formatting; do not adopt integrated Biome until separately authorized. Prefer a trusted local 80/20 workflow rather than enterprise deployment infrastructure.

Plan coherent agent-scale outcomes; resolve material design choices and validation boundaries before handoff. Preserve focused browser integration checks for browser behavior. Avoid creating additional generic process documentation or validation machinery without demonstrated value.

Historical product rationale is curated under docs/research/; operative architecture, behavior and decisions remain in their current authority layers. M0011 is proposed, not a commitment to implement next. Reassess the roadmap after local engineering migration and a review of actual product behavior.

The user confirmed on 2026-12-05 the same Windows 11 workstation, Workbench installation and baseline implementation model as the other current projects. Baseline metadata follows the Workbench project's ai-executed configuration; no more specific model ID is asserted. Workbench main records Windows 11/PowerShell as tested. Project-specific SDK, Bun, browser and execution checks remain a bounded preflight and milestone verification, not claims of existing BlazorFlowGraph Windows qualification.
