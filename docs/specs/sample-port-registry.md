# Sample port registry

Authoritative registry: samples/SAMPLES.json, one entry per sample project, unique fixed HTTP ports 5100–5199; sample-index is 5100. Fields: id, name, description, projectPath, port, path. IDs unique and nonblank; paths point to existing sample csproj and URL path starts with /. Reject missing/extra projects, missing/invalid fields, duplicate IDs/ports, out-of-range ports, absent/wrong index. Validate before starting processes.

Implemented by M0012: launch profiles bind loopback on assigned ports; the explicit binding override is eng/samples.ps1 -BindHost. Validation command: tooling/scripts/validate-samples-registry.ps1. Keep registry and sample index aligned. See [sample launch](sample-workspace-launch.md) and [sample index](sample-index.md).
