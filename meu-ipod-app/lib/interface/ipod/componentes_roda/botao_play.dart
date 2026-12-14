import 'package:flutter/material.dart';

class BotaoPlay extends StatelessWidget {
  final VoidCallback onCliquePlay;
  final double tamanhoRoda;

  const BotaoPlay({
    super.key,
    required this.onCliquePlay,
    required this.tamanhoRoda,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: tamanhoRoda * 0.22,
      right: tamanhoRoda * 0.22,
      height: tamanhoRoda * 0.25,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onCliquePlay,
        child: Container(
          alignment: Alignment.bottomCenter,
          padding: const EdgeInsets.only(bottom: 12),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.black54, size: 26),
        ),
      ),
    );
  }
}
