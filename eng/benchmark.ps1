# Benchmarks are expensive and are never part of the default validation path.
# No benchmark projects are configured in this repository. When benchmarks are added under benchmarks/,
# replace this diagnostic with: dotnet run --configuration Release --project benchmarks/BlazorFlowGraph.Benchmarks
[CmdletBinding()]
param()

[Console]::Error.WriteLine('No benchmark projects configured. See docs/engineering/windows-command-contract.md.')
exit 1
