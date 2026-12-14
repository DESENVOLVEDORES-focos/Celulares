import 'package:flutter/material.dart';

class BotaoDireita extends StatelessWidget {
  final VoidCallback onAvancarClique;
  final VoidCallback onAvancarSegurando;
  final VoidCallback onSoltarBotaoLateral;
  final double tamanhoRoda;

  const BotaoDireita({
    super.key,
    required this.onAvancarClique,
    required this.onAvancarSegurando,
    required this.onSoltarBotaoLateral,
    required this.tamanhoRoda,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 0,
      top: tamanhoRoda * 0.25,
      bottom: tamanhoRoda * 0.25,
      width: tamanhoRoda * 0.25,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAvancarClique,
        onLongPress: onAvancarSegurando,
        onLongPressEnd: (_) => onSoltarBotaoLateral(),
        child: const Center(
          child: Icon(Icons.fast_forward_rounded, color: Colors.black54, size: 26),
        ),
      ),
    );
  }
}
