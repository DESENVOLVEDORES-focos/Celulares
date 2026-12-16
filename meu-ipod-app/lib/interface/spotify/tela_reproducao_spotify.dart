import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';

import '../ipod/widgets/barra_reproducao.dart';
import '../ipod/widgets/capa_album.dart';

// ==========================================================
// TELA DE REPRODUÇÃO DEDICADA (modo Modelo padrão):
// capa em destaque, nome da música, artista, álbum,
// barra de progresso com tempos, anterior/play/próxima,
// volume e modo aleatório.
//
// FIXA — sem rolagem: a capa é dimensionada pelo espaço
// disponível (largura e altura) e um FittedBox de
// segurança evita qualquer corte em janelas extremas.
// Tudo cabe na tela ao mesmo tempo.
//
// Tudo liga direto no MESMO player/controlador dos
// launchers — a BarraProgresso é reutilizada intacta.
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
        // ---------- TOPO: FECHAR (fixo) ----------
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

        // ---------- CORPO FIXO (sem rolagem) ----------
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) {
              final double larg = limites.maxWidth;
              final double alt = limites.maxHeight;

              // Espaço fixo dos blocos abaixo da capa:
              // textos + progresso + controles + espaços.
              const double reserva = 208;

              // Capa dimensionada pelo espaço REAL:
              // respeita largura e altura, com teto300.
              // Se não couber, encolhe; em altura extrema
              // some (nada é cortado, nada vira rolagem).
              double capa = larg - 56;
              if (capa > 300) capa = 300;
              final double maxY = alt - reserva;
              if (capa > maxY) capa = maxY;
              if (capa < 40) capa = 0;

              // Altura curta: espaços menores e o nome do
              // álbum sai (último recurso) pra NADA ficar
              // cortado.
              final bool compacto = alt < 240;
              final bool mostrarAlbum = alt >= 190;

              // Largura do bloco: estreita usa a largura
              // toda; larga, teto de400 (centralizado).
              final double largBloco =
                  larg < 400 ? larg : 400;

              // Red de segurança: em janelas absurdas,
              // escala o conjunto PRA DENTRO (nunca corta,
              // nunca rola).
              return Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: largBloco,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (capa > 0) ...[
                          CapaAlbum(
                            caminhoCapa: musica.caminhoCapa,
                            tamanho: capa,
                          ),
                          SizedBox(
                            height: compacto
                                ? 8
                                : (capa >= 200 ? 22 : 14),
                          ),
                        ],

                        // Nome da música.
                        Text(
                          musica.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),

                        // Artista.
                        Text(
                          musica.artista,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color:
                                Colors.white.withOpacity(0.75),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        // Álbum.
                        if (mostrarAlbum) ...[
                          const SizedBox(height: 2),
                          Text(
                            musica.album,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white
                                  .withOpacity(0.55),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        SizedBox(
                          height: compacto ? 10 : 18,
                        ),

                        // Progresso em largura total do
                        // bloco (a MESMA barra intacta).
                        BarraProgresso(
                          controller: c,
                          audioMudo: audioMudo,
                        ),
                        SizedBox(
                          height: compacto ? 10 : 16,
                        ),

                        // ---------- CONTROLES ----------
                        // FittedBox: em janela estreita os
                        // botões escalam juntos — nenhum
                        // é cortado ou sobrepõe.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Shuffle: toque = álbum,
                              // segure = biblioteca.
                              IconButton(
                                constraints:
                                    const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 44,
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  aoShuffleAlbum();
                                },
                                onLongPress: () {
                                  HapticFeedback
                                      .mediumImpact();
                                  aoShuffleGlobal();
                                },
                                icon: Icon(
                                  Icons.shuffle_rounded,
                                  size: 26,
                                  color: shufGlobal
                                      ? const Color(
                                          0xFF4C8DFF)
                                      : shufAlbum
                                          ? const Color(
                                              0xFF7DDCFF)
                                          : Colors.white54,
                                ),
                                tooltip:
                                    'Aleatório (toque: '
                                    'álbum, segure: '
                                    'biblioteca)',
                              ),

                              // Anterior.
                              IconButton(
                                constraints:
                                    const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 44,
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  c.tocarAnteriorDaFila();
                                },
                                icon: const Icon(
                                  Icons
                                      .skip_previous_rounded,
                                  color: Colors.white,
                                  size: 40,
                                ),
                                tooltip: 'Anterior',
                              ),

                              // Play / pausa — círculo.
                              GestureDetector(
                                behavior:
                                    HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback
                                      .mediumImpact();
                                  c.alternarPlayPause();
                                },
                                child: Container(
                                  width: 68,
                                  height: 68,
                                  decoration:
                                      const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black38,
                                        blurRadius: 18,
                                        offset:
                                            Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    tocando
                                        ? Icons
                                            .pause_rounded
                                        : Icons
                                            .play_arrow_rounded,
                                    color: const Color(
                                        0xFF0E0D0C),
                                    size: 40,
                                  ),
                                ),
                              ),

                              // Próxima.
                              IconButton(
                                constraints:
                                    const BoxConstraints(
                                  minWidth: 48,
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

                              // Volume (mesma máquina da
                              // tela principal).
                              IconButton(
                                constraints:
                                    const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 44,
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  aoClicarVolume();
                                },
                                icon: Icon(
                                  audioMudo
                                      ? Icons
                                          .volume_off_rounded
                                      : Icons
                                          .volume_up_rounded,
                                  size: 26,
                                  color: audioMudo
                                      ? Colors.white38
                                      : _azulAudio,
                                ),
                                tooltip: 'Volume',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
