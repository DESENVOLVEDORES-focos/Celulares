import 'package:flutter/material.dart';

// ==========================================================
// DESENHO DA RODA — apenas o anel e o centro branco.
// Os rótulos MENU/play/avançar/voltar (botãozinhos) saíram.
// ==========================================================

class DesenhoRoda extends StatelessWidget {
  final Widget areaCliqueCentral;

  const DesenhoRoda({
    super.key,
    required this.areaCliqueCentral,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFD4D4D4),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24, width: 2),
          ),
        ),
        IgnorePointer(child: areaCliqueCentral),
      ],
    );
  }
}
