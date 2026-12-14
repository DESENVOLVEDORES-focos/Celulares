import 'package:flutter/material.dart';

class BotaoMenu extends StatelessWidget {
  final VoidCallback onCliqueMenu;
  final double tamanhoRoda;

  const BotaoMenu({
    super.key,
    required this.onCliqueMenu,
    required this.tamanhoRoda,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: tamanhoRoda * 0.22,
      right: tamanhoRoda * 0.22,
      height: tamanhoRoda * 0.25,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onCliqueMenu,
        child: Container(
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 14),
          child: const Text(
            'MENU',
            style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }
}
