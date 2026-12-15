import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'package:meu_ipod_app/interface/ipod/botoes_ipod.dart';
import 'visor_lcd.dart';

// ==========================================================
// TELA PRINCIPAL — interface antiga restaurada:
// visor com as capas animadas + roda que gira para selecionar.
// SEM botãozinhos: tudo no toque (seta de voltar e controles
// ficam dentro do visor).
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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.35, 0.5, 0.65, 1.0],
            colors: [
              Color(0xFF333333),
              Color(0xFF222222),
              Color(0xFF444444),
              Color(0xFF1E1E1E),
              Color(0xFF141414),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---------- VISOR (a interface das capas de antes) ----------
              Expanded(
                flex: 7,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 12,
                    right: 10,
                    top: 12,
                    bottom: 8,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF666666),
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.7),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: VisorLcd(controller: controller),
                    ),
                  ),
                ),
              ),

              // ---------- RODA (só gira e seleciona — sem botãozinhos) ----------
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
      ),
    );
  }
}
