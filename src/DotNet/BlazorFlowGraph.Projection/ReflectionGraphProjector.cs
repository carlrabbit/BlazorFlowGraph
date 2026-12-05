using BlazorFlowGraph.Protocol;
using BlazorFlowGraph.Semantics;

namespace BlazorFlowGraph.Projection;

/// <summary>
/// Projects a semantic model into a <see cref="GraphSnapshot"/>.
/// </summary>
public interface IGraphProjector
{
    /// <summary>
    /// Produces a graph snapshot from the provided semantic objects.
    /// </summary>
    public GraphSnapshot Project(IEnumerable<object> semanticObjects, int version = 0);
}

/// <summary>
/// Default implementation of <see cref="IGraphProjector"/> that uses
/// reflection to discover <see cref="SemanticNodeAttribute"/> annotations.
/// </summary>
public sealed class ReflectionGraphProjector : IGraphProjector
{
    /// <inheritdoc />
    public GraphSnapshot Project(IEnumerable<object> semanticObjects, int version = 0)
    {
        List<GraphNode> nodes = new();
        List<GraphEdge> edges = new();
        List<GraphGroup> groups = new();

        var objectList = semanticObjects as IList<object> ?? semanticObjects.ToList();

        // Build a stable id lookup so group membership can reference node ids.
        Dictionary<object, NodeId> objectIds = new(ReferenceEqualityComparer.Instance);

        foreach (var obj in objectList)
        {
            var type = obj.GetType();

            var nodeAttr = type.GetCustomAttributes(typeof(SemanticNodeAttribute), inherit: true)
                               .OfType<SemanticNodeAttribute>()
                               .FirstOrDefault();

            if (nodeAttr is null)
            {
                continue;
            }

            NodeId nodeId = new(RuntimeHelpers.GetHashCode(obj).ToString("x8"));

            objectIds[obj] = nodeId;

            var label = nodeAttr.Label ?? type.Name;

            nodes.Add(new GraphNode(nodeId, label, nodeAttr.Kind));

            foreach (var prop in type.GetProperties())
            {
                var edgeAttr = prop.GetCustomAttributes(typeof(SemanticEdgeAttribute), inherit: true)
                                   .OfType<SemanticEdgeAttribute>()
                                   .FirstOrDefault();

                if (edgeAttr is null)
                {
                    continue;
                }

                var target = prop.GetValue(obj);

                if (target is null)
                {
                    continue;
                }

                NodeId targetId = new(RuntimeHelpers.GetHashCode(target).ToString("x8"));
                EdgeId edgeId = new($"{nodeId.Value}->{targetId.Value}");

                edges.Add(new GraphEdge(edgeId, nodeId, targetId, edgeAttr.Label));
            }
        }

        foreach (var obj in objectList)
        {
            var type = obj.GetType();

            var groupAttr = type.GetCustomAttributes(typeof(SemanticGroupAttribute), inherit: true)
                                .OfType<SemanticGroupAttribute>()
                                .FirstOrDefault();

            if (groupAttr is null)
            {
                continue;
            }

            List<NodeId> childIds = new();

            foreach (var prop in type.GetProperties())
            {
                var value = prop.GetValue(obj);

                if (value is null)
                {
                    continue;
                }

                if (objectIds.TryGetValue(value, out var childId))
                {
                    childIds.Add(childId);
                    continue;
                }

                // Support collection properties containing annotated nodes.
                if (value is System.Collections.IEnumerable enumerable)
                {
                    foreach (var item in enumerable)
                    {
                        if (item is not null && objectIds.TryGetValue(item, out var itemId))
                        {
                            childIds.Add(itemId);
                        }
                    }
                }
            }

            GroupId groupId = new(RuntimeHelpers.GetHashCode(obj).ToString("x8"));
            var label = groupAttr.Label ?? type.Name;

            groups.Add(new GraphGroup(groupId, label, groupAttr.Kind, childIds));
        }

        return new GraphSnapshot(version, nodes, edges, groups.Count > 0 ? groups : null);
    }
}
