import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/interface/ipod/barra_progresso_ondas.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/capa_album.dart';
import '../../../controle/controlador_ipod.dart';

// ==========================================================
// TELA "TOCANDO" — o vinil girando de antes, agora com
// controles no toque: voltar, anterior/play/próxima,
// shuffle e o VOLUME NOVO (slider — o giro da roda não
// faz mais volume).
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

          // VOLTAR (antes era o botão MENU da roda)
          Positioned(
            top: 4,
            left: 4,
            child: IconButton(
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              padding: EdgeInsets.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                controller.pressionarBotaoMenu();
              },
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white54,
                size: 20,
              ),
              tooltip: 'Voltar',
            ),
          ),

          // Camada do Layout Principal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Metadados da Música
                Column(
                  children: [
                    const SizedBox(height: 14),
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

                    // Caixinha de destaque do artista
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

                // 2. O VINIL COM ARO CROMADO DE LUXO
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
                            tamanho: 130,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. CONTROLES + VOLUME NOVO + PROGRESSO
                Column(
                  children: [
                    // Controles de faixa no toque (antes: botãozinhos)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            controller.tocarAnteriorDaFila();
                          },
                          icon: const Icon(
                            Icons.skip_previous_rounded,
                            color: Colors.white70,
                            size: 26,
                          ),
                          tooltip: 'Anterior',
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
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
                            size: 34,
                          ),
                          tooltip: 'Tocar/pausar',
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            controller.tocarProximaDaFila();
                          },
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            color: Colors.white70,
                            size: 26,
                          ),
                          tooltip: 'Próxima',
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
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
                            size: 20,
                            color: controller.modoShuffle != 'Desativado'
                                ? const Color(0xFF2196F3)
                                : Colors.white38,
                          ),
                          tooltip: 'Shuffle',
                        ),
                      ],
                    ),

                    // VOLUME NOVO — slider no lugar do giro da roda
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.volume_down_rounded,
                          color: Colors.white24,
                          size: 14,
                        ),
                        SizedBox(
                          width: 150,
                          height: 26,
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
                        const Icon(
                          Icons.volume_up_rounded,
                          color: Colors.white24,
                          size: 14,
                        ),
                      ],
                    ),

                    // BARRA DE PROGRESSO COM ONDAS (arrastável)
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
