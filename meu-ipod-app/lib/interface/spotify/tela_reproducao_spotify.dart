import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';

import '../ipod/widgets/barra_reproducao.dart';
import '../ipod/widgets/capa_album.dart';

// ==========================================================
// TELA DE REPRODUÇÃO DEDICADA (modo Modelo padrão —
// estilo Spotify): capa em destaque, nome da música,
// artista, álbum, play/pausa, anterior/próxima, barra de
// progresso com tempos, volume e modo aleatório.
//
// Tudo liga direto no MESMO player/controlador dos
// launchers — reprodução, volume, progresso e shuffle
// são os mesmos de sempre (BarraProgresso inclusive,
// reutilizada aqui sem tocar na implementação).
// ==========================================================

class TelaReproducaoSpotify extends StatelessWidget {
  const TelaReproducaoSpotify({
    super.key,
    required this.controller,
    required this.audioMudo,
    required this.aoFechar,
    required this.aoClicarVolume,
    required this.aoShuffleAlbum,
    required this.aoShuffleGlobal,
  });

  final ControladorIpod controller;

  // Azul = áudio ligado; cinza = mutado.
  static const Color _azulAudio = Color(0xFF4C8DFF);

  final bool audioMudo;
  final VoidCallback aoFechar;
  final VoidCallback aoClicarVolume;
  final VoidCallback aoShuffleAlbum;
  final VoidCallback aoShuffleGlobal;

  @override
  Widget build(BuildContext context) {
    final ControladorIpod c = controller;
    final musica = c.musicaAtiva;

    // Sem música não há o que mostrar.
    if (musica == null) return const SizedBox.shrink();

    final bool tocando = c.estaTocando;
    final String modoShuffle = c.modoShuffle;
    final bool shufGlobal = modoShuffle == 'Geral';
    final bool shufAlbum =
        modoShuffle != 'Desativado' && !shufGlobal;

    return Column(
      children: [
        // ---------- TOPO: FECHAR ----------
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 20, 0),
          child: Row(
            children: [
              IconButton(
                constraints: const BoxConstraints(
                  minWidth: 44,
                  minHeight: 44,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  aoFechar();
                },
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 34,
                ),
                tooltip: 'Fechar',
              ),
              const Expanded(
                child: Text(
                  'Tocando agora',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              // Equilibra o botão de fechar.
              const SizedBox(width: 44),
            ],
          ),
        ),

        // ---------- CONTEÚDO ----------
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Capa em destaque.
                    CapaAlbum(
                      caminhoCapa: musica.caminhoCapa,
                      tamanho: 260,
                    ),
                    const SizedBox(height: 24),

                    // Nome da música.
                    Text(
                      musica.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Artista.
                    Text(
                      musica.artista,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // Álbum.
                    Text(
                      musica.album,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.55),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Progresso com tempo atual e total
                    // (a MESMA barra de sempre, intacta).
                    BarraProgresso(
                      controller: c,
                      audioMudo: audioMudo,
                    ),
                    const SizedBox(height: 22),

                    // ---------- CONTROLES ----------
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceEvenly,
                      children: [
                        // Shuffle: toque = álbum,
                        // segure = biblioteca.
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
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
                            size: 26,
                            color: shufGlobal
                                ? const Color(0xFF4C8DFF)
                                : shufAlbum
                                    ? const Color(0xFF7DDCFF)
                                    : Colors.white54,
                          ),
                          tooltip:
                              'Aleatório (toque: álbum, '
                              'segure: biblioteca)',
                        ),

                        // Anterior.
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            c.tocarAnteriorDaFila();
                          },
                          icon: const Icon(
                            Icons.skip_previous_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                          tooltip: 'Anterior',
                        ),

                        // Play / pausa — círculo branco.
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            c.alternarPlayPause();
                          },
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black38,
                                  blurRadius: 18,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              tocando
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: const Color(0xFF0E0D0C),
                              size: 40,
                            ),
                          ),
                        ),

                        // Próxima.
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            c.tocarProximaDaFila();
                          },
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                          tooltip: 'Próxima',
                        ),

                        // Volume (mesma máquina da tela
                        // principal:3 passos + auto-fechar).
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            aoClicarVolume();
                          },
                          icon: Icon(
                            audioMudo
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            size: 26,
                            color: audioMudo
                                ? Colors.white38
                                : _azulAudio,
                          ),
                          tooltip: 'Volume',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
