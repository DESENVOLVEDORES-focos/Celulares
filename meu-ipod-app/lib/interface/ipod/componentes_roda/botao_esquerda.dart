import 'package:flutter/material.dart';

class BotaoEsquerda extends StatelessWidget {
  final VoidCallback onVoltarClique;
  final VoidCallback onVoltarSegurando;
  final VoidCallback onSoltarBotaoLateral;
  final double tamanhoRoda;

  const BotaoEsquerda({
    super.key,
    required this.onVoltarClique,
    required this.onVoltarSegurando,
    required this.onSoltarBotaoLateral,
    required this.tamanhoRoda,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: tamanhoRoda * 0.25,
      bottom: tamanhoRoda * 0.25,
      width: tamanhoRoda * 0.25,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onVoltarClique,
        onLongPress: onVoltarSegurando,
        onLongPressEnd: (_) => onSoltarBotaoLateral(),
        child: const Center(
          child: Icon(Icons.fast_rewind_rounded, color: Colors.black54, size: 26),
        ),
      ),
    );
  }
}
