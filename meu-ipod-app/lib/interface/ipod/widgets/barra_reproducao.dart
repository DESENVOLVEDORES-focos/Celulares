import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'capa_album.dart';
import 'vidro.dart';

// ==========================================================
// BARRA DE VIDRO FLUTUANTE (igual a referência):
// anterior / play / próxima à esquerda, mini-player com
// progresso arrastável no meio, shuffle e volume à direita.
// ==========================================================

// ==========================================================
// PAINEL DE VOLUME — flutua acima da barra. É filho direto
// da tela (não da barra) porque fica FORA do retângulo da
// barra e precisa receber o toque do slider.
// ==========================================================

class PainelVolume extends StatelessWidget {
  // Azul = áudio ligado; cinza = mutado.
  static const Color _azulAudio = Color(0xFF4C8DFF);

  final ControladorIpod controller;
  final bool audioMudo;

  // Avisa a tela que o usuário interagiu com o slider
  // (reinicia o relógio de fechar automático).
  final VoidCallback? aoInteragir;

  const PainelVolume({
    super.key,
    required this.controller,
    required this.audioMudo,
    this.aoInteragir,
  });

  @override
  Widget build(BuildContext context) {
    return Vidro(
      raio: 24,
      sigma: 22,
      cor: Colors.white.withOpacity(0.16),
      borda: Colors.white.withOpacity(0.22),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.volume_down_rounded,
                color: Colors.white70,
                size: 18,
              ),
              SizedBox(
                width: 140,
                height: 34,
                child: Slider(
                  value: controller.volume
                      .clamp(0.0, 1.0)
                      .toDouble(),
                  onChanged: (nivel) {
                    controller.definirVolume(nivel);
                    aoInteragir?.call();
                  },
                  activeColor: audioMudo
                      ? Colors.white38
                      : _azulAudio,
                  inactiveColor: Colors.white30,
                  min: 0.0,
                  max: 1.0,
                ),
              ),
              const Icon(
                Icons.volume_up_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ],
          ),
        ),
    );
  }
}

class BarraReproducao extends StatelessWidget {
  // Azul = áudio ligado; cinza = mutado.
  static const Color _azulAudio = Color(0xFF4C8DFF);

  final ControladorIpod controller;
  final bool audioMudo;
  final VoidCallback aoClicarVolume;

  // Shuffle: toque = álbum atual, segure = biblioteca.
  final VoidCallback aoShuffleAlbum;
  final VoidCallback aoShuffleGlobal;

  // Toca no mini-player: no Modelo padrão abre a tela
  // Tocando agora; nos launchers, centraliza a música
  // no carrossel (o roteamento fica na tela).
  final VoidCallback? aoCentralizarMusica;

  // Modelo padrão: mostra o nome do artista embaixo do
  // título no mini-player (nos launchers fica como está).
  final bool mostrarArtista;

  const BarraReproducao({
    super.key,
    required this.controller,
    required this.audioMudo,
    required this.aoClicarVolume,
    required this.aoShuffleAlbum,
    required this.aoShuffleGlobal,
    this.aoCentralizarMusica,
    this.mostrarArtista = false,
  });

  // Largura a partir da qual a barra fica em UMA linha
  // (layout atual, inalterado). Abaixo disso ela usa
  // DUAS linhas: controles em cima, progresso embaixo —
  // priorizando o arraste em janelas estreitas (celular).
  static const double _larguraMinimaLinhaUnica = 500;

  @override
  Widget build(BuildContext context) {
    final bool tocando = controller.estaTocando;
    final String modoShuffle = controller.modoShuffle;
    final bool shufGlobal = modoShuffle == 'Geral';
    final bool shufAlbum =
        modoShuffle != 'Desativado' && !shufGlobal;

    return LayoutBuilder(
      builder: (context, limites) {
        // Janela estreita → duas linhas. Larga → atual.
        final bool estreito = limites.maxWidth.isFinite &&
            limites.maxWidth < _larguraMinimaLinhaUnica;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // ---------- A BARRA ----------
            Vidro(
              raio: estreito ? 24 : 32,
              sigma: 26,
              cor: Colors.white.withOpacity(0.13),
              borda: Colors.white.withOpacity(0.18),
              child: estreito
                  ? _corpoEstreito(
                      tocando, shufGlobal, shufAlbum)
                  : _corpoLargo(
                      context,
                      tocando,
                      shufGlobal,
                      shufAlbum,
                    ),
            ),
          ],
        );
      },
    );
  }

  // ----- LARGA (>=500): layout atual, intacto -----
  Widget _corpoLargo(
    BuildContext context,
    bool tocando,
    bool shufGlobal,
    bool shufAlbum,
  ) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          _botaoAnterior(),
          _botaoPlay(tocando),
          _botaoProxima(),
          const SizedBox(width: 4),

          // Mini-player + progresso
          Expanded(child: _construirMini(context)),

          const SizedBox(width: 4),

          _botaoShuffle(shufGlobal, shufAlbum),
          _botaoVolume(),
        ],
      ),
    );
  }

  // ----- ESTREITA (<500): DUAS LINHAS -----
  // Linha1: capa + título + todos os botões (fixos, não
  // espremem). Linha2: a barra de progresso COMPLETA em
  // linha própria — espaço total pra tocar/arrastar e
  // os dois tempos sem corte. A implementação da
  // BarraProgresso não é tocada.
  Widget _corpoEstreito(
    bool tocando,
    bool shufGlobal,
    bool shufAlbum,
  ) {
    final musica = controller.musicaAtiva;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Capa e infos: toque abre a tela Tocando
              // agora (Modelo padrão) — no launchers, o
              // mesmo comportamento do mini-player largo.
              if (musica != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    aoCentralizarMusica?.call();
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.only(right: 8),
                    child: CapaAlbum(
                      caminhoCapa: musica.caminhoCapa,
                      tamanho: 40,
                    ),
                  ),
                ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    aoCentralizarMusica?.call();
                  },
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        musica?.titulo ??
                            'Escolha uma música',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (musica != null &&
                          mostrarArtista) ...[
                        const SizedBox(height: 1),
                        Text(
                          musica!.artista,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white
                                .withOpacity(0.70),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _botaoAnterior(),
              _botaoPlay(tocando),
              _botaoProxima(),
              _botaoShuffle(shufGlobal, shufAlbum),
              _botaoVolume(),
            ],
          ),
          if (musica != null) ...[
            const SizedBox(height: 4),
            BarraProgresso(
              controller: controller,
              audioMudo: audioMudo,
            ),
          ],
        ],
      ),
    );
  }

  // ----- BOTÕES (compartilhados pelos dois layouts) -----
  // Mesmos tamanhos, mesmos toques/haptics de sempre.

  Widget _botaoAnterior() {
    return IconButton(
      constraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 44,
      ),
      padding: EdgeInsets.zero,
      onPressed: () {
        HapticFeedback.lightImpact();
        controller.tocarAnteriorDaFila();
      },
      icon: const Icon(
        Icons.skip_previous_rounded,
        color: Colors.white,
        size: 30,
      ),
      tooltip: 'Anterior',
    );
  }

  Widget _botaoPlay(bool tocando) {
    return IconButton(
      constraints: const BoxConstraints(
        minWidth: 44,
        minHeight: 44,
      ),
      padding: EdgeInsets.zero,
      onPressed: () {
        HapticFeedback.mediumImpact();
        controller.alternarPlayPause();
      },
      icon: Icon(
        tocando
            ? Icons.pause_rounded
            : Icons.play_arrow_rounded,
        color: Colors.white,
        size: 34,
      ),
      tooltip: 'Tocar/pausar',
    );
  }

  Widget _botaoProxima() {
    return IconButton(
      constraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 44,
      ),
      padding: EdgeInsets.zero,
      onPressed: () {
        HapticFeedback.lightImpact();
        controller.tocarProximaDaFila();
      },
      icon: const Icon(
        Icons.skip_next_rounded,
        color: Colors.white,
        size: 30,
      ),
      tooltip: 'Próxima',
    );
  }

  Widget _botaoShuffle(bool shufGlobal, bool shufAlbum) {
    return IconButton(
      constraints: const BoxConstraints(
        minWidth: 38,
        minHeight: 44,
      ),
      padding: EdgeInsets.zero,
      onPressed: () {
        HapticFeedback.lightImpact();
        aoShuffleAlbum();
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        aoShuffleGlobal();
      },
      icon: Icon(
        Icons.shuffle_rounded,
        size: 22,
        color: shufGlobal
            ? const Color(0xFF4C8DFF)
            : shufAlbum
                ? const Color(0xFF7DDCFF)
                : Colors.white54,
      ),
      tooltip: 'Aleatório (toque: álbum, segure: biblioteca)',
    );
  }

  Widget _botaoVolume() {
    return IconButton(
      constraints: const BoxConstraints(
        minWidth: 38,
        minHeight: 44,
      ),
      padding: EdgeInsets.zero,
      onPressed: () {
        HapticFeedback.lightImpact();
        aoClicarVolume();
      },
      icon: Icon(
        audioMudo
            ? Icons.volume_off_rounded
            : Icons.volume_up_rounded,
        size: 22,
        color: audioMudo ? Colors.white38 : _azulAudio,
      ),
      tooltip: 'Volume',
    );
  }

  Widget _construirMini(BuildContext context) {
    final musica = controller.musicaAtiva;

    return GestureDetector(
      onTap: () {
        if (musica == null) return;
        HapticFeedback.lightImpact();
        aoCentralizarMusica?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            if (musica != null) ...[
              CapaAlbum(
                caminhoCapa: musica.caminhoCapa,
                tamanho: 40,
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    musica?.titulo ?? 'Escolha uma música',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  // Artista (só no Modelo padrão).
                  if (musica != null && mostrarArtista) ...[
                    const SizedBox(height: 2),
                    Text(
                      musica!.artista,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.70),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],

                  if (musica != null) ...[
                    const SizedBox(height: 4),

                    // Progresso + tempos (clicável e
                    // arrastável, sincronizado com o player).
                    BarraProgresso(
                      controller: controller,
                      audioMudo: audioMudo,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// BARRA DE PROGRESSO DA MÚSICA — reconstruída do zero:
// trilho medido em pixels (LayoutBuilder), bolinha que
// anda com a música, clique/arraste saltam pro ponto exato
// (seek no player), tempos atual e total.
// ==========================================================

class BarraProgresso extends StatefulWidget {
  final ControladorIpod controller;
  final bool audioMudo;

  const BarraProgresso({
    super.key,
    required this.controller,
    required this.audioMudo,
  });

  @override
  State<BarraProgresso> createState() => _BarraProgressoState();
}

class _BarraProgressoState extends State<BarraProgresso> {
  static const Color _azulAudio = Color(0xFF4C8DFF);

  // Chave do trilho: usamos a caixa REAL dele pra converter
  // o toque em fração (0.0 = 0:00, 1.0 = fim da música).
  final GlobalKey _chaveTrilho = GlobalKey();

  // Estado do arrasto manual (durante o arraste a bolinha
  // segue o dedo/mouse; fora disso, o player manda).
  bool _arrastando = false;
  double _frac = 0;

  static String _fmt(Duration d) {
    final int m = d.inMinutes;
    final int s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  double get _durMs => widget.controller.durationTotal
      .inMilliseconds
      .toDouble();

  // Fração REAL da reprodução — fonte: o player.
  // Zera sozinha ao trocar de música e avança sozinha
  // conforme a posição chega do stream.
  double get _fracReal {
    if (_durMs <= 0) return 0;
    return (widget.controller.posicaoAtual.inMilliseconds /
            _durMs)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // Converte o toque (coordenada global) em fração0..1
  // usando a largura EXATA do trilho.
  double _fracDoToque(Offset global) {
    final RenderBox? box = _chaveTrilho.currentContext
        ?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.width <= 0) {
      return -1.0;
    }
    return (box.globalToLocal(global).dx / box.size.width)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // Pula o player pra fração selecionada:
  //0.5 = metade da música,0.75 =3/4 etc.
  void _seek(double frac) {
    if (_durMs <= 0) return;
    widget.controller.posicionarEm(
      Duration(milliseconds: (_durMs * frac).round()),
    );
  }

  void _irPara(Offset global) {
    final double f = _fracDoToque(global);
    if (f < 0) return;
    setState(() {
      _arrastando = true;
      _frac = f;
    });
    _seek(f);
  }

  void _soltar() {
    if (_arrastando) {
      setState(() => _arrastando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double frac = _arrastando ? _frac : _fracReal;

    final Duration total = widget.controller.durationTotal;
    final Duration atual = _arrastando
        ? Duration(milliseconds: (_durMs * _frac).round())
        : widget.controller.posicaoAtual;

    return Row(
      children: [
        SizedBox(
          width: 40,
          child: Text(
            _fmt(atual),
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9.5,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) {
              final double largura = limites.maxWidth.isFinite
                  ? limites.maxWidth
                  : 0.0;
              // Posição da bolinha em pixels.
              final double x = largura * frac;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _irPara(d.globalPosition),
                onTapUp: (_) => _soltar(),
                onTapCancel: _soltar,
                onHorizontalDragStart: (d) =>
                    _irPara(d.globalPosition),
                onHorizontalDragUpdate: (d) =>
                    _irPara(d.globalPosition),
                onHorizontalDragEnd: (_) => _soltar(),
                onHorizontalDragCancel: _soltar,
                child: SizedBox(
                  key: _chaveTrilho,
                  height: 16,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Trilho: da esquerda (0:00) à
                      // direita (fim da música).
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 6,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius:
                                BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      // Preenchido: de0 até a posição.
                      Positioned(
                        left: 0,
                        width: x,
                        top: 6,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: widget.audioMudo
                                ? Colors.white38
                                : _azulAudio,
                            borderRadius:
                                BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      // Bolinha indicadora: centro em x.
                      Positioned(
                        left: x - 5,
                        top: 3,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 40,
          child: Text(
            _fmt(total),
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9.5,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
