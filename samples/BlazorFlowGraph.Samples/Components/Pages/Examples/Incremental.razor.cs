using BlazorFlowGraph.Protocol;

namespace BlazorFlowGraph.Samples.Components.Pages.Examples;

public partial class Incremental
{
    private static readonly string[] NodeKinds = ["service", "datastore", "queue", "gateway"];

    private int _nextId = 4;
    private GraphSnapshot _snapshot = CreateInitialSnapshot(0);

    private void AddNode()
    {
        NodeId id = new($"node-{_nextId}");
        var label = $"Node {_nextId}";
        var kind = NodeKinds[(_nextId - 1) % NodeKinds.Length];

        _nextId++;

        var newNodes = _snapshot.Nodes
            .Append(new GraphNode(id, label, kind))
            .ToList();

        var newEdges = _snapshot.Edges.ToList();

        if (_snapshot.Nodes.Count > 0)
        {
            var sourceNode = _snapshot.Nodes[^1];

            newEdges.Add(
                new GraphEdge(
                    new EdgeId($"e-{sourceNode.Id.Value}-{id.Value}"),
                    sourceNode.Id,
                    id
                )
            );
        }

        _snapshot = new GraphSnapshot(_snapshot.Version + 1, newNodes, newEdges);
    }

    private void RemoveLastNode()
    {
        if (_snapshot.Nodes.Count == 0)
        {
            return;
        }

        var removedId = _snapshot.Nodes[^1].Id;
        var newNodes = _snapshot.Nodes.SkipLast(1).ToList();

        var newEdges = _snapshot.Edges
            .Where(e => e.SourceId != removedId && e.TargetId != removedId)
            .ToList();

        _snapshot = new GraphSnapshot(_snapshot.Version + 1, newNodes, newEdges);
    }

    private void Reset()
    {
        _nextId = 4;
        _snapshot = CreateInitialSnapshot(_snapshot.Version + 1);
    }

    private static GraphSnapshot CreateInitialSnapshot(int version)
    {
        GraphNode gateway = new(new NodeId("node-1"), "API Gateway", "gateway");
        GraphNode service = new(new NodeId("node-2"), "Orders Service", "service");
        GraphNode datastore = new(new NodeId("node-3"), "Orders DB", "datastore");

        return new GraphSnapshot(
            version,
            [gateway, service, datastore],
            [
                new GraphEdge(new EdgeId("e-node-1-node-2"), gateway.Id, service.Id, "routes"),
                new GraphEdge(new EdgeId("e-node-2-node-3"), service.Id, datastore.Id, "writes"),
            ]
        );
    }
}
