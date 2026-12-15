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

class BarraReproducao extends StatelessWidget {
  // Azul = áudio ligado; cinza = mutado.
  static const Color _azulAudio = Color(0xFF4C8DFF);

  final ControladorIpod controller;
  final bool volumeAberto;
  final bool audioMudo;
  final VoidCallback aoClicarVolume;

  // Toca no mini-player: centraliza a música que está
  // tocando no carrossel (quando estiver vendo as músicas).
  final VoidCallback? aoCentralizarMusica;

  const BarraReproducao({
    super.key,
    required this.controller,
    required this.volumeAberto,
    required this.audioMudo,
    required this.aoClicarVolume,
    this.aoCentralizarMusica,
  });

  void _posicionarNoToque(Offset global, BuildContext context) {
    final int dur = controller.durationTotal.inMilliseconds;
    if (dur <= 0) return;

    final RenderBox? box =
        context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final double frac = (box.globalToLocal(global).dx /
            box.size.width)
        .clamp(0.0, 1.0)
        .toDouble();

    controller.posicionarEm(
      Duration(milliseconds: (dur * frac).round()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool tocando = controller.estaTocando;
    final bool shuffleAtivo =
        controller.modoShuffle != 'Desativado';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // ---------- PAINEL DE VOLUME ----------
        if (volumeAberto)
          Positioned(
            bottom: 74,
            right: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 22,
                  sigmaY: 22,
                ),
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
                          onChanged: controller.definirVolume,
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
            ),
          ),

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

    final int durMs = controller.durationTotal.inMilliseconds;
    final int posMs = controller.posicaoAtual.inMilliseconds;
    final double fracao = durMs > 0
        ? (posMs / durMs).clamp(0.0, 1.0).toDouble()
        : 0.0;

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
                    const SizedBox(height: 1),
                    Text(
                      musica.artista,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.65),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),

                    // Progresso fino (arrastável).
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) =>
                          _posicionarNoToque(
                        d.globalPosition,
                        context,
                      ),
                      onHorizontalDragUpdate: (d) =>
                          _posicionarNoToque(
                        d.globalPosition,
                        context,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                        ),
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(2),
                          child: Stack(
                            children: [
                              Container(
                                height: 3,
                                color: Colors.white24,
                              ),
                              FractionallySizedBox(
                                widthFactor: fracao,
                                child: Container(
                                  height: 3,
                                  color: Colors.white
                                      .withOpacity(0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
