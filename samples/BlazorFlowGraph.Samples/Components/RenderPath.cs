namespace BlazorFlowGraph.Samples.Components;

/// <summary>Truthful label for how a sample page draws its graph.</summary>
public enum RenderPath
{
    /// <summary>Interactive Server DataflowGraph component: the live runtime path.</summary>
    LiveGraph,

    /// <summary>Static themed SVG preview from renderSnapshotToSvg: not a live graph.</summary>
    StaticPreview,
}
