import 'package:flutter/material.dart';

// ==========================================================
// BARRA DE PROGRESSO COM ONDAS — agora arrastável:
// toque ou arraste para posicionar a música.
// ==========================================================

class BarraProgressoOndas extends StatelessWidget {
  final Duration posicao;
  final Duration duracao;

  // Callback opcional: recebe o destino do arrasto.
  final void Function(Duration destino)? aoArrastar;

  const BarraProgressoOndas({
    super.key,
    required this.posicao,
    required this.duracao,
    this.aoArrastar,
  });

  String _formatarTempo(Duration duration) {
    // 🛡️ TRAVA PROTETORA: Força conversão rígida em inteiros positivos sem travar o app
    final int totalSegundosOnde = duration.inSeconds.abs();
    final int minutosPuros = (totalSegundosOnde ~/ 60) % 60;
    final int segundosPuros = totalSegundosOnde % 60;

    String doisDigitos(int n) => n.toString().padLeft(2, "0");
    return "${doisDigitos(minutosPuros)}:${doisDigitos(segundosPuros)}";
  }

  void _posicionarNoToque(Offset globalPosition, BuildContext context) {
    if (aoArrastar == null || duracao.inMilliseconds <= 0) return;

    final RenderBox? box =
        context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final double x = box.globalToLocal(globalPosition).dx;
    final double fracao =
        (x / box.size.width).clamp(0.0, 1.0).toDouble();

    aoArrastar!(
      Duration(
        milliseconds: (duracao.inMilliseconds * fracao).round(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int duracaoMs = duracao.inMilliseconds;

    // 🧠 PROTEÇÃO DINÂMICA: Ajusta a posição de forma reativa impedindo que ela estoure limites
    final int limiteMaximo = duracaoMs > 0 ? duracaoMs : 1;
    final int posicaoMs = posicao.inMilliseconds.clamp(0, limiteMaximo);

    // Calcula a porcentagem real da música correndo (0.0 a 1.0)
    final double progresso = duracaoMs > 0 ? (posicaoMs / duracaoMs) : 0.0;

    // Calcula o tempo restante real (Contagem Regressiva clássica do iPod)
    final int restoMs = duracaoMs > 0 ? (duracaoMs - posicaoMs) : 0;
    final Duration tempoRestante = Duration(milliseconds: restoMs);

    return GestureDetector(
      onHorizontalDragUpdate: (d) =>
          _posicionarNoToque(d.globalPosition, context),
      onTapUp: (d) => _posicionarNoToque(d.globalPosition, context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 📊 LINHA DE PROGRESSO TRADICIONAL (Preta com Fundo Cinza Claro)
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progresso.clamp(0.0, 1.0),
                backgroundColor: Colors.black12,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.black87,
                ),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 6),
            // CONTADORES DE MINUTAGEM REAIS DO MP3
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatarTempo(
                    Duration(milliseconds: posicaoMs),
                  ),
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "-${_formatarTempo(tempoRestante)}",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
