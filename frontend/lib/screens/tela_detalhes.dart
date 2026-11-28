import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pokemon.dart';
import '../services/navegacao.dart';
import '../services/pokemon_service.dart';
import '../services/sessao.dart';

class TelaDetalhes extends StatefulWidget {
  final int id;

  const TelaDetalhes({super.key, required this.id});

  @override
  State<TelaDetalhes> createState() => _TelaDetalhesState();
}

class _TelaDetalhesState extends State<TelaDetalhes> {
  late Future<Pokemon> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = PokemonService().buscarPorId(widget.id);
  }

  void _tentarDeNovo() {
    setState(() {
      _futuro = PokemonService().buscarPorId(widget.id);
    });
  }

  AppBar _barraSimples(BuildContext context) {
    return AppBar(
      title: const Text('Detalhes'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.read<Navegacao>().voltar(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Pokemon>(
      future: _futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: _barraSimples(context),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: _barraSimples(context),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Não foi possível carregar o pokémon.\n\n'
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _tentarDeNovo,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return _DetalhesPokemon(pokemon: snapshot.data!);
      },
    );
  }
}

class _DetalhesPokemon extends StatelessWidget {
  final Pokemon pokemon;

  const _DetalhesPokemon({required this.pokemon});

  String _formatarNumero(int id) {
    return '#${id.toString().padLeft(3, '0')}';
  }

  String _comoEvolui() {
    final evolucao = pokemon.evolucao;
    if (evolucao.metodo == 'nivel') {
      return 'no nível ${evolucao.nivel}';
    }
    if (evolucao.metodo == 'amizade') {
      return 'com muita amizade';
    }
    if (evolucao.metodo == 'pedra') {
      return 'usando a ${evolucao.item}';
    }
    return '';
  }

  Widget _cartao(BuildContext context, String titulo, List<Widget> conteudo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...conteudo,
          ],
        ),
      ),
    );
  }

  Widget _linhaStatus(String nome, int valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(nome)),
          SizedBox(
            width: 36,
            child: Text(
              '$valor',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: valor / 255,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final evolucao = pokemon.evolucao;
    final batalha = pokemon.batalha;
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.read<Navegacao>().voltar(),
        ),
        actions: [
          Consumer<Sessao>(
            builder: (context, sessao, child) {
              if (!sessao.logado) {
                return const SizedBox.shrink();
              }

              final favorito = sessao.ehFavorito(pokemon.id);

              return IconButton(
                icon: Icon(favorito ? Icons.favorite : Icons.favorite_border),
                tooltip: favorito ? 'Remover dos favoritos' : 'Favoritar',
                onPressed: () => sessao.alternarFavorito(pokemon.id),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: cores.primaryContainer,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  Image.network(
                    pokemon.imagem,
                    width: 220,
                    height: 220,
                    errorBuilder: (context, erro, pilha) =>
                        const Icon(Icons.broken_image, size: 96),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatarNumero(pokemon.id),
                    style: TextStyle(color: cores.onPrimaryContainer),
                  ),
                  Text(
                    pokemon.nome,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cores.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _cartao(context, 'Pokédex', [Text(pokemon.entrada)]),
                  _cartao(context, 'Evolução', [
                    Text('Estágio ${evolucao.estagio} da linha evolutiva'),
                    if (evolucao.evoluiuDe != null)
                      Text('Evoluiu de: ${evolucao.evoluiuDe}'),
                    if (evolucao.evolui)
                      Text(
                        'Evolui para ${evolucao.evoluiPara} ${_comoEvolui()}',
                      )
                    else
                      const Text('Não evolui (forma final)'),
                  ]),
                  _cartao(context, 'Dados de batalha', [
                    _linhaStatus('HP', batalha.hp),
                    _linhaStatus('Ataque', batalha.ataque),
                    _linhaStatus('Defesa', batalha.defesa),
                    _linhaStatus('Ataque especial', batalha.ataqueEspecial),
                    _linhaStatus('Defesa especial', batalha.defesaEspecial),
                    _linhaStatus('Velocidade', batalha.velocidade),
                  ]),
                  _cartao(context, 'Habilidades', [
                    Wrap(
                      spacing: 8,
                      children: batalha.habilidades
                          .map((habilidade) => Chip(label: Text(habilidade)))
                          .toList(),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
