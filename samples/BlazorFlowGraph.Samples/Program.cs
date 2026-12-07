using BlazorFlowGraph.Diffing;
using BlazorFlowGraph.Projection;

// Single local sample host. Loopback HTTP on http://127.0.0.1:5100 unless --urls or ASPNETCORE_URLS is given.
// Loopback HTTP only: no HTTPS redirection, HSTS or production hosting.
var builder = WebApplication.CreateBuilder(args);

const string DefaultUrl = "http://127.0.0.1:5100";

if (builder.Configuration["urls"] is null)
{
    builder.WebHost.UseUrls(DefaultUrl);
}

builder.WebHost.UseStaticWebAssets();

builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();

builder.Services.AddSingleton<IGraphProjector, ReflectionGraphProjector>();
builder.Services.AddSingleton<IGraphDiffer, GraphDiffer>();

var app = builder.Build();

app.UseAntiforgery();

app.MapStaticAssets();

app.MapRazorComponents<BlazorFlowGraph.Samples.Components.App>()
    .AddInteractiveServerRenderMode();

app.Run();
