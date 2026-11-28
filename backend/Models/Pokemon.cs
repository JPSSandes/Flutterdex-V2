namespace Flutterdex.Api.Models;

public class Pokemon
{
    public int Id { get; set; }
    public string Nome { get; set; } = "";
    public string Imagem { get; set; } = "";
    public string Entrada { get; set; } = "";

    public Evolucao Evolucao { get; set; } = new();
    public Batalha Batalha { get; set; } = new();
}