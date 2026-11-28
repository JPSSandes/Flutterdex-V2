namespace Flutterdex.Api.Models;

public class Evolucao
{
    public int Estagio { get; set; }
    public bool Evolui { get; set; }

    public string? EvoluiPara { get; set; }
    public string? EvoluiuDe { get; set; }
    public string? Metodo { get; set; }
    public int? Nivel { get; set; }
    public string? Item { get; set; }
}