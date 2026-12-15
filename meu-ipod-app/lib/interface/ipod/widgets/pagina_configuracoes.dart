import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/servicos/config_app.dart';
import 'vidro.dart';

// ==========================================================
// PÁGINA DE CONFIGURAÇÕES — mesmo layout do player (fundo
// com cor ambiente + conteúdo central + barra embaixo).
//
// PARA ADICIONAR UM NOVO MODO DE ANIMAÇÃO:
// 1) acrescente uma entrada em `_modos` abaixo;
// 2) trate o id nos getters de `Efeitos` (config_app.dart).
// ==========================================================

class PaginaConfiguracoes extends StatelessWidget {
  const PaginaConfiguracoes({super.key});

  // (id, nome, descrição) — futuros modos entram aqui.
  static const List<(String, String, String)> _modos = [
    (
      'padrao',
      'Padrão',
      'Animações normais do aplicativo',
    ),
    (
      'leve',
      'Leve',
      'Reduz animações e remove desfoques pesados',
    ),
    // Ex.: ('ultra', 'Ultra leve', 'Sem animações'),
  ];

  @override
  Widget build(BuildContext context) {
    final String atual = ConfigApp.instancia.modoAnimacao;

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
          'Desempenho e animações',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 20),
        for (final modo in _modos) ...[
          _linha(
            id: modo.$1,
            nome: modo.$2,
            desc: modo.$3,
            selecionado: atual == modo.$1,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _linha({
    required String id,
    required String nome,
    required String desc,
    required bool selecionado,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ConfigApp.instancia.definirModo(id);
      },
      child: Vidro(
        raio: 16,
        sigma: 16,
        cor: Colors.white.withOpacity(
          selecionado ? 0.18 : 0.11,
        ),
        borda: Colors.white.withOpacity(
          selecionado ? 0.4 : 0.16,
        ),
        child: Container(
          width: 320,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: TextStyle(
                        color:
                            Colors.white.withOpacity(0.65),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (selecionado)
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF4C8DFF),
                  size: 22,
                )
              else
                Icon(
                  Icons.circle_outlined,
                  color: Colors.white.withOpacity(0.4),
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
