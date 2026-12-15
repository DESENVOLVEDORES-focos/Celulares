import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'visor_lcd.dart';

// ==========================================================
// TELA PRINCIPAL — sem roda, sem carcaça de iPod.
// O carrossel É a interface: mexe tudo no toque
// (dedo no celular, mouse no PC). Os controles
// (voltar, play, player) ficam visíveis na tela.
// ==========================================================

class TelaIpodCompleto extends StatelessWidget {
  const TelaIpodCompleto({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<ControladorIpod>(context);

    // Primeira execução (ou pasta sem MP3s): escolher pasta.
    if (controller.precisaEscolherPasta) {
      return EscolherPasta(
        aviso: controller.avisoPasta,
        onEscolher: controller.definirPasta,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: SafeArea(
        child: VisorLcd(controller: controller),
      ),
    );
  }
}
