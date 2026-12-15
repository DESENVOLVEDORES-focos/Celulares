import 'package:media_kit/media_kit.dart';

class GerentePlayer {
  // Motor de áudio com cache de 64 MB.
  final Player player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
    ),
  );

  double volume = 0.7;
  Duration posicaoAtual = Duration.zero;
  Duration duracaoTotal = Duration.zero;
  bool estaTocando = false;

  void inicializarVolume() {
    try {
      player.setVolume(volume * 100);
    } catch (e) {
      print("Erro ao definir volume inicial: $e");
    }
  }

  void aumentarVolume() {
    if (volume < 1.0) {
      volume = (volume + 0.05).clamp(0.0, 1.0);
      player.setVolume(volume * 100);
    }
  }

  void diminuirVolume() {
    if (volume > 0.0) {
      volume = (volume - 0.05).clamp(0.0, 1.0);
      player.setVolume(volume * 100);
    }
  }

  // ==========================================================
  // VOLUME DIRETO (slider do player — substitui o giro da roda)
  // ==========================================================

  void definirVolume(double nivel) {
    volume = nivel.clamp(0.0, 1.0).toDouble();
    player.setVolume(volume * 100);
  }

  void avancarSegundos(int segundos) {
    if (duracaoTotal.inMilliseconds > 0) {
      final novaPosicao =
          posicaoAtual + Duration(seconds: segundos);

      player.seek(
        novaPosicao < duracaoTotal
            ? novaPosicao
            : duracaoTotal,
      );
    }
  }

  void voltarSegundos(int segundos) {
    if (duracaoTotal.inMilliseconds > 0) {
      final novaPosicao =
          posicaoAtual - Duration(seconds: segundos);

      player.seek(
        novaPosicao > Duration.zero
            ? novaPosicao
            : Duration.zero,
      );
    }
  }

  void alternarPlayPause() {
    player.playOrPause();
  }

  // ==========================================================
  // POSIÇÃO ABSOLUTA (barra de progresso do player moderno)
  // ==========================================================

  void posicionar(Duration destino) {
    player.seek(destino);
  }

  void fecharPlayer() {
    player.dispose();
  }
}