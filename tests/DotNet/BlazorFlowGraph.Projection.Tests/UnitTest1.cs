using BlazorFlowGraph.Semantics;

namespace BlazorFlowGraph.Projection.Tests;

[SemanticNode(Label = "Service A", Kind = "service")]
public class ServiceA
{
    [SemanticEdge(Label = "calls")]
    public ServiceB? Dependency
    {
        get; set;
    }
}

[SemanticNode(Label = "Service B", Kind = "service")]
public class ServiceB
{
}

[SemanticGroup(Label = "My Group", Kind = "cluster")]
public class ServiceGroup
{
    public ServiceA? MemberA
    {
        get; set;
    }

    public ServiceB? MemberB
    {
        get; set;
    }
}

public class ReflectionGraphProjectorTests
{
    private readonly ReflectionGraphProjector _projector = new();

    [Test]
    public async Task Project_SemanticObjects_ProducesNodes()
    {
        ServiceA a = new();
        ServiceB b = new();

        a.Dependency = b;

        var snapshot = _projector.Project([a, b], version: 1);

        await Assert.That(snapshot.Nodes).Count().IsEqualTo(2);
        await Assert.That(snapshot.Version).IsEqualTo(1);
    }

    [Test]
    public async Task Project_SemanticEdge_ProducesEdge()
    {
        ServiceA a = new();
        ServiceB b = new();

        a.Dependency = b;

        var snapshot = _projector.Project([a, b]);

        await Assert.That(snapshot.Edges).Count().IsEqualTo(1);
    }

    [Test]
    public async Task Project_NonAnnotatedObject_IsIgnored()
    {
        var snapshot = _projector.Project([new object()]);

        await Assert.That(snapshot.Nodes).IsEmpty();
    }

    [Test]
    public async Task Project_NodeLabel_UsesAttributeLabel()
    {
        ServiceA a = new();
        var snapshot = _projector.Project([a]);

        await Assert.That(snapshot.Nodes[0].Label).IsEqualTo("Service A");
    }

    [Test]
    public async Task Project_NoGroupAnnotations_GroupsIsNull()
    {
        ServiceA a = new();
        ServiceB b = new();
        var snapshot = _projector.Project([a, b]);

        await Assert.That(snapshot.Groups).IsNull();
    }

    [Test]
    public async Task Project_SemanticGroup_ProducesGroup()
    {
        ServiceA a = new();
        ServiceB b = new();

        ServiceGroup group = new()
        {
            MemberA = a,
            MemberB = b
        };

        var snapshot = _projector.Project([a, b, group]);

        await Assert.That(snapshot.Groups).Count().IsEqualTo(1);
        await Assert.That(snapshot.Groups![0].Label).IsEqualTo("My Group");
        await Assert.That(snapshot.Groups[0].Kind).IsEqualTo("cluster");
    }

    [Test]
    public async Task Project_SemanticGroup_ChildIdsMatchMemberNodes()
    {
        ServiceA a = new();
        ServiceB b = new();

        ServiceGroup group = new()
        {
            MemberA = a,
            MemberB = b
        };

        var snapshot = _projector.Project([a, b, group]);

        await Assert.That(snapshot.Groups![0].ChildNodeIds).Count().IsEqualTo(2);
    }
}

