using BlazorFlowGraph.Protocol;

namespace BlazorFlowGraph.Samples.Components.Pages.Examples;

public partial class Minimal
{
    private GraphSnapshot? _snapshot;

    protected override void OnInitialized()
    {
        // Static snapshot demonstrating the projection pipeline. "service-a" is the E2E anchor node.
        _snapshot = new GraphSnapshot(
            Version: 1,
            Nodes:
            [
                new GraphNode(new NodeId("service-a"), "Service A", "service"),
                new GraphNode(new NodeId("service-b"), "Service B", "service"),
                new GraphNode(new NodeId("service-c"), "Service C", "service"),
                new GraphNode(new NodeId("database"), "Database", "datastore"),
                new GraphNode(new NodeId("cache"), "Cache", "datastore"),
                new GraphNode(new NodeId("api-gateway"), "API Gateway", "gateway"),
            ],
            Edges:
            [
                new GraphEdge(new EdgeId("e1"), new NodeId("api-gateway"), new NodeId("service-a"), "routes to"),
                new GraphEdge(new EdgeId("e2"), new NodeId("api-gateway"), new NodeId("service-b"), "routes to"),
                new GraphEdge(new EdgeId("e3"), new NodeId("service-a"), new NodeId("database"), "reads"),
                new GraphEdge(new EdgeId("e4"), new NodeId("service-b"), new NodeId("database"), "reads"),
                new GraphEdge(new EdgeId("e5"), new NodeId("service-a"), new NodeId("cache"), "caches"),
                new GraphEdge(new EdgeId("e6"), new NodeId("service-b"), new NodeId("service-c"), "calls"),
            ]
        );
    }
}
