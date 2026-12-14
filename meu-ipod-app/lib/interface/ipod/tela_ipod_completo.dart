import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/botao_shuffle.dart';
import 'package:meu_ipod_app/interface/ipod/botoes_ipod.dart'; 
import 'visor_lcd.dart';

class TelaIpodCompleto extends StatefulWidget {
  const TelaIpodCompleto({super.key});
  @override
  State<TelaIpodCompleto> createState() => _TelaIpodCompletoState();
}

class _TelaIpodCompletoState extends State<TelaIpodCompleto> {
  Timer? _timerBusca;

  void _dispararCliqueMecanico() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  void _pararBuscaContinua() {
    _timerBusca?.cancel();
    _timerBusca = null;
  }

  @override
  void dispose() {
    _pararBuscaContinua();
    super.dispose();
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
            colors: [Color(0xFF333333), Color(0xFF222222), Color(0xFF444444), Color(0xFF1E1E1E), Color(0xFF141414)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 7,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 10, top: 12, bottom: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF666666), width: 2.0),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.7), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, 4))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: VisorLcd(controller: controller),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final tamanhoRoda = constraints.maxHeight * 0.85; 
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(width: 44), 
                          Container(
                            width: tamanhoRoda,
                            height: tamanhoRoda,
                            padding: const EdgeInsets.all(2.5), 
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF777777), Color(0xFF222222), Color(0xFF999999)],
                              ),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.85), blurRadius: 12, spreadRadius: 1, offset: const Offset(0, 4))],
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(1.5), 
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF111111)),
                              child: BotoesIpod(
                                onGirarHorario: () { controller.moverParaBaixoOuAumentarVolume(); _dispararCliqueMecanico(); },
                                onGirarAntiHorario: () { controller.moverParaCimaOuDiminuirVolume(); _dispararCliqueMecanico(); },
                                onCliqueCentral: () { controller.pressionarBotaoCentral(); HapticFeedback.mediumImpact(); },
                                onCliqueMenu: () { controller.pressionarBotaoMenu(); HapticFeedback.mediumImpact(); },
                                onCliqueMenuLongo: () { controller.pressionarBotaoMenuLongo(); HapticFeedback.heavyImpact(); },
                                onCliquePlay: () { controller.alternarPlayPause(); HapticFeedback.mediumImpact(); },
                                onAvancarClique: () { controller.avancarDezSegundos(); HapticFeedback.mediumImpact(); },
                                onVoltarClique: () { controller.voltarDezSegundos(); HapticFeedback.mediumImpact(); },
                                onAvancarSegurando: () { _timerBusca = Timer.periodic(const Duration(milliseconds: 150), (timer) { controller.avancarUmSegundo(); HapticFeedback.selectionClick(); }); },
                                onVoltarSegurando: () { _timerBusca = Timer.periodic(const Duration(milliseconds: 150), (timer) { controller.voltarUmSegundo(); HapticFeedback.selectionClick(); }); },
                                onSoltarBotaoLateral: _pararBuscaContinua,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          BotaoShuffle(
                            onShuffleArtista: () => controller.activarShuffleArtista(),
                            onShuffleGeral: () => controller.ativarsuffleGeral(),
                          ),
                        ],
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
