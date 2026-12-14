import 'package:flutter/material.dart';
import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/ipod/desenho/desenho_visor.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/barra_topo_ipod.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/indicador_conexao.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/view_menu_lista.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/view_tocando_vinil.dart';

class VisorLcd extends StatefulWidget {
  final ControladorIpod controller;

  const VisorLcd({
    super.key,
    required this.controller,
  });

  @override
  State<VisorLcd> createState() => _VisorLcdState();
}

class _VisorLcdState extends State<VisorLcd>
    with SingleTickerProviderStateMixin {
  late AnimationController _controladorRotacao;

  @override
  void initState() {
    super.initState();

    _controladorRotacao = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    if (widget.controller.estaTocando) {
      _controladorRotacao.repeat();
    }
  }

  @override
  void didUpdateWidget(
    covariant VisorLcd oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller.estaTocando) {
      _controladorRotacao.repeat();
    } else {
      _controladorRotacao.stop();
    }
  }

  @override
  void dispose() {
    _controladorRotacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool tocando =
        widget.controller.estadoAtual ==
            TelaEstado.tocandoPlayer;

    if (widget.controller.estadoAtual ==
        TelaEstado.carregando) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.black,
        ),
      );
    }

    return DesenhoVisor(
      estaTocando: tocando,

      // =====================================================
      // TOPO DO IPOD
      // =====================================================

      barraTopo: !tocando
          ? Stack(
              children: [
                const BarraTopoIpod(),

                Positioned(
                  top: 0,
                  right: 8,
                  bottom: 0,
                  child: Center(
                    child: IndicadorConexao(
                      controlador:
                          widget.controller,
                    ),
                  ),
                ),
              ],
            )
          : null,

      // =====================================================
      // CONTEÚDO INTERNO
      // =====================================================

      conteudoInterno: tocando
          ? ViewTocandoVinil(
              controller:
                  widget.controller,
              animacaoRotacao:
                  _controladorRotacao,
            )
          : ViewMenuLista(
              controller:
                  widget.controller,
            ),
    );
  }
}