import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'package:meu_ipod_app/servicos/config_app.dart';

// ==========================================================
// VIDRO — superfície translúcida do app (barra, painéis,
// cartões, avisos). No modo leve o blur é removido
// automaticamente pela central Efeitos, mantendo a
// aparência (só sem o efeito pesado).
// ==========================================================

class Vidro extends StatelessWidget {
  final double raio;
  final double sigma;
  final Color cor;
  final Color? borda;
  final Widget child;

  const Vidro({
    super.key,
    required this.raio,
    required this.sigma,
    required this.cor,
    this.borda,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final Widget conteudo = Container(
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(raio),
        border: borda == null
            ? null
            : Border.all(color: borda!),
      ),
      child: child,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: Efeitos.desfoqueLigado
          ? BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
              ),
              child: conteudo,
            )
          : conteudo,
    );
  }
}
