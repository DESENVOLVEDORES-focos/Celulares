import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

// ==========================================================
// CONFIGURAÇÕES DO APP — fonte única dos ajustes.
// Para adicionar um modo de navegação futuro: registre o
// id em PaginaConfiguracoes.modosNavegacao e trate o id
// no switch de tela_ipod_completo.dart (_biblioteca).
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

  // ===== MODO DE NAVEGAÇÃO DA BIBLIOTECA =====
  // Ids: 'carrossel_horizontal' (padrão, o launcher
  // atual) e, no futuro, 'carrossel_vertical'.
  // As opções visíveis ficam em
  // PaginaConfiguracoes.modosNavegacao.
  static const String modoNavegacaoPadrao =
      'carrossel_horizontal';
  String modoNavegacao = modoNavegacaoPadrao;

  void definirModo(String modo) {
    if (modo == modoAnimacao) return;
    modoAnimacao = modo;
    notifyListeners();
  }

  // ----- NAVEGAÇÃO: escolha do usuário (persistida) -----

  /// Lê o modo salvo em Documentos. Chamado uma vez em
  /// main() antes de abrir o app.
  Future<void> carregarModoNavegacao() async {
    try {
      final File arquivo = await _arquivoModoNavegacao();

      if (!await arquivo.exists()) return;

      final String texto =
          (await arquivo.readAsString()).trim();

      if (texto.isNotEmpty) modoNavegacao = texto;
    } catch (erro) {
      print(
        '⚠️ [Config] Erro ao ler modo de navegação: $erro',
      );
    }
  }

  /// Troca o modo da biblioteca e guarda a escolha.
  void definirModoNavegacao(String modo) {
    if (modo == modoNavegacao) return;
    modoNavegacao = modo;
    notifyListeners();
    _salvarModoNavegacao(modo);
  }

  Future<File> _arquivoModoNavegacao() async {
    final Directory docs =
        await getApplicationDocumentsDirectory();

    return File('${docs.path}/modo_navegacao.txt');
  }

  Future<void> _salvarModoNavegacao(String modo) async {
    try {
      final File arquivo = await _arquivoModoNavegacao();
      await arquivo.writeAsString(modo, flush: true);
    } catch (erro) {
      print(
        '⚠️ [Config] Erro ao salvar modo de navegação: $erro',
      );
    }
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
