import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pokemon_resumo.dart';
import '../services/navegacao.dart';
import '../services/pokemon_service.dart';
import '../services/sessao.dart';

class TelaLista extends StatefulWidget {
  const TelaLista({super.key});

  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {
  static const int _tamanhoPagina = 10;

  final PokemonService _servico = PokemonService();

  final ScrollController _scroll = ScrollController();

  final List<PokemonResumo> _itens = [];
  int _proximaPagina = 1;
  bool _carregando = false;
  bool _temMais = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_aoRolar);
    _carregarMais();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _carregarMais() async {
    if (_carregando || !_temMais) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final pagina = await _servico.buscarPagina(
        pagina: _proximaPagina,
        tamanho: _tamanhoPagina,
      );

      if (!mounted) return;

      setState(() {
        _itens.addAll(pagina.itens);
        _temMais = pagina.temMais;
        _proximaPagina++;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.toString();
        _carregando = false;
      });
    }
  }

  void _aoRolar() {
    if (_erro != null) return; // com erro, só o botão "Tentar de novo"
    final posicao = _scroll.position;
    if (posicao.pixels >= posicao.maxScrollExtent - 200) {
      _carregarMais();
    }
  }

  void _completarTela() {
    if (!mounted || _carregando || !_temMais || _erro != null) return;

    final naoRola =
        !_scroll.hasClients || _scroll.position.maxScrollExtent <= 0;
    if (naoRola) {
      _carregarMais();
    }
  }

  String _formatarNumero(int id) {
    return '#${id.toString().padLeft(3, '0')}';
  }

  Widget _telaDeErro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Não foi possível carregar os pokémons.\n'
              'A API está ligada?\n\n$_erro',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _carregarMais,
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rodape() {
    if (_erro != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Não foi possível carregar mais pokémons.',
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: _carregarMais,
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      );
    }
    if (_carregando) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return const SizedBox(height: 8);
  }

  Widget _lista(List<PokemonResumo> visiveis, Sessao sessao) {
    if (visiveis.isEmpty) {
      if (_erro != null) return _telaDeErro();

      if (_carregando || _temMais) {
        return const Center(child: CircularProgressIndicator());
      }

      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Você ainda não favoritou nenhum pokémon.\n'
            'Toque no coração na tela de detalhes!',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(8),
      itemCount: visiveis.length + 1,
      itemBuilder: (context, index) {
        if (index == visiveis.length) {
          return _rodape();
        }

        final pokemon = visiveis[index];

        return Card(
          child: ListTile(
            leading: Image.network(
              pokemon.imagem,
              width: 56,
              height: 56,
              errorBuilder: (context, erro, pilha) =>
                  const Icon(Icons.broken_image, size: 40),
            ),
            title: Text(
              pokemon.nome,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Text(_formatarNumero(pokemon.id)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (sessao.logado && sessao.ehFavorito(pokemon.id))
                  const Icon(Icons.favorite, color: Colors.red),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () {
              context.read<Navegacao>().abrirDetalhes(pokemon.id);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutterdex'),
        actions: [
          Consumer<Sessao>(
            builder: (context, sessao, child) {
              if (!sessao.logado) {
                return IconButton(
                  icon: const Icon(Icons.login),
                  tooltip: 'Entrar',
                  onPressed: () => context.read<Navegacao>().abrirLogin(),
                );
              }

              return Row(
                children: [
                  IconButton(
                    icon: Icon(
                      sessao.temaEscuro ? Icons.light_mode : Icons.dark_mode,
                    ),
                    tooltip: sessao.temaEscuro ? 'Tema claro' : 'Tema escuro',
                    onPressed: () => sessao.alternarTema(),
                  ),
                  Text(
                    sessao.usuario!,
                    style: TextStyle(
                      color: Theme.of(context).appBarTheme.foregroundColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: 'Sair',
                    onPressed: () {
                      sessao.sair();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Você saiu da conta.')),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<Sessao>(
        builder: (context, sessao, child) {
          final visiveis = sessao.apenasFavoritos
              ? _itens.where((p) => sessao.ehFavorito(p.id)).toList()
              : _itens;

          WidgetsBinding.instance.addPostFrameCallback((_) => _completarTela());

          return Column(
            children: [
              if (sessao.logado)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: FilterChip(
                      avatar: const Icon(Icons.favorite, size: 18),
                      label: Text('Só favoritos (${sessao.totalFavoritos})'),
                      selected: sessao.apenasFavoritos,
                      showCheckmark: false,
                      onSelected: (_) => sessao.alternarFiltroFavoritos(),
                    ),
                  ),
                ),
              Expanded(child: _lista(visiveis, sessao)),
            ],
          );
        },
      ),
    );
  }
}
