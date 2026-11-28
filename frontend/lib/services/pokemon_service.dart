import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pagina_pokemons.dart';
import '../models/pokemon.dart';
import 'api_config.dart';

class PokemonService {
  Future<PaginaPokemons> buscarPagina({
    int pagina = 1,
    int tamanho = 10,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.urlBase}/api/pokemons?pagina=$pagina&tamanho=$tamanho',
    );

    final resposta = await http.get(url);

    if (resposta.statusCode != 200) {
      throw Exception('A API respondeu com erro ${resposta.statusCode}.');
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    return PaginaPokemons.fromJson(dados);
  }

  Future<Pokemon> buscarPorId(int id) async {
    final url = Uri.parse('${ApiConfig.urlBase}/api/pokemons/$id');
    final resposta = await http.get(url);

    if (resposta.statusCode != 200) {
      throw Exception('A API respondeu com erro ${resposta.statusCode}.');
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    return Pokemon.fromJson(dados);
  }
}
