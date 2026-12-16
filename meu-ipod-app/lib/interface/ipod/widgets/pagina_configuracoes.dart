import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/servicos/config_app.dart';

// ==========================================================
// PÁGINA DE CONFIGURAÇÕES
//
// Para adicionar um novo modo de navegação:
//   1. inclua um item em `modosNavegacao` abaixo;
//   2. trate o id novo no switch de
//      tela_ipod_completo.dart (_biblioteca).
// As demais opções do app entram aqui no futuro, de
// forma organizada e planejada.
// ==========================================================

class PaginaConfiguracoes extends StatelessWidget {
  const PaginaConfiguracoes({super.key});

  // Registro dos modos de navegação da biblioteca.
  // 'carrossel_horizontal' = o launcher atual (padrão).
  // Futuro: 'carrossel_vertical' (aguardando referência
  // visual — não implementar antes dela).
  static const List<({String id, String nome})>
      modosNavegacao = [
    (
      id: 'carrossel_horizontal',
      nome: 'Launcher de carrossel horizontal',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final ConfigApp config = context.watch<ConfigApp>();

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
        const SizedBox(height: 20),
        SizedBox(
          width: 340,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Modo de navegação',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.70),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),
              for (final modo in modosNavegacao)
                _OpcaoNavegacao(
                  nome: modo.nome,
                  selecionada:
                      config.modoNavegacao == modo.id,
                  aoEscolher: () =>
                      config.definirModoNavegacao(modo.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// Linha de opção no padrão visual do app: cartão de
// vidro com borda suave e destaque azul quando ativo.
class _OpcaoNavegacao extends StatelessWidget {
  const _OpcaoNavegacao({
    required this.nome,
    required this.selecionada,
    required this.aoEscolher,
  });

  final String nome;
  final bool selecionada;
  final VoidCallback aoEscolher;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        aoEscolher();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white
              .withOpacity(selecionada ? 0.14 : 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selecionada
                ? const Color(0xFF7DDCFF)
                : Colors.white.withOpacity(0.14),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                nome,
                style: TextStyle(
                  color: Colors.white.withOpacity(
                    selecionada ? 1.0 : 0.85,
                  ),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (selecionada)
              const Icon(
                Icons.check_rounded,
                color: Color(0xFF7DDCFF),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}
