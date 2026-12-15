import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/modelos/musica.dart';

import 'widgets/capa_album.dart';

// ==========================================================
// PLAYER COMPLETO — tela cheia moderna:
// capa gigante, progresso arrastável, botões enormes.
// Substitui a roda/visor LCD do iPod antigo.
// ==========================================================

class TelaPlayerCompleta extends StatelessWidget {
  const TelaPlayerCompleta({super.key});

  String _formatar(Duration d) {
    final int total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final int min = total ~/ 60;
    final int seg = total % 60;
    return '$min:${seg.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ControladorIpod c = Provider.of<ControladorIpod>(context);
    final Musica? musica = c.musicaAtiva;

    if (musica == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(
          child: Text(
            'Nada tocando.',
            style: TextStyle(color: Colors.white38, fontSize: 16),
          ),
        ),
      );
    }

    final int totalMs = c.durationTotal.inMilliseconds;
    final int posMs = c.posicaoAtual.inMilliseconds;
    final double maxMs = totalMs > 0 ? totalMs.toDouble() : 1.0;
    final double valor = posMs.toDouble().clamp(0.0, maxMs).toDouble();
    final int restMs = totalMs > posMs ? totalMs - posMs : 0;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1B1B1D),
              Color(0xFF141416),
              Color(0xFF101012),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---------- topo ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.pressionarBotaoMenu();
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      tooltip: 'Voltar',
                    ),
                    const Expanded(
                      child: Text(
                        'Tocando agora',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // ---------- capa gigante (quadrada, nunca esticada) ----------
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    double lado = box.maxWidth < box.maxHeight
                        ? box.maxWidth
                        : box.maxHeight;

                    // Em telas largas (Windows) limita o tamanho.
                    if (lado > 560) {
                      lado = 560;
                    }

                    return Center(
                      child: SizedBox(
                        width: lado,
                        height: lado,
                        child: CapaAlbum(
                          caminhoCapa: musica.caminhoCapa,
                          tamanho: lado,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ---------- título / artista / álbum ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Column(
                  children: [
                    Text(
                      musica.titulo,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${musica.artista} • ${musica.album}',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- progresso arrastável ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  children: [
                    Slider(
                      value: valor,
                      max: maxMs,
                      onChanged: (double v) {
                        c.posicionarEm(
                          Duration(milliseconds: v.round()),
                        );
                      },
                      activeColor: const Color(0xFFFFC94D),
                      inactiveColor: Colors.white24,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatar(c.posicaoAtual),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '-${_formatar(Duration(milliseconds: restMs))}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- controles gigantes ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.ativarsuffleGeral();
                      },
                      icon: Icon(
                        Icons.shuffle,
                        size: 26,
                        color: c.modoShuffle != 'Desativado'
                            ? const Color(0xFFFFC94D)
                            : Colors.white54,
                      ),
                      tooltip: 'Shuffle',
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.tocarAnteriorDaFila();
                      },
                      icon: const Icon(
                        Icons.skip_previous,
                        size: 42,
                        color: Colors.white,
                      ),
                      tooltip: 'Anterior',
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        c.alternarPlayPause();
                      },
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFFC94D),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x66FFC94D),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          c.estaTocando ? Icons.pause : Icons.play_arrow,
                          color: const Color(0xFF141414),
                          size: 44,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.tocarProximaDaFila();
                      },
                      icon: const Icon(
                        Icons.skip_next,
                        size: 42,
                        color: Colors.white,
                      ),
                      tooltip: 'Próxima',
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
