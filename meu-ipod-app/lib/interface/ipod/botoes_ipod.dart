import 'dart:math';
import 'package:flutter/material.dart';
import 'package:meu_ipod_app/interface/ipod/desenho/desenho_roda.dart';

// ==========================================================
// RODA DO IPOD — só gira (seleciona) e aceita toque no centro.
// Os botãozinhos (MENU, play, avançar, voltar) foram removidos:
// agora tudo acontece no toque dentro do visor.
// ==========================================================

class BotoesIpod extends StatefulWidget {
  final VoidCallback onGirarHorario;
  final VoidCallback onGirarAntiHorario;
  final VoidCallback onCliqueCentral;

  const BotoesIpod({
    super.key,
    required this.onGirarHorario,
    required this.onGirarAntiHorario,
    required this.onCliqueCentral,
  });

  @override
  State<BotoesIpod> createState() => _BotoesIpodState();
}

class _BotoesIpodState extends State<BotoesIpod> {
  double _anguloAnterior = 0.0;
  double _acumuladorGiro = 0.0;
  final double _sensibilidadeGiro = 0.05;

  Offset _posicaoInicialToque = Offset.zero;
  bool _foiArrastado = false;

  double _obterAngulo(Offset pos, Size tam) {
    final double centroX = tam.width / 2;
    final double centroY = tam.height / 2;
    return atan2(pos.dy - centroY, pos.dx - centroX);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tam = Size(constraints.maxWidth, constraints.maxHeight);

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onPanStart: (d) {
            _posicaoInicialToque = d.localPosition;
            _anguloAnterior = _obterAngulo(d.localPosition, tam);
            _acumuladorGiro = 0.0;
            _foiArrastado = false;
          },
          onPanUpdate: (d) {
            if ((d.localPosition - _posicaoInicialToque).distance > 7) {
              _foiArrastado = true;
            }

            final double anguloAtual = _obterAngulo(d.localPosition, tam);
            double diferenca = anguloAtual - _anguloAnterior;
            if (diferenca > pi) diferenca -= 2 * pi;
            if (diferenca < -pi) diferenca += 2 * pi;
            _acumuladorGiro += diferenca;

            if (_acumuladorGiro >= _sensibilidadeGiro) {
              widget.onGirarAntiHorario();
              _acumuladorGiro = 0.0;
            } else if (_acumuladorGiro <= -_sensibilidadeGiro) {
              widget.onGirarHorario();
              _acumuladorGiro = 0.0;
            }
            _anguloAnterior = anguloAtual;
          },
          onPanEnd: (d) {
            if (_foiArrastado) return;

            // Toque simples no centro da roda = selecionar/abrir.
            final double centroX = tam.width / 2;
            final double centroY = tam.height / 2;
            final double dx = _posicaoInicialToque.dx - centroX;
            final double dy = _posicaoInicialToque.dy - centroY;
            final double distancia = sqrt(dx * dx + dy * dy);
            final double raioMax = tam.width / 2;

            if (distancia <= raioMax * 0.38) {
              widget.onCliqueCentral();
            }
          },
          child: DesenhoRoda(
            areaCliqueCentral: Container(
              width: constraints.maxWidth * 0.35,
              height: constraints.maxHeight * 0.35,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
