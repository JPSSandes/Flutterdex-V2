namespace Flutterdex.Api.Models;

public class Batalha
{
    public int Hp { get; set; }
    public int Ataque { get; set; }
    public int Defesa { get; set; }
    public int AtaqueEspecial { get; set; }
    public int DefesaEspecial { get; set; }
    public int Velocidade { get; set; }

    public List<string> Habilidades { get; set; } = new();
}