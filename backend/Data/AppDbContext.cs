using Flutterdex.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Flutterdex.Api.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> opcoes) : base(opcoes)
    {
    }

    public DbSet<Pokemon> Pokemons => Set<Pokemon>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Pokemon>(pokemon =>
        {
            pokemon.Property(p => p.Id).ValueGeneratedNever();

            pokemon.OwnsOne(p => p.Evolucao);
            pokemon.OwnsOne(p => p.Batalha);
        });
    }
}