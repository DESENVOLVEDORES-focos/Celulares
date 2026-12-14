import 'package:flutter/material.dart';

class BotaoCentral extends StatelessWidget {
  final VoidCallback onCliqueCentral;
  final double tamanhoRoda;

  const BotaoCentral({
    super.key,
    required this.onCliqueCentral,
    required this.tamanhoRoda,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onCliqueCentral,
        child: Container(
          width: tamanhoRoda * 0.35,
          height: tamanhoRoda * 0.35,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
        ),
      ),
    );
  }
}
