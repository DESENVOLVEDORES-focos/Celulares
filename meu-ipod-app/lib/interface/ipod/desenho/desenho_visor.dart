import 'package:flutter/material.dart';

// ==========================================================
// ORGANIZAÇÃO DO CONTEÚDO — sem carcaça de iPod:
// nada de moldura cinza, borda preta ou margem de
// "visorzinho". O conteúdo ocupa a tela toda.
// ==========================================================

class DesenhoVisor extends StatelessWidget {
  final Widget conteudoInterno;
  final Widget? barraTopo;
  final bool estaTocando;

  const DesenhoVisor({
    super.key,
    required this.conteudoInterno,
    required this.estaTocando,
    this.barraTopo,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: estaTocando
          ? Center(child: conteudoInterno)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (barraTopo != null) barraTopo!,
                Expanded(child: conteudoInterno),
              ],
            ),
    );
  }
}
