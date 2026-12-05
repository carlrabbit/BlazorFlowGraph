# NuGet packaging and publishing

Five reusable packages: BlazorFlowGraph.Protocol, BlazorFlowGraph.Semantics, BlazorFlowGraph.Projection, BlazorFlowGraph.Diffing, BlazorFlowGraph.Blazor. The server host is not packed. Preserve central metadata, symbols and consumer README mapping. The migration replaces hosted publication with explicit local operations; a tag or push does not publish.

See [M0012 Windows command contract](docs/engineering/windows-command-contract.md#local-packaging-and-release) for target preparation, packaging, smoke, release-check and publishing. Until migration is implemented, existing Bash scripts remain the legacy substrate, not an authorized automatic publishing path. Retain the vX.X.X.X release tag convention. Local candidate qualification does not publish or create tags. The operator provides a locally scoped NuGet API key only for a separately authorized publication.
