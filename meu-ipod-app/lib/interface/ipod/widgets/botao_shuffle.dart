import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../controle/controlador_ipod.dart';

class BotaoShuffle extends StatefulWidget {
  final VoidCallback onShuffleArtista;
  final VoidCallback onShuffleGeral;

  const BotaoShuffle({
    super.key,
    required this.onShuffleArtista,
    required this.onShuffleGeral,
  });

  @override
  State<BotaoShuffle> createState() => _BotaoShuffleState();
}

class _BotaoShuffleState extends State<BotaoShuffle> {
  bool _pressionado = false;

  @override
  Widget build(BuildContext context) {
    // 🧠 Conecta com o cérebro do iPod para descobrir qual modo aleatório está ligado
    final controller = Provider.of<ControladorIpod>(context);
    final String modo = controller.modoShuffle;

    // Determina a cor física do LED indicador com base no estado do motor
    Color corLed = Colors.grey.shade800; // Desativado (Fosco/Apagado)
    if (modo == "Geral") {
      corLed = Colors.blueAccent; // Aleatório de Todas as Músicas (Azul Neon)
    } else if (modo != "Desativado") {
      corLed = Colors.greenAccent; // Aleatório dentro do Álbum (Verde Laser)
    }

    return Column(
      mainAxisSize: MainAxisSize.min, // Mantém o bloco compacto na carcaça
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 💡 O MINI LED INDICADOR RETRÔ: Acende ou apaga dependendo do estado real
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: corLed,
            boxShadow: [
              if (modo != "Desativado")
                BoxShadow(
                  color: corLed.withOpacity(0.5),
                  blurRadius: 6,
                  spreadRadius: 1.5,
                ),
            ],
          ),
        ),
        const SizedBox(height: 6), // Recuo simétrico entre a luz e a borda superior do botão

        // 🕹️ O SEU BOTÃO ORIGINAL INTEGRADO: Mantido com todos os seus efeitos intactos
        GestureDetector(
          onTapDown: (_) => setState(() => _pressionado = true),
          onTapUp: (_) => setState(() => _pressionado = false),
          onTapCancel: () => setState(() => _pressionado = false),
          onTap: () {
            widget.onShuffleArtista();
            HapticFeedback.mediumImpact();
          },
          onLongPress: () {
            widget.onShuffleGeral();
            HapticFeedback.heavyImpact();
          },
          child: AnimatedScale(
            scale: _pressionado ? 0.88 : 1.0, 
            duration: const Duration(milliseconds: 60),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 60),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _pressionado ? const Color(0xFF1E1E1E) : const Color(0xFF2D2D2D), 
                shape: BoxShape.circle,
                border: Border.all(
                  color: _pressionado ? Colors.white38 : Colors.white12, 
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(_pressionado ? 0.15 : 0.3),
                    blurRadius: _pressionado ? 2 : 5,
                    offset: Offset(0, _pressionado ? 1 : 3),
                  )
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.shuffle_rounded, 
                  // O ícone acende e fica branco brilhante quando o recurso está ativo
                  color: modo != "Desativado" ? Colors.white : Colors.white60, 
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
