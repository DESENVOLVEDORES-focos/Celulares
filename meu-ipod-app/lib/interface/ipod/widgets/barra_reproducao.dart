import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'capa_album.dart';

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
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.16),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.22),
            ),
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

  // Toca no mini-player: centraliza a música que está
  // tocando no carrossel (quando estiver vendo as músicas).
  final VoidCallback? aoCentralizarMusica;

  const BarraReproducao({
    super.key,
    required this.controller,
    required this.audioMudo,
    required this.aoClicarVolume,
    this.aoCentralizarMusica,
  });

  @override
  Widget build(BuildContext context) {
    final bool tocando = controller.estaTocando;
    final bool shuffleAtivo =
        controller.modoShuffle != 'Desativado';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // ---------- A BARRA ----------
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.13),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withOpacity(0.18),
                ),
              ),
              child: Row(
                children: [
                  // Anterior
                  IconButton(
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
                  ),

                  // Play / pause
                  IconButton(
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
                  ),

                  // Próxima
                  IconButton(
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
                  ),

                  const SizedBox(width: 4),

                  // Mini-player + progresso
                  Expanded(child: _construirMini(context)),

                  const SizedBox(width: 4),

                  // Shuffle
                  IconButton(
                    constraints: const BoxConstraints(
                      minWidth: 38,
                      minHeight: 44,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      controller.ativarsuffleGeral();
                    },
                    onLongPress: () {
                      HapticFeedback.mediumImpact();
                      controller.activarShuffleArtista();
                    },
                    icon: Icon(
                      Icons.shuffle_rounded,
                      size: 22,
                      color: shuffleAtivo
                          ? const Color(0xFF7DDCFF)
                          : Colors.white54,
                    ),
                    tooltip: 'Shuffle',
                  ),

                  // Volume
                  IconButton(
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
                      color: audioMudo
                          ? Colors.white38
                          : _azulAudio,
                    ),
                    tooltip: 'Volume',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
// BARRA DE PROGRESSO DA MÚSICA — estilo streaming:
// trilho + bolinha que anda com a música, clique e arraste
// saltam pro ponto exato, tempo atual à esquerda e duração
// à direita.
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
  // Azul = áudio ligado; cinza = mutado.
  static const Color _azulAudio = Color(0xFF4C8DFF);

  // Arrasto manual: enquanto arrasta, a bolinha e o tempo
  // acompanham o dedo/mouse; depois, voltam pro player.
  bool _arrastando = false;
  double _fracLocal = 0;

  static String _fmt(Duration d) {
    final int m = d.inMinutes;
    final int s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  double get _fracReal {
    final int dur =
        widget.controller.durationTotal.inMilliseconds;
    if (dur <= 0) return 0;
    return (widget.controller.posicaoAtual.inMilliseconds / dur)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // Fração a partir do toque — usa a caixa DO TRILHO
  // (via Builder), não a da barra inteira.
  double _fracDoToque(Offset global, BuildContext caixa) {
    final RenderBox? box =
        caixa.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.width <= 0) {
      return _fracReal;
    }
    return (box.globalToLocal(global).dx / box.size.width)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  void _seek(double frac) {
    final int dur =
        widget.controller.durationTotal.inMilliseconds;
    if (dur <= 0) return;
    widget.controller.posicionarEm(
      Duration(milliseconds: (dur * frac).round()),
    );
  }

  String get _tempoAtual {
    if (_arrastando) {
      final int dur =
          widget.controller.durationTotal.inMilliseconds;
      return _fmt(
        Duration(milliseconds: (dur * _fracLocal).round()),
      );
    }
    return _fmt(widget.controller.posicaoAtual);
  }

  @override
  Widget build(BuildContext context) {
    final double frac = _arrastando ? _fracLocal : _fracReal;

    return Row(
      children: [
        SizedBox(
          width: 38,
          child: Text(
            _tempoAtual,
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
          child: Builder(
            builder: (caixaTrilho) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) {
                  final f = _fracDoToque(
                    d.globalPosition,
                    caixaTrilho,
                  );
                  setState(() {
                    _arrastando = false;
                    _fracLocal = f;
                  });
                  _seek(f);
                },
                onHorizontalDragStart: (d) {
                  final f = _fracDoToque(
                    d.globalPosition,
                    caixaTrilho,
                  );
                  setState(() {
                    _arrastando = true;
                    _fracLocal = f;
                  });
                  _seek(f);
                },
                onHorizontalDragUpdate: (d) {
                  final f = _fracDoToque(
                    d.globalPosition,
                    caixaTrilho,
                  );
                  setState(() {
                    _fracLocal = f;
                  });
                  _seek(f);
                },
                onHorizontalDragEnd: (_) {
                  _seek(_fracLocal);
                  setState(() => _arrastando = false);
                },
                onHorizontalDragCancel: () {
                  setState(() => _arrastando = false);
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 3),
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Trilho
                      Container(
                        height: 4,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius:
                              BorderRadius.circular(2),
                        ),
                      ),
                      // Preenchido até a posição atual
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: frac,
                        child: Container(
                          height: 4,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: widget.audioMudo
                                ? Colors.white38
                                : _azulAudio,
                            borderRadius:
                                BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      // Bolinha indicadora (thumb)
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: frac,
                        child: Align(
                          alignment: Alignment.centerRight,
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
          width: 38,
          child: Text(
            _fmt(widget.controller.durationTotal),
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
