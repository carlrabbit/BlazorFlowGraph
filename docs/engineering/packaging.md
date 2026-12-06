# Packaging

## Purpose

Define canonical packaging behavior for BlazorFlowGraph NuGet artifacts.

## Canonical Command

```sh
eng/package.ps1 <version>
```

The command packs all `IsPackable` .NET projects into `artifacts/nuget`.

## Validation companions

- `eng/package-smoke.ps1 <version>` validates package consumption from local artifacts.
- `eng/release-check.ps1 <version>` executes package and release-readiness checks together.

## Authority

This document is authoritative for packaging command usage and output location.

## Document Contract

Update this document when packaging command behavior or package output conventions change.
