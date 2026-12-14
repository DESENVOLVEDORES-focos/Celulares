import 'package:flutter/material.dart';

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
    return Container(
      width: double.infinity,
      height: double.infinity,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E6E6), // Cinza LCD clássico do iPod
        border: Border.all(color: Colors.black, width: 3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: estaTocando
          ? Center(
              child: conteudoInterno, // 🎯 Centralização absoluta preservada
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (barraTopo != null) barraTopo!,
                Expanded(
                  child: conteudoInterno,
                ),
              ],
            ),
    );
  }
}
