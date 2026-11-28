using Flutterdex.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Flutterdex.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PokemonsController : ControllerBase
{
    private readonly AppDbContext _banco;

    public PokemonsController(AppDbContext banco)
    {
        _banco = banco;
    }

    private string MontarUrlImagem(string arquivo)
    {
        return $"{Request.Scheme}://{Request.Host}/imagens/{arquivo}";
    }

    [HttpGet]
    public async Task<IActionResult> Listar(int pagina = 1, int tamanho = 10)
    {
        if (pagina < 1) pagina = 1;
        if (tamanho < 1) tamanho = 10;
        if (tamanho > 50) tamanho = 50;

        var total = await _banco.Pokemons.CountAsync();

        var registros = await _banco.Pokemons
            .OrderBy(p => p.Id)
            .Skip((pagina - 1) * tamanho)
            .Take(tamanho)
            .Select(p => new { p.Id, p.Nome, p.Imagem })
            .ToListAsync();

        var itens = registros.Select(p => new
        {
            p.Id,
            p.Nome,
            Imagem = MontarUrlImagem(p.Imagem)
        });

        return Ok(new
        {
            Total = total,
            Pagina = pagina,
            Tamanho = tamanho,
            TemMais = pagina * tamanho < total,
            Itens = itens
        });
    }

    [HttpGet("{id:int}")]
    public async Task<IActionResult> Obter(int id)
    {
        var pokemon = await _banco.Pokemons.FirstOrDefaultAsync(p => p.Id == id);

        if (pokemon == null)
        {
            return NotFound(new { Mensagem = "Pokémon não encontrado." });
        }

        return Ok(new
        {
            pokemon.Id,
            pokemon.Nome,
            Imagem = MontarUrlImagem(pokemon.Imagem),
            pokemon.Entrada,
            pokemon.Evolucao,
            pokemon.Batalha
        });
    }
}