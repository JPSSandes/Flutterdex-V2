import 'pokemon_resumo.dart';

class PaginaPokemons {
  final List<PokemonResumo> itens;
  final bool temMais;

  const PaginaPokemons({required this.itens, required this.temMais});

  factory PaginaPokemons.fromJson(Map<String, dynamic> json) {
    final lista = json['itens'] as List<dynamic>;
    return PaginaPokemons(
      itens: lista.map((item) => PokemonResumo.fromJson(item)).toList(),
      temMais: json['tem_mais'],
    );
  }
}
