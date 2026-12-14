import 'package:flutter/material.dart';

enum TelaEstado {
  carregando,
  listaArtistas,
  listaAlbuns,
  listaFaixas,
  tocandoPlayer,
  menuConfiguracoes,
  menuPersonalizar,
  menuCorClickWheel,
  menuCorCarcaca,
  menuTemasVisor,
}

class GerenteNavegacao {
  TelaEstado estadoAtual = TelaEstado.carregando;

  int indexSelecionado = 0;

  String artistaEscolhido = "";
  String albumEscolhido = "";

  // ==========================================================
  // CONFIGURAÇÕES ESTÉTICAS
  // ==========================================================

  Color corClickWheel = const Color(0xFFD4D4D4);
  Color corCarcaca = const Color(0xFF1A1A1A);
  String temaVisorAtivo = "Padrao";

  // ==========================================================
  // PROTEÇÃO DO ÍNDICE
  // ==========================================================

  void sincronizarIndice(int quantidadeItens) {
    if (quantidadeItens <= 0) {
      indexSelecionado = 0;
      return;
    }

    if (indexSelecionado < 0) {
      indexSelecionado = 0;
      return;
    }

    if (indexSelecionado >= quantidadeItens) {
      indexSelecionado = quantidadeItens - 1;
    }
  }

  // ==========================================================
  // NAVEGAÇÃO LIMITADA
  // ==========================================================

  void moverParaBaixo(int quantidadeItens) {
    if (quantidadeItens <= 0) {
      indexSelecionado = 0;
      return;
    }

    sincronizarIndice(quantidadeItens);

    // Já está no último: permanece no último.
    if (indexSelecionado >= quantidadeItens - 1) {
      indexSelecionado = quantidadeItens - 1;
      return;
    }

    indexSelecionado++;
  }

  void moverParaCima(int quantidadeItens) {
    if (quantidadeItens <= 0) {
      indexSelecionado = 0;
      return;
    }

    sincronizarIndice(quantidadeItens);

    // Já está no primeiro: permanece no primeiro.
    if (indexSelecionado <= 0) {
      indexSelecionado = 0;
      return;
    }

    indexSelecionado--;
  }

  // ==========================================================
  // RETROCESSO DO MENU
  // ==========================================================

  void voltarMenu() {
    switch (estadoAtual) {
      case TelaEstado.listaFaixas:
        estadoAtual = TelaEstado.listaAlbuns;
        break;

      case TelaEstado.listaAlbuns:
        estadoAtual = TelaEstado.listaArtistas;
        break;

      case TelaEstado.menuPersonalizar:
        estadoAtual = TelaEstado.menuConfiguracoes;
        break;

      case TelaEstado.menuCorClickWheel:
      case TelaEstado.menuCorCarcaca:
      case TelaEstado.menuTemasVisor:
        estadoAtual = TelaEstado.menuPersonalizar;
        break;

      case TelaEstado.menuConfiguracoes:
      default:
        estadoAtual = TelaEstado.listaArtistas;
        break;
    }

    // NÃO resetamos o index aqui.
    //
    // A posição continua sendo preservada,
    // mas sincronizarIndice() impede que ela
    // ultrapasse o tamanho da lista atual.
  }
}