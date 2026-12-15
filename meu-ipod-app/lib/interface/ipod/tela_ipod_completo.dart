import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'package:meu_ipod_app/interface/ipod/botoes_ipod.dart';
import 'visor_lcd.dart';

// ==========================================================
// TELA PRINCIPAL — SEM carcaça de iPod:
// o carrossel (a interface de verdade) ocupa a tela toda,
// tudo no toque, com os botões de controle visíveis.
// A roda embaixo fica para girar a seleção.
// ==========================================================

class TelaIpodCompleto extends StatelessWidget {
  const TelaIpodCompleto({super.key});

  void _dispararCliqueMecanico() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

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
        child: Column(
          children: [
            // ---------- CARROSSEL / LISTAS (tela toda, sem moldura) ----------
            Expanded(
              flex: 7,
              child: VisorLcd(controller: controller),
            ),

            // ---------- RODA (gira para selecionar, centro abre) ----------
            Expanded(
              flex: 3,
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tamanhoRoda = constraints.maxHeight * 0.9;
                    return Container(
                      width: tamanhoRoda,
                      height: tamanhoRoda,
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF777777),
                            Color(0xFF222222),
                            Color(0xFF999999),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.85),
                            blurRadius: 12,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF111111),
                        ),
                        child: BotoesIpod(
                          onGirarHorario: () {
                            controller.girarRodaHorario();
                            _dispararCliqueMecanico();
                          },
                          onGirarAntiHorario: () {
                            controller.girarRodaAntiHorario();
                            _dispararCliqueMecanico();
                          },
                          onCliqueCentral: () {
                            controller.pressionarBotaoCentral();
                            HapticFeedback.mediumImpact();
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
