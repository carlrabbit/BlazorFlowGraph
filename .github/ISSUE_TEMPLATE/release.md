---
name: Release
about: Plan or execute a release with explicit validation and publish controls.
title: "Release: "
labels: ["release"]
---

# Release

## Required Reading

- docs/TERMINOLOGY.md
- docs/GUARDRAILS.md
- docs/ENGINEERING.md
- docs/PUBLIC-DOCS.md
- docs/TBPS.md
- docs/tbps/release.md
- docs/tbps/public-documentation-update.md
- docs/WORKFLOWS.md
- relevant workflow specs

## Release Goal

Describe the purpose of the release.

## Included Milestones

List completed milestones included in the release.

## Required Validation

List required release validation (`eng/release-check.ps1 -Version <version>` and any additional checks).

## Long-Running Checks

List long-running tests or workflows that must be triggered explicitly.

## Public Documentation Impact

List required public documentation updates under `public-docs/` and release notes updates.

## Release Notes

Draft release notes or link to a release notes document.
