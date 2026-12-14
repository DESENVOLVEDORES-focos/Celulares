import 'dart:math';
import 'package:flutter/material.dart';
import 'package:meu_ipod_app/interface/ipod/desenho/desenho_roda.dart';

class BotoesIpod extends StatefulWidget {
  final VoidCallback onGirarHorario;
  final VoidCallback onGirarAntiHorario;
  final VoidCallback onCliqueCentral;
  final VoidCallback onCliqueMenu;
  // 🟥 ADICIONADO: Nova assinatura de método para passar o evento ao chassi principal
  final VoidCallback onCliqueMenuLongo;
  final VoidCallback onCliquePlay;
  final VoidCallback onAvancarClique;
  final VoidCallback onVoltarClique;
  final VoidCallback onAvancarSegurando;
  final VoidCallback onVoltarSegurando;
  final VoidCallback onSoltarBotaoLateral;

  const BotoesIpod({
    super.key,
    required this.onGirarHorario,
    required this.onGirarAntiHorario,
    required this.onCliqueCentral,
    required this.onCliqueMenu,
    required this.onCliqueMenuLongo, // Campo obrigatório instanciado no construtor
    required this.onCliquePlay,
    required this.onAvancarClique,
    required this.onVoltarClique,
    required this.onAvancarSegurando,
    required this.onVoltarSegurando,
    required this.onSoltarBotaoLateral,
  });

  @override
  State<BotoesIpod> createState() => _BotoesIpodState();
}

class _BotoesIpodState extends State<BotoesIpod> {
  double _anguloAnterior = 0.0;
  double _acumuladorGiro = 0.0;
  final double _sensibilidadeGiro = 0.05; // Rotação rápida calibrada!

  Offset _posicaoInicialToque = Offset.zero;
  bool _foiArrastado = false;
  bool _segurandoBotao = false;
  DateTime _instanteToqueInicial = DateTime.now();

  double _obterAngulo(Offset pos, Size tam) {
    final double centroX = tam.width / 2;
    final double centroY = tam.height / 2;
    return atan2(pos.dy - centroY, pos.dx - centroX);
  }

  void _avaliarPressaoLonga(Offset pos, Size tam) {
    if (_foiArrastado || _segurandoBotao) return;
    final double centroX = tam.width / 2;
    final double centroY = tam.height / 2;
    final double dx = pos.dx - centroX;
    final double dy = pos.dy - centroY;
    final double angulo = atan2(dy, dx);
    final double distancia = sqrt(dx * dx + dy * dy);
    final double raioMax = tam.width / 2;

    if (distancia <= raioMax * 0.38) return;

    if (angulo > 3 * pi / 4 || angulo < -3 * pi / 4) {
      _segurandoBotao = true;
      widget.onVoltarSegurando();
    } else if (angulo >= -pi / 4 && angulo <= pi / 4) {
      _segurandoBotao = true;
      widget.onAvancarSegurando();
    }
  }

  void _processarCliqueFinal(Offset pos, Size tam) {
    if (_segurandoBotao) {
      widget.onSoltarBotaoLateral();
      _segurandoBotao = false;
      return;
    }
    final double centroX = tam.width / 2;
    final double centroY = tam.height / 2;
    final double dx = pos.dx - centroX;
    final double dy = pos.dy - centroY;
    final double distancia = sqrt(dx * dx + dy * dy);
    final double raioMax = tam.width / 2;

    if (distancia <= raioMax * 0.38) {
      widget.onCliqueCentral();
      return;
    }

    final double angulo = atan2(dy, dx);

    // ⏱️ CÁLCULO DE DIFERENÇA DE TEMPO: Descobre há quantos milissegundos o dedo está parado no mesmo ponto
    final int duracaoToque = DateTime.now().difference(_instanteToqueInicial).inMilliseconds;

    if (angulo >= -3 * pi / 4 && angulo <= -pi / 4) {
      // 🟥 TRAVA DE HARDWARE: Se o toque no botão MENU durou mais de 450ms, dispara o pulo longo!
      if (duracaoToque >= 450) {
        widget.onCliqueMenuLongo();
      } else {
        widget.onCliqueMenu(); // Clique rápido normal
      }
    } else if (angulo >= pi / 4 && angulo <= 3 * pi / 4) {
      widget.onCliquePlay();
    } else if (angulo > 3 * pi / 4 || angulo < -3 * pi / 4) {
      widget.onVoltarClique();
    } else {
      widget.onAvancarClique();
    }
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
            _segurandoBotao = false;
            _instanteToqueInicial = DateTime.now(); // Grava o milissegundo exato do clique mestre
          },
          onPanUpdate: (d) {
            final dToque = DateTime.now().difference(_instanteToqueInicial).inMilliseconds;
            if (dToque > 400 && !_foiArrastado) _avaliarPressaoLonga(_posicaoInicialToque, tam);

            if ((d.localPosition - _posicaoInicialToque).distance > 7) {
              _foiArrastado = true;
              if (_segurandoBotao) {
                widget.onSoltarBotaoLateral();
                _segurandoBotao = false;
              }
            }

            double anguloAtual = _obterAngulo(d.localPosition, tam);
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
            if (!_foiArrastado) _processarCliqueFinal(_posicaoInicialToque, tam);
            else if (_segurandoBotao) {
              widget.onSoltarBotaoLateral();
              _segurandoBotao = false;
            }
          },
          child: DesenhoRoda(
            sensorGestoRotacao: const SizedBox.shrink(),
            onCliqueMenu: widget.onCliqueMenu,
            onCliquePlay: widget.onCliquePlay,
            areaCliqueEsquerda: const Icon(Icons.fast_rewind_rounded, color: Colors.black54, size: 26),
            areaCliqueDireita: const Icon(Icons.fast_forward_rounded, color: Colors.black54, size: 26),
            areaCliqueCentral: Container(
              width: constraints.maxWidth * 0.35,
              height: constraints.maxHeight * 0.35,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        );
      },
    );
  }
}
