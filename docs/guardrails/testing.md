# Testing guardrails

Use the accepted milestone's risk-proportionate checks. Focused tests during iteration; comprehensive fast checks where relevant, not every small change. `eng/check.ps1` runs restore, build, fast tests, Biome and typecheck; see [command contract](../engineering/windows-command-contract.md). Linux Bash scripts have been retired.

Run real browser integration when relevant to the affected behavior and required by the milestone. Slow tests, benchmarks, package consumption and full release qualification are explicit, not routine fast checks. M0012 explicitly requires browser and local package verification because it changes those paths. Publication is separately authorized. Do not waive material required checks or substitute mocks for a required real boundary.
