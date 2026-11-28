import 'package:flutter/material.dart';

import '../screens/tela_detalhes.dart';
import '../screens/tela_login.dart';

class Navegacao {
  final GlobalKey<NavigatorState> chave = GlobalKey<NavigatorState>();

  void abrirDetalhes(int id) {
    chave.currentState?.push(
      MaterialPageRoute(builder: (context) => TelaDetalhes(id: id)),
    );
  }

  void abrirLogin() {
    chave.currentState?.push(
      MaterialPageRoute(builder: (context) => const TelaLogin()),
    );
  }

  void voltar() {
    chave.currentState?.pop();
  }
}
