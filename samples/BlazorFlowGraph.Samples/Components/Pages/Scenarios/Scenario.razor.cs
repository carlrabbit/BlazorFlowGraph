using Microsoft.AspNetCore.Components;
using BlazorFlowGraph.Samples.Fixtures;

namespace BlazorFlowGraph.Samples.Components.Pages.Scenarios;

public partial class Scenario
{
    [Parameter]
    public string Id { get; set; } = string.Empty;

    private ReviewScenario? _scenario;
    private string _title = "Review scenario";
    private string _purpose = "Reproducible live graph fixture.";

    protected override void OnParametersSet()
    {
        _scenario = ReviewScenarios.Find(Id);
        _title = _scenario?.Title ?? "Unknown scenario";
        _purpose = _scenario?.Purpose ?? "No review scenario is registered under this identifier.";
    }
}
