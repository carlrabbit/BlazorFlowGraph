using System.Diagnostics;
using BlazorFlowGraph.Protocol;
using BlazorFlowGraph.Samples.Fixtures;

namespace BlazorFlowGraph.Samples.Components.Pages.Workshops;

public partial class Stress
{
    private int _nodeCount = 180;
    private double _edgeDensity = 0.020;
    private int _seed = 42;
    private int _version;
    private long _lastGenerationMs;
    private GraphSnapshot? _snapshot;

    protected override void OnInitialized() => Generate();

    private void Generate()
    {
        var stopwatch = Stopwatch.StartNew();

        _snapshot = SyntheticGraphGenerator.GenerateGraph(
            nodes: Math.Clamp(_nodeCount, 25, 400),
            edgeDensity: Math.Clamp(_edgeDensity, 0.001, 0.050),
            version: ++_version,
            seed: _seed
        );

        stopwatch.Stop();
        _lastGenerationMs = stopwatch.ElapsedMilliseconds;
    }

    private void ShuffleSeed()
    {
        _seed = Random.Shared.Next(1, 10_000);
        Generate();
    }
}
