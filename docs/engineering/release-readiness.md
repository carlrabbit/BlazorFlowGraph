# Release Readiness

## Purpose

Define the non-publishing release validation gate for BlazorFlowGraph.

## Canonical Command

```sh
eng/release-check.ps1 <version>
```

## Required release-check sequence

`eng/release-check.ps1 <version>` runs, in order:

1. `eng/check.ps1`
2. release build (`eng/build.ps1`)
3. `eng/package.ps1 <version>`
4. `eng/package-smoke.ps1 <version>`
5. `eng/samples.ps1 --dry-run`
6. `eng/public-api.ps1`
7. `eng/public-docs.ps1`

## Notes

- Release check never publishes packages.
- Publication is a separate explicit operation (`eng/publish.ps1`) run by the operator after release-check on the same commit and version. Preparation (`eng/prepare-release.ps1`) is read-only with respect to tags and remotes.

## Authority

This document is authoritative for release-check command sequencing and scope.

## Document Contract

Update this document when release-check sequencing or validation scope changes.
