import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'vidro.dart';

// ==========================================================
// MENU INICIAL — primeira tela antes da biblioteca.
// Mesma identidade do player: cartões de vidro sobre o
// fundo com cor ambiente. Novas opções futuras: acrescente
// um _cartao abaixo (e o callback correspondente).
// ==========================================================

class MenuInicial extends StatelessWidget {
  final void Function() onBiblioteca;
  final void Function() onConfiguracoes;

  const MenuInicial({
    super.key,
    required this.onBiblioteca,
    required this.onConfiguracoes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Marca SAP (identidade SondAudioPlay).
        Vidro(
          raio: 18,
          sigma: 16,
          cor: Colors.white.withOpacity(0.14),
          borda: Colors.white.withOpacity(0.28),
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            child: const Text(
              'SAP',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'SondAudioPlay',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Escolha uma opção',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 24),
        _cartao(
          icone: Icons.music_note_rounded,
          titulo: 'Biblioteca',
          subtitulo: 'Artistas, álbuns e músicas',
          aoTocar: onBiblioteca,
        ),
        const SizedBox(height: 12),
        _cartao(
          icone: Icons.settings_rounded,
          titulo: 'Configurações',
          subtitulo: 'Animações e desempenho',
          aoTocar: onConfiguracoes,
        ),
        // Novas opções futuras: adicione aqui um _cartao.
      ],
    );
  }

  Widget _cartao({
    required IconData icone,
    required String titulo,
    required String subtitulo,
    required VoidCallback aoTocar,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        aoTocar();
      },
      child: Vidro(
        raio: 18,
        sigma: 18,
        cor: Colors.white.withOpacity(0.13),
        borda: Colors.white.withOpacity(0.18),
        child: Container(
          width: 320,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icone,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: TextStyle(
                        color:
                            Colors.white.withOpacity(0.68),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withOpacity(0.6),
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
