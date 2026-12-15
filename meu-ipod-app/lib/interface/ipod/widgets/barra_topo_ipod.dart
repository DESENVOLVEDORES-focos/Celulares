import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../controle/controlador_ipod.dart';

// ==========================================================
// BARRA DE TOPO DO VISOR — no lugar dos botãozinhos:
// seta de voltar, play/pause e atalho pra tela do player.
// ==========================================================

class BarraTopoIpod extends StatelessWidget {
  final ControladorIpod controller;

  const BarraTopoIpod({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bool podeVoltar =
        controller.estadoAtual == TelaEstado.listaAlbuns ||
        controller.estadoAtual == TelaEstado.listaFaixas;

    final bool temMusica = controller.musicaAtiva != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 6),
      color: Colors.grey.shade400,
      child: Row(
        children: [
          if (podeVoltar)
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                controller.pressionarBotaoMenu();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Icon(
                  Icons.arrow_back,
                  size: 16,
                  color: Colors.black87,
                ),
              ),
            ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              "iPod",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                fontSize: 12,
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
                  horizontal: 6,
                  vertical: 4,
                ),
                child: Icon(
                  controller.estaTocando
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 16,
                  color: Colors.black87,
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
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Icon(
                  Icons.album_rounded,
                  size: 16,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
