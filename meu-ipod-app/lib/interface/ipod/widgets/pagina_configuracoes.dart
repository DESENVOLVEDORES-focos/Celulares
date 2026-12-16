import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/interface/ipod/widgets/pagina_modo_navegacao.dart';
import 'package:meu_ipod_app/servicos/config_app.dart';

// ==========================================================
// PÁGINA PRINCIPAL DE CONFIGURAÇÕES
//
// Cada seção é um botão que abre sua própria página.
// Próximas seções entram aqui como novos botões, de
// forma organizada e planejada.
// ==========================================================

class PaginaConfiguracoes extends StatelessWidget {
  const PaginaConfiguracoes({
    super.key,
    required this.aoAbrirModos,
  });

  /// Abre a página de escolha do modo de navegação.
  final VoidCallback aoAbrirModos;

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
          child: _BotaoSecao(
            titulo: 'Modo de navegação',
            subtitulo:
                PaginaModoNavegacao.nomeDoModo(
              config.modoNavegacao,
            ),
            aoAbrir: aoAbrirModos,
          ),
        ),
      ],
    );
  }
}

// Botão de seção: cartão de vidro com título, resumo
// do valor atual e seta — padrão da página.
class _BotaoSecao extends StatelessWidget {
  const _BotaoSecao({
    required this.titulo,
    required this.subtitulo,
    required this.aoAbrir,
  });

  final String titulo;
  final String subtitulo;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        aoAbrir();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.14),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.55),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
