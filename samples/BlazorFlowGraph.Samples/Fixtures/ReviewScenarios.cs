using BlazorFlowGraph.Protocol;

namespace BlazorFlowGraph.Samples.Fixtures;

/// <summary>
/// A reproducible live review fixture: stable identifier, explicit topology and layout.
/// Immutable and shared; each page creates its own live state from this definition.
/// </summary>
public sealed record ReviewScenario(
    string Id,
    string Title,
    string Purpose,
    GraphSnapshot Snapshot,
    string LayoutStrategy,
    string LayoutDirection
);

/// <summary>Sample-only review fixtures for the /scenarios/{id} live pages.</summary>
public static class ReviewScenarios
{
    private const string Layered = "Layered";
    private const string LeftToRight = "LeftToRight";

    public static IReadOnlyList<ReviewScenario> All
    {
        get;
    } =
    [
        Linear(),
        Branching(),
        Grouped(),
        SupportingInputs(),
    ];

    public static ReviewScenario? Find(string id) => All.FirstOrDefault(s => s.Id == id);

    private static ReviewScenario Linear() => new(
        "linear",
        "Linear dataflow",
        "One chain of four stages; edge labels show routing, persistence and publication.",
        new GraphSnapshot(
            Version: 1,
            Nodes:
            [
                Node("ingest", "Ingest", "gateway"),
                Node("validate", "Validate", "service"),
                Node("store", "Store", "datastore"),
                Node("notify", "Notify", "queue"),
            ],
            Edges:
            [
                Edge("ingest", "validate", "routes"),
                Edge("validate", "store", "persists"),
                Edge("store", "notify", "publishes"),
            ]
        ),
        Layered,
        LeftToRight
    );

    private static ReviewScenario Branching() => new(
        "branching",
        "Branching dataflow",
        "Source fans out to orders and inventory, rejoins at settlement and exports.",
        new GraphSnapshot(
            Version: 1,
            Nodes:
            [
                Node("source", "Source", "gateway"),
                Node("orders", "Orders", "service"),
                Node("inventory", "Inventory", "service"),
                Node("settlement", "Settlement", "service"),
                Node("export", "Export", "queue"),
            ],
            Edges:
            [
                Edge("source", "orders", "routes"),
                Edge("source", "inventory", "routes"),
                Edge("orders", "settlement", "charges"),
                Edge("inventory", "settlement", "reserves"),
                Edge("settlement", "export", "emits"),
            ]
        ),
        Layered,
        LeftToRight
    );

    private static ReviewScenario Grouped() => new(
        "grouped",
        "Grouped subsystems",
        "Application group (first three nodes) and storage group (last two) with a crossing edge.",
        new GraphSnapshot(
            Version: 1,
            Nodes:
            [
                Node("front-door", "Front Door", "gateway"),
                Node("planner", "Planner", "service"),
                Node("executor", "Executor", "service"),
                Node("warehouse", "Warehouse", "datastore"),
                Node("audit", "Audit", "queue"),
            ],
            Edges:
            [
                Edge("front-door", "planner", "routes"),
                Edge("planner", "executor", "dispatches"),
                Edge("executor", "warehouse", "writes"),
                Edge("executor", "audit", "records"),
            ],
            Groups:
            [
                new GraphGroup(
                    new GroupId("application"),
                    "Application",
                    "group",
                    [new NodeId("front-door"), new NodeId("planner"), new NodeId("executor")]
                ),
                new GraphGroup(
                    new GroupId("storage"),
                    "Storage",
                    "group",
                    [new NodeId("warehouse"), new NodeId("audit")]
                ),
            ]
        ),
        Layered,
        LeftToRight
    );

    private static ReviewScenario SupportingInputs() => new(
        "supporting-inputs",
        "Supporting inputs",
        "Primary flow edges from A and B through the pipeline, with secondary context inputs and metrics.",
        new GraphSnapshot(
            Version: 1,
            Nodes:
            [
                Node("a", "A", "queue"),
                Node("b", "B", "queue"),
                Node("normalize", "Normalize", "service"),
                Node("transform", "Transform", "service"),
                Node("aggregate", "Aggregate", "service"),
                Node("export", "Export", "queue"),
                Node("schema", "Schema", "datastore"),
                Node("rules", "Rules", "datastore"),
                Node("reference", "Reference", "datastore"),
                Node("metrics", "Metrics", "datastore"),
            ],
            Edges:
            [
                Edge("a", "normalize", "flow"),
                Edge("b", "normalize", "flow"),
                Edge("normalize", "transform", "flow"),
                Edge("transform", "aggregate", "flow"),
                Edge("aggregate", "export", "flow"),
                Edge("schema", "normalize", "context"),
                Edge("rules", "transform", "context"),
                Edge("reference", "aggregate", "context"),
                Edge("export", "metrics", "context"),
            ]
        ),
        Layered,
        LeftToRight
    );

    private static GraphNode Node(
        string id,
        string label,
        string kind
    ) => new(new NodeId(id), label, kind);

    private static GraphEdge Edge(
        string source,
        string target,
        string label
    ) =>
        new(new EdgeId($"e-{source}-{target}"), new NodeId(source), new NodeId(target), label);
}
