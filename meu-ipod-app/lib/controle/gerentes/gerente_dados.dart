import 'dart:math';

import '../../../modelos/musica.dart';
import '../../../servicos/leitor_local.dart';

class GerenteDados {
  // ============================================================
  // Leitor LOCAL: varre a pasta de música escolhida no
  // celular (nada de Supabase / internet).
  // ============================================================
  final LeitorLocal leitor = LeitorLocal();

  // Pasta de música definida pelo controlador antes de
  // chamar atualizarBanco(). Null = ainda não escolhida.
  String? pastaEscolhida;

  List<Musica> todasAsMusicas = [];
  List<String> artistas = [];
  List<String> albuns = [];
  List<Musica> faixasFiltradas = [];

  Future<void> atualizarBanco() async {
    final String? pasta = pastaEscolhida;

    if (pasta == null || pasta.isEmpty) {
      todasAsMusicas = [];
      artistas = [];
      albuns = [];
      faixasFiltradas = [];
      return;
    }

    todasAsMusicas = await leitor.escanearPasta(pasta);

    artistas = todasAsMusicas
        .map((m) => m.artista)
        .toSet()
        .toList();
  }

  // MOTOR DE SHUFFLE SMART ROUND-ROBIN
  // Garante uma mistura equilibrada entre os artistas.
  List<Musica> misturarBibliotecaDeFormaEquilibrada() {
    if (todasAsMusicas.isEmpty) return [];

    final random = Random();

    // Separa as músicas por artista.
    final Map<String, List<Musica>> baldesPorArtista = {};

    for (final musica in todasAsMusicas) {
      baldesPorArtista
          .putIfAbsent(musica.artista, () => [])
          .add(musica);
    }

    // Embaralha as músicas de cada artista.
    for (final artista in baldesPorArtista.keys) {
      baldesPorArtista[artista]!.shuffle(random);
    }

    // Converte os artistas em listas independentes.
    final List<List<Musica>> listaDeBaldes =
        baldesPorArtista.values.toList();

    final List<Musica> filaFinalMisturada = [];

    // Round-Robin.
    while (listaDeBaldes.isNotEmpty) {
      // Muda a ordem dos artistas a cada rodada.
      listaDeBaldes.shuffle(random);

      for (int i = listaDeBaldes.length - 1; i >= 0; i--) {
        final baldeAtual = listaDeBaldes[i];

        if (baldeAtual.isNotEmpty) {
          filaFinalMisturada.add(
            baldeAtual.removeAt(0),
          );
        }

        // Remove o artista quando suas músicas acabam.
        if (baldeAtual.isEmpty) {
          listaDeBaldes.removeAt(i);
        }
      }
    }

    return filaFinalMisturada;
  }
}
