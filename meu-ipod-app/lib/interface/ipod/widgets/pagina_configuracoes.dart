import 'package:flutter/material.dart';

// ==========================================================
// PÁGINA DE CONFIGURAÇÕES — estrutura visual apenas.
// As opções serão adicionadas aqui no futuro, de forma
// planejada. Mantenha a página limpa até lá.
// ==========================================================

class PaginaConfiguracoes extends StatelessWidget {
  const PaginaConfiguracoes({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Configurações',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Em breve',
          style: TextStyle(
            color: Colors.white.withOpacity(0.55),
            fontSize: 12.5,
          ),
        ),
        // Opções futuras: adicione aqui, de forma
        // organizada e planejada.
      ],
    );
  }
}
