import 'package:flutter/material.dart';

class DesenhoRoda extends StatelessWidget {
  final Widget sensorGestoRotacao;
  final VoidCallback onCliqueMenu;
  final VoidCallback onCliquePlay;
  final Widget areaCliqueEsquerda;
  final Widget areaCliqueDireita;
  final Widget areaCliqueCentral;

  const DesenhoRoda({
    super.key,
    required this.sensorGestoRotacao,
    required this.onCliqueMenu,
    required this.onCliquePlay,
    required this.areaCliqueEsquerda,
    required this.areaCliqueDireita,
    required this.areaCliqueCentral,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tamanhoRoda = constraints.maxWidth;

        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D4D4), // Cinza clássico original travado
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24, width: 2),
              ),
            ),
            Positioned(
              top: 14,
              child: IgnorePointer(
                child: const Text('MENU', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
              ),
            ),
            Positioned(
              bottom: 12,
              child: IgnorePointer(
                child: const Icon(Icons.play_arrow_rounded, color: Colors.black54, size: 26),
              ),
            ),
            Positioned(
              left: 16,
              child: IgnorePointer(child: areaCliqueEsquerda),
            ),
            Positioned(
              right: 16,
              child: IgnorePointer(child: areaCliqueDireita),
            ),
            IgnorePointer(child: areaCliqueCentral),
            Positioned.fill(child: sensorGestoRotacao),
          ],
        );
      },
    );
  }

  Widget construirCarcacaRoda({required BuildContext context, required BoxConstraints constraints}) {
    return this; 
  }
}
