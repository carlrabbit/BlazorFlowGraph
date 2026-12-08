# Samples

This repository has one sample application: `samples/BlazorFlowGraph.Samples`. It is a single Blazor Web App using Interactive Server rendering per page, and it replaces the former multi-project sample set and its port registry.

## Running the sample host

From the repository root in PowerShell 7:

```powershell
pwsh -File eng/samples.ps1            # restores, builds, then runs the host in the foreground; Ctrl+C stops it
pwsh -File eng/samples.ps1 -DryRun    # prints the restore/build/run plan and URL without changing anything
```

The host listens only on loopback at **http://127.0.0.1:5100/**. If port 5100 is already in use, the launcher fails and leaves the existing listener alone.

## Routes

The gallery at `/` links to every page with ordinary full-document navigation.

| Category | Route | Content | Render path |
| --- | --- | --- | --- |
| Examples | `/examples/minimal` | Six-node minimal viewer | Live graph |
| Examples | `/examples/incremental` | Add, remove and reset a graph | Live graph |
| Examples | `/examples/semantic` | Annotated CLR model projection with inspection | Live graph |
| Scenarios | `/scenarios/{id}` | Reproducible review fixtures (`linear`, `branching`, `grouped`, `supporting-inputs`) | Live graph |
| Workshops | `/workshops/layout` | Node count, groups and regenerate | Live graph |
| Workshops | `/workshops/stress` | Seeded synthetic graph generator | Live graph |
| Workshops | `/workshops/theme` | Experimental theme editor with nine preview cards | Static themed SVG preview |

The theme workshop uses `renderSnapshotToSvg` with an explicit theme and visual state. Its cards are static previews, not live graphs, and the page labels them that way.

## Screenshot review pack

`eng/screenshots.ps1` drives the host in a fresh Chromium session and writes an 18-image review pack to `artifacts/screenshots/<run-id>/`, with a `README.md` manifest. A complete run also writes `artifacts/screenshots/<run-id>.zip`. Generated images and archives are ignored by Git and are not committed.

```powershell
pwsh -File eng/screenshots.ps1                    # full pack
pwsh -File eng/screenshots.ps1 -Scenario linear   # one scenario
```

The scenario IDs are `minimal`, `linear`, `branching`, `grouped`, `supporting-inputs`, `incremental`, `semantic`, `dense`, `path-context`, `diagnostics`, `themes`, `search-context`, `change-states` and `layout`. An unknown ID fails before anything starts. An incomplete run is marked `INCOMPLETE` in its manifest and exits nonzero with no ZIP.

Details: [sample host and review](docs/specs/sample-host-and-review.md) and [samples engineering](docs/engineering/samples.md).
