# Samples Engineering

## Purpose

Define canonical engineering command routing for repository samples.

## Canonical Command

```sh
eng/samples.ps1
```

For release-readiness validation, `eng/release-check.ps1 <version>` runs sample validation through:

```sh
eng/samples.ps1 --dry-run
```

## Authority

This document is authoritative for engineering sample command routing.

## Document Contract

Update this document when sample command behavior or release-check integration changes.
