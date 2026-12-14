import 'package:flutter/material.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/controle/gerentes/gerente_conexao.dart';

class IndicadorConexao extends StatelessWidget {
  final ControladorIpod controlador;

  const IndicadorConexao({
    super.key,
    required this.controlador,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador.gerenteConexao,
      builder: (context, _) {
        final estado = controlador.estadoConexao;

        Color cor;

        switch (estado) {
          case EstadoConexao.testando:
            cor = Colors.orange;
            break;

          case EstadoConexao.boa:
            cor = Colors.green;
            break;

          case EstadoConexao.lenta:
            cor = Colors.amber;
            break;

          case EstadoConexao.offline:
            cor = Colors.red;
            break;
        }

        final double velocidade =
            controlador.velocidadeConexaoMbps;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cor.withOpacity(0.7),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: cor,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 6),

              Text(
                controlador.textoConexao,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),

              if (velocidade > 0 &&
                  estado != EstadoConexao.offline &&
                  estado != EstadoConexao.testando) ...[
                const SizedBox(width: 5),

                Text(
                  '${velocidade.toStringAsFixed(1)} Mbps',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 9,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}