using System.Text.Json;
using Flutterdex.Api.Models;

namespace Flutterdex.Api.Data;

public static class DadosIniciais
{
    private class ArquivoPokemons
    {
        public List<Pokemon> Pokemons { get; set; } = new();
    }

    public static void Carregar(AppDbContext banco, string caminhoJson)
    {
        if (banco.Pokemons.Any())
        {
            return;
        }

        var texto = File.ReadAllText(caminhoJson);

        var opcoes = new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower
        };

        var arquivo = JsonSerializer.Deserialize<ArquivoPokemons>(texto, opcoes)
            ?? throw new InvalidOperationException("pokemons.json está vazio.");

        foreach (var pokemon in arquivo.Pokemons)
        {
            pokemon.Imagem = Path.GetFileName(pokemon.Imagem);
        }

        banco.Pokemons.AddRange(arquivo.Pokemons);
        banco.SaveChanges();
    }
}