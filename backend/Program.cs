using System.Text.Json;
using Flutterdex.Api.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services
    .AddControllers()
    .AddJsonOptions(opcoes =>
    {
        opcoes.JsonSerializerOptions.PropertyNamingPolicy =
            JsonNamingPolicy.SnakeCaseLower;
    });

builder.Services.AddDbContext<AppDbContext>(opcoes =>
    opcoes.UseNpgsql(builder.Configuration.GetConnectionString("Banco")));

var app = builder.Build();

using (var escopo = app.Services.CreateScope())
{
    var banco = escopo.ServiceProvider.GetRequiredService<AppDbContext>();
    banco.Database.EnsureCreated();

    var caminhoJson = Path.Combine(
        app.Environment.ContentRootPath, "Data", "pokemons.json");
    DadosIniciais.Carregar(banco, caminhoJson);
}

app.UseStaticFiles();

app.MapControllers();

app.Run();