import 'package:flutter/material.dart';

// ==========================================================
// CONFIGURAÇÕES DO APP — fonte única dos ajustes visuais.
// Para adicionar um modo futuro: registre o id em
// PaginaConfiguracoes._modos e trate aqui em `definirModo`
// + nos getters de Efeitos.
// ==========================================================

class ConfigApp extends ChangeNotifier {
  ConfigApp._();

  // Instância única (registrada como provider em main.dart).
  static final ConfigApp instancia = ConfigApp._();

  // 'padrao' | 'leve' | futuros...
  String modoAnimacao = 'padrao';

  // Intervalo de troca das capas dos artistas (segundos).
  // Padrão: 5 minutos. Futuramente vira opção na página
  // de configurações.
  static const int segundosAlternarCapas = 300;

  void definirModo(String modo) {
    if (modo == modoAnimacao) return;
    modoAnimacao = modo;
    notifyListeners();
  }
}

// ==========================================================
// EFEITOS — ponto ÚNICO onde o app pergunta o que pode
// rodar. Nada de espalhar checagens de desempenho pelo
// projeto: os widgets consultam daqui.
// ==========================================================

class Efeitos {
  static bool get animacoesLeves =>
      ConfigApp.instancia.modoAnimacao == 'leve';

  // Duração das animações do carrossel.
  static Duration get duracaoCarrossel => animacoesLeves
      ? Duration.zero
      : const Duration(milliseconds: 260);

  // Desfoque (blur) dos painéis de vidro: no modo leve é
  // o efeito mais caro — sai fora (a transparência fica).
  static bool get desfoqueLigado => !animacoesLeves;
}
