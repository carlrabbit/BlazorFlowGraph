# NuGet packaging and publishing

Five reusable packages: BlazorFlowGraph.Protocol, BlazorFlowGraph.Semantics, BlazorFlowGraph.Projection, BlazorFlowGraph.Diffing, BlazorFlowGraph.Blazor. The server host is not packed. Preserve central metadata, symbols and consumer README mapping. The migration replaces hosted publication with explicit local operations; a tag or push does not publish.

Local commands, see [Windows command contract](docs/engineering/windows-command-contract.md#local-packaging-and-release):

```powershell
pwsh -File eng/package.ps1 -Version 0.0.0-local          # candidates in artifacts/nuget
pwsh -File eng/package-smoke.ps1 -Version 0.0.0-local   # isolated consumer validation
pwsh -File eng/release-check.ps1 -Version 0.0.0-local    # non-publishing qualification
pwsh -File eng/publish.ps1 -Version 1.2.3.4 -DryRun      # selection only; nothing is pushed
```

Retain the vX.X.X.X release tag convention. Local candidate qualification does not publish or create tags. `eng/prepare-release.ps1` validates a tag against `origin/main` without mutating tags. Publication requires an operator-provided `NUGET_API_KEY` in the local environment and is run only through `eng/publish.ps1` for a separately authorized release.
