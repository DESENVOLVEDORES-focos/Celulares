import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../controle/controlador_ipod.dart';

// ==========================================================
// BARRA DE CONTROLE — sem cara de iPod (sem "iPod" cinza).
// Fica no toque: voltar, título da tela, play/pause e
// atalho pra tela do player. Os botões ficam na tela.
// ==========================================================

class BarraTopoIpod extends StatelessWidget {
  final ControladorIpod controller;

  const BarraTopoIpod({
    super.key,
    required this.controller,
  });

  String get _titulo {
    switch (controller.estadoAtual) {
      case TelaEstado.listaArtistas:
        return 'Artistas';
      case TelaEstado.listaAlbuns:
        return 'Álbuns';
      case TelaEstado.listaFaixas:
        return 'Faixas';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool podeVoltar =
        controller.estadoAtual == TelaEstado.listaAlbuns ||
        controller.estadoAtual == TelaEstado.listaFaixas;

    final bool temMusica = controller.musicaAtiva != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      color: const Color(0xFF161616),
      child: Row(
        children: [
          if (podeVoltar)
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                controller.pressionarBotaoMenu();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: Colors.white70,
                ),
              ),
            ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          if (temMusica) ...[
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                controller.alternarPlayPause();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Icon(
                  controller.estaTocando
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                // Menu longo: abre a tela do player (vinil girando).
                controller.pressionarBotaoMenuLongo();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Icon(
                  Icons.album_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
