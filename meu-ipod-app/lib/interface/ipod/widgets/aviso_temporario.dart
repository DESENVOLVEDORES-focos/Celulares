import 'package:flutter/material.dart';

import 'vidro.dart';

// ==========================================================
// AVISO TEMPORÁRIO — mensagens curtas (≈3 s) em vidro,
// mesma linguagem visual dos painéis do player. Sem
// diálogo, sem interromper a reprodução.
// ==========================================================

class AvisoTemporario extends StatelessWidget {
  final String texto;

  const AvisoTemporario({super.key, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Vidro(
      raio: 20,
      sigma: 18,
      cor: Colors.white.withOpacity(0.16),
      borda: Colors.white.withOpacity(0.22),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
