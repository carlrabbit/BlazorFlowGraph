using BlazorFlowGraph.Protocol;

namespace BlazorFlowGraph.Samples.Components.Pages.Workshops;

public partial class Layout
{
    private int _nodeCount = 8;
    private bool _useGroups = false;
    private int _version;
    private GraphSnapshot? _snapshot;

    protected override void OnInitialized() => Regenerate();

    private void Regenerate()
    {
        var count = Math.Clamp(_nodeCount, 1, 50);

        // Node kinds correspond to entries in the TypeScript defaultStyleTokens registry.
        // Each kind maps to a distinct visual style (fill, stroke, corner radius).
        string[] kinds = ["default", "service", "datastore", "gateway", "queue"];

        var nodes = Enumerable.Range(1, count)
            .Select(
                i => new GraphNode(
                    new NodeId($"n{i}"),
                    $"Node {i}",
                    kinds[(i - 1) % kinds.Length]
                )
            )
            .ToList();

        // Seed with _version for reproducibility within a session;
        // each click produces a different but stable topology.
        Random rng = new(_version);
        List<GraphEdge> edges = new();

        for (int i = 1; i < nodes.Count; i++)
        {
            var src = nodes[rng.Next(i)];
            var dst = nodes[i];

            edges.Add(
                new GraphEdge(
                    new EdgeId($"e{i}"),
                    src.Id,
                    dst.Id
                )
            );
        }

        // Optional groups: split nodes into two groups
        List<GraphGroup> groups = new();

        if (_useGroups && count >= 2)
        {
            var mid = count / 2;

            groups.Add(
                new GraphGroup(
                    new GroupId("g1"),
                    "Group A",
                    "group",
                    nodes.Take(mid).Select(n => n.Id).ToList()
                )
            );

            groups.Add(
                new GraphGroup(
                    new GroupId("g2"),
                    "Group B",
                    "group",
                    nodes.Skip(mid).Select(n => n.Id).ToList()
                )
            );
        }

        _snapshot = new GraphSnapshot(++_version, nodes, edges, groups.Count > 0 ? groups : null);
    }
}
