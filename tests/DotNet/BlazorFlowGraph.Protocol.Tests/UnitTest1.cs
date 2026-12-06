namespace BlazorFlowGraph.Protocol.Tests;

public class GraphContractsTests
{
    [Test]
    public async Task GraphNode_Equality_BasedOnValues()
    {
        GraphNode a = new(new NodeId("n1"), "Node A", "default");
        GraphNode b = new(new NodeId("n1"), "Node A", "default");

        await Assert.That(a).IsEqualTo(b);
    }

    [Test]
    public async Task GraphSnapshot_HoldsNodesAndEdges()
    {
        GraphNode node = new(new NodeId("n1"), "A", "type");
        GraphEdge edge = new(new EdgeId("e1"), new NodeId("n1"), new NodeId("n2"));
        GraphSnapshot snapshot = new(1, [node], [edge]);

        await Assert.That(snapshot.Nodes).Count().IsEqualTo(1);
        await Assert.That(snapshot.Edges).Count().IsEqualTo(1);
        await Assert.That(snapshot.Version).IsEqualTo(1);
    }

    [Test]
    public async Task NodeId_ToString_ReturnsValue()
=> await Assert.That(new NodeId("abc").ToString()).IsEqualTo("abc");

    [Test]
    public async Task GroupId_ToString_ReturnsValue()
=> await Assert.That(new GroupId("g1").ToString()).IsEqualTo("g1");

    [Test]
    public async Task GraphGroup_Equality_BasedOnValues()
    {
        var childIds = new[] { new NodeId("n1"), new NodeId("n2") };
        GraphGroup a = new(new GroupId("g1"), "Group A", "cluster", childIds);
        GraphGroup b = new(new GroupId("g1"), "Group A", "cluster", childIds);

        await Assert.That(a).IsEqualTo(b);
    }

    [Test]
    public async Task GraphSnapshot_WithGroups_HoldsGroups()
    {
        GraphNode node = new(new NodeId("n1"), "A", "type");
        GraphGroup group = new(new GroupId("g1"), "G", "cluster", [new NodeId("n1")]);
        GraphSnapshot snapshot = new(2, [node], [], [group]);

        await Assert.That(snapshot.Groups).Count().IsEqualTo(1);
        await Assert.That(snapshot.Groups![0].Id).IsEqualTo(new GroupId("g1"));
    }

    [Test]
    public async Task GraphSnapshot_DefaultGroups_IsNull()
    {
        GraphSnapshot snapshot = new(1, [], []);

        await Assert.That(snapshot.Groups).IsNull();
    }

    [Test]
    public async Task GraphSnapshot_DefaultProtocolVersion_IsOne()
    {
        GraphSnapshot snapshot = new(1, [], []);

        await Assert.That(snapshot.ProtocolVersion).IsEqualTo(1);
    }

    [Test]
    public async Task GraphDiff_WithGroupOperations_HoldsGroupOps()
    {
        GraphGroup group = new(new GroupId("g1"), "G", "cluster", []);
        GroupDiffOperation groupOp = new(DiffOperationType.Add, group);
        GraphDiff diff = new(0, 1, [], [], [groupOp]);

        await Assert.That(diff.ProtocolVersion).IsEqualTo(1);
        await Assert.That(diff.GroupOperations).Count().IsEqualTo(1);
        await Assert.That(diff.GroupOperations![0].Type).IsEqualTo(DiffOperationType.Add);
    }

    [Test]
    public async Task GraphDiff_DefaultGroupOperations_IsNull()
    {
        GraphDiff diff = new(0, 1, [], []);

        await Assert.That(diff.ProtocolVersion).IsEqualTo(1);
        await Assert.That(diff.GroupOperations).IsNull();
    }

    [Test]
    public async Task GraphDiff_ExplicitProtocolVersion_IsRespected()
    {
        GraphDiff diff = new(2, 0, 1, [], []);

        await Assert.That(diff.ProtocolVersion).IsEqualTo(2);
    }

    [Test]
    public async Task GraphViewState_Creation()
    {
        ViewportSnapshot viewport = new(10.0, 20.0, 1.5);
        GraphViewState state = new(viewport, [new GroupId("g1")], [new NodeId("n1")], new NodeId("n1"));

        await Assert.That(state.Viewport.X).IsEqualTo(10.0);
        await Assert.That(state.Viewport.Y).IsEqualTo(20.0);
        await Assert.That(state.Viewport.Scale).IsEqualTo(1.5);
        await Assert.That(state.ExpandedGroupIds).Count().IsEqualTo(1);
        await Assert.That(state.SelectedNodeIds).Count().IsEqualTo(1);
        await Assert.That(state.FocusedNodeId).IsEqualTo(new NodeId("n1"));
    }

    [Test]
    public async Task GraphViewState_DefaultFocusedNode_IsNull()
    {
        GraphViewState state = new(new ViewportSnapshot(0, 0, 1), [], []);

        await Assert.That(state.FocusedNodeId).IsNull();
    }

    [Test]
    public async Task NodeOverlay_Creation()
    {
        NodeOverlay overlay = new(new NodeId("n1"), "highlight");

        await Assert.That(overlay.NodeId).IsEqualTo(new NodeId("n1"));
        await Assert.That(overlay.Kind).IsEqualTo("highlight");
        await Assert.That(overlay.Data).IsNull();
    }

    [Test]
    public async Task EdgeOverlay_Creation()
    {
        EdgeOverlay overlay = new(new EdgeId("e1"), "active");

        await Assert.That(overlay.EdgeId).IsEqualTo(new EdgeId("e1"));
        await Assert.That(overlay.Kind).IsEqualTo("active");
        await Assert.That(overlay.Data).IsNull();
    }
}
