import 'package:flutter/material.dart';
import 'package:meu_ipod_app/interface/ipod/barra_progresso_ondas.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/capa_album.dart';
import '../../../controle/controlador_ipod.dart';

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

          // Camada do Layout Principal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              crossAxisAlignment: CrossAxisAlignment.center, 
              children: [
                // 1. Metadados da Música (Topo com a caixinha de destaque do Artista)
                Column(
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      musica.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 15, 
                        color: Color(0xFFEFEFEF),
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1.5))
                        ],
                      ), 
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),

                    // 🟥 ADICIONADO: A Caixinha de Destaque do Artista com fundo fosco e bordas suaves
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E), // Fundo fosco para contrastar com o metal
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05), // Mini borda cirúrgica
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
                        musica.artista.toUpperCase(), // Força caixa alta para dar cara de painel de som
                        style: const TextStyle(
                          color: Color(0xFF2196F3), // Azul brilhante reativo para destacar o texto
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
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        child: ClipOval(
                          child: CapaAlbum(caminhoCapa: musica.caminhoCapa, tamanho: 140), 
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. BLOCO DA BASE: Barras de volume e progresso juntas
                Column(
                  children: [
                    // INDICADOR DE VOLUME
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.volume_down_rounded, color: Colors.white24, size: 12),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 140, 
                          height: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: controller.volume, 
                              backgroundColor: Colors.white10,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue), 
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.volume_up_rounded, color: Colors.white24, size: 12),
                      ],
                    ),
                    const SizedBox(height: 8), 

                    // BARRA DE PROGRESSO COM ONDAS
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: BarraProgressoOndas(
                        posicao: controller.posicaoAtual,
                        duracao: controller.duracaoTotal,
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
