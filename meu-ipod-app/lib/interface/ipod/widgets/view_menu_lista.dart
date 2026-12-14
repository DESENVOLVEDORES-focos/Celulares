import 'package:flutter/material.dart';
import '../../../controle/controlador_ipod.dart';
import 'visor_artistas_aurora.dart';
import 'visor_albuns_fliperama.dart';
import 'visor_musicas_vinil.dart';

class ViewMenuLista extends StatefulWidget {
  final ControladorIpod controller;
  const ViewMenuLista({super.key, required this.controller});

  @override
  State<ViewMenuLista> createState() => _ViewMenuListaState();
}

class _ViewMenuListaState extends State<ViewMenuLista> {
  late final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant ViewMenuLista oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ajustarNavegacaoVisor();
  }

  void _ajustarNavegacaoVisor() {
    final estado = widget.controller.estadoAtual;
    if (estado == TelaEstado.listaArtistas || estado == TelaEstado.listaAlbuns) {
      return;
    }
    
    final int index = widget.controller.indexSelecionado;
    if (!_scrollController.hasClients) return;
    final double alturaItem = 38.0; 
    final double posicaoAlvo = index * alturaItem;
    final double viewportMax = _scrollController.position.viewportDimension;
    final double scrollAtual = _scrollController.offset;

    if (posicaoAlvo + alturaItem > scrollAtual + viewportMax) {
      _scrollController.animateTo((posicaoAlvo + alturaItem) - viewportMax, duration: const Duration(milliseconds: 100), curve: Curves.easeOut);
    } else if (posicaoAlvo < scrollAtual) {
      _scrollController.animateTo(posicaoAlvo, duration: const Duration(milliseconds: 100), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // 🟩 ACABAMENTO UNIFICADO: Passado por parâmetro para as telas individuais
  Widget _construirFundoMetalEscovado() {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [Color(0xFF2E2D2E), Color(0xFF131313)],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0.03,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
                  colors: [
                    Colors.white, Colors.black, Colors.white,
                    Colors.black, Colors.white, Colors.black
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirCabecalho(String titulo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A3A3A), Color(0xFF262626)],
        ),
        border: Border(bottom: BorderSide(color: Colors.black54, width: 1.5)),
      ),
      child: Text(
        titulo.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFFEFEFEF), letterSpacing: 0.8),
      ),
    );
  }

  Widget _construirRodapeTexto(String texto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 13,
          letterSpacing: 1.0,
          shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center, 
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = widget.controller.estadoAtual;
    final index = widget.controller.indexSelecionado;

    List<String> itensMenu = [];
    String tituloMenu = "iPod Studio";

    if (estado == TelaEstado.listaArtistas) {
      tituloMenu = "Artistas";
      itensMenu = widget.controller.artistas;
    } else if (estado == TelaEstado.listaAlbuns) {
      tituloMenu = "Álbuns de ${widget.controller.artistaEscolhido}";
      itensMenu = widget.controller.albuns;
    } else if (estado == TelaEstado.listaFaixas) {
      tituloMenu = widget.controller.albumEscolhido;
      itensMenu = widget.controller.faixasFiltradas.map((m) => m.titulo).toList();
    }

    // 🚀 DISPARADORES DOS GRAFISMOS ISOLADOS POR CONDIÇÃO DE TELA
    if (estado == TelaEstado.listaArtistas) {
      return VisorArtistasAurora(
        controller: widget.controller,
        index: index,
        itensMenu: itensMenu,
        construirFundoMetal: _construirFundoMetalEscovado,
        construirRodape: _construirRodapeTexto,
      );
    }

    if (estado == TelaEstado.listaAlbuns) {
      return VisorAlbunsFliperama(
        controller: widget.controller,
        index: index,
        itensMenu: itensMenu,
        construirFundoMetal: _construirFundoMetalEscovado,
        construirRodape: _construirRodapeTexto,
      );
    }

    if (estado == TelaEstado.listaFaixas) {
      return VisorMusicasVinil(
        controller: widget.controller,
        index: index,
        itensMenu: itensMenu,
        tituloMenu: tituloMenu,
        scrollController: _scrollController,
        construirFundoMetal: _construirFundoMetalEscovado,
        construirCabecalho: _construirCabecalho,
      );
    }

    return const SizedBox.shrink();
  }
}
