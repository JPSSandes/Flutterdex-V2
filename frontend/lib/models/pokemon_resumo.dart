class PokemonResumo {
  final int id;
  final String nome;
  final String imagem;

  const PokemonResumo({
    required this.id,
    required this.nome,
    required this.imagem,
  });

  factory PokemonResumo.fromJson(Map<String, dynamic> json) {
    return PokemonResumo(
      id: json['id'],
      nome: json['nome'],
      imagem: json['imagem'],
    );
  }
}
