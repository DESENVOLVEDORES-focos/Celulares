import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/interface/ipod/barra_progresso_ondas.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/capa_album.dart';
import '../../../controle/controlador_ipod.dart';

// ==========================================================
// TELA "TOCANDO" — feita pro DEDO:
// botões de faixa GIGANTES (anterior/play/próxima),
// volume VERTICAL no lado direito, e a barra da música
// embaixo, larga e arrastável (vai direto pro momento
// que você quiser).
// ==========================================================

class ViewTocandoVinil extends StatelessWidget {
  final ControladorIpod controller;
  final Animation<double> animacaoRotacao;

  const ViewTocandoVinil({
    super.key,
    required this.controller,
    required this.animacaoRotacao,
  });

  @override
  Widget build(BuildContext context) {
    final musica = controller.musicaAtiva;
    if (musica == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [
            Color(0xFF2E2D2D),
            Color(0xFF1C1B1B),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Camada de Micro-Linhas do metal escovado de fundo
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

          // VOLTAR (dedo consegue apertar)
          Positioned(
            top: 4,
            left: 4,
            child: IconButton(
              constraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              padding: EdgeInsets.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                controller.pressionarBotaoMenu();
              },
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white54,
                size: 26,
              ),
              tooltip: 'Voltar',
            ),
          ),

          // VOLUME VERTICAL NO LADO DIREITO
          Positioned(
            right: 2,
            top: 84,
            bottom: 150,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.volume_up_rounded,
                  size: 16,
                  color: Colors.white38,
                ),
                Expanded(
                  child: Center(
                    child: RotatedBox(
                      // Slider deitado vira na vertical:
                      // embaixo = menos, em cima = mais.
                      quarterTurns: 3,
                      child: SizedBox(
                        width: 130,
                        height: 44,
                        child: Slider(
                          value: controller.volume
                              .clamp(0.0, 1.0)
                              .toDouble(),
                          onChanged: controller.definirVolume,
                          activeColor: const Color(0xFF2196F3),
                          inactiveColor: Colors.white24,
                          min: 0.0,
                          max: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                const Icon(
                  Icons.volume_down_rounded,
                  size: 16,
                  color: Colors.white38,
                ),
              ],
            ),
          ),

          // Layout principal
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Metadados da Música
                Column(
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      musica.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFFEFEFEF),
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 4,
                            offset: Offset(0, 1.5),
                          )
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                          width: 1,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          )
                        ],
                      ),
                      child: Text(
                        musica.artista.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF2196F3),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),

                // 2. O VINIL GIRANDO
                Container(
                  padding: const EdgeInsets.all(3.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF8E8E8E),
                        Color(0xFF3A3A3A),
                        Color(0xFFB8B8B8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.65),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF111111),
                    ),
                    child: RotationTransition(
                      turns: animacaoRotacao,
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: CapaAlbum(
                            caminhoCapa: musica.caminhoCapa,
                            tamanho: 126,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. BOTÕES GIGANTES + BARRA DA MÚSICA
                Column(
                  children: [
                    // Faixa: tamanho de DEDO
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 56,
                            minHeight: 56,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            controller.tocarAnteriorDaFila();
                          },
                          icon: const Icon(
                            Icons.skip_previous_rounded,
                            color: Colors.white70,
                            size: 44,
                          ),
                          tooltip: 'Anterior',
                        ),
                        const SizedBox(width: 14),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.06),
                          ),
                          child: IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 68,
                              minHeight: 68,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              controller.alternarPlayPause();
                            },
                            icon: Icon(
                              controller.estaTocando
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 54,
                            ),
                            tooltip: 'Tocar/pausar',
                          ),
                        ),
                        const SizedBox(width: 14),
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 56,
                            minHeight: 56,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            controller.tocarProximaDaFila();
                          },
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            color: Colors.white70,
                            size: 44,
                          ),
                          tooltip: 'Próxima',
                        ),
                        const SizedBox(width: 18),
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 44,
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
                            size: 26,
                            color: controller.modoShuffle !=
                                    'Desativado'
                                ? const Color(0xFF2196F3)
                                : Colors.white38,
                          ),
                          tooltip: 'Shuffle',
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Barra da música: LARGA e arrastável
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: BarraProgressoOndas(
                        posicao: controller.posicaoAtual,
                        duracao: controller.duracaoTotal,
                        aoArrastar: controller.posicionarEm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
