# Workflows

Hosted GitHub Actions CI and tag-triggered NuGet publishing have been removed. Local engineering commands remain the execution interface; see [Engineering](ENGINEERING.md). M0012 defines the target Windows-local migration and explicit local release preparation. Until implemented, the legacy Bash commands are the existing executable substrate.

Historical workflow files under docs/workflows describe the retired hosted model and are not current workflow authority. The planner will reconcile durable release and validation requirements into local engineering authority. No push or tag authorizes publication.
