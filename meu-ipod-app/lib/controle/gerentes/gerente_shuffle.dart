import 'dart:math';
import '../../modelos/musica.dart';

class GerenteShuffle {
  List<Musica> filaReproducao = [];
  int indiceFilaAtual = 0;
  String modoShuffle = "Desativado";

  // ==========================================================
  // SHUFFLE POR ARTISTA
  // ==========================================================

  void configurarShuffleArtista(
    Musica musicaAtiva,
    List<Musica> todasAsMusicas,
  ) {
    final List<Musica> musicasDoArtista = todasAsMusicas
        .where(
          (m) => m.artista == musicaAtiva.artista,
        )
        .toList();

    if (musicasDoArtista.isEmpty) {
      limparShuffle();
      return;
    }

    musicasDoArtista.shuffle(Random());

    filaReproducao = musicasDoArtista;

    // Garante que a música atual fique em primeiro.
    _travarMusicaNoTopo(musicaAtiva);

    indiceFilaAtual = 0;
    modoShuffle = "Artista: ${musicaAtiva.artista}";

    print(
      "🔀 Shuffle do artista ativado: "
      "${musicaAtiva.artista} "
      "(${filaReproducao.length} músicas).",
    );
  }

  // ==========================================================
  // SHUFFLE GERAL
  // ==========================================================

  void configurarShuffleGeral(
    Musica? musicaAtiva,
    List<Musica> todasAsMusicas,
  ) {
    if (todasAsMusicas.isEmpty) {
      limparShuffle();
      return;
    }

    // Copia a biblioteca atual.
    // Não depende mais de arquivos locais/assets.
    filaReproducao = List<Musica>.from(
      todasAsMusicas,
    );

    // Embaralha a fila inteira.
    filaReproducao.shuffle(Random());

    // Mantém a música atual como primeira da fila.
    if (musicaAtiva != null) {
      _travarMusicaNoTopo(musicaAtiva);
    }

    indiceFilaAtual = 0;
    modoShuffle = "Geral";

    print(
      "🔀 Shuffle Global ativado "
      "(${filaReproducao.length} músicas).",
    );
  }

  // ==========================================================
  // SHUFFLE DO ÁLBUM (clique normal no botão)
  // ==========================================================

  void configurarShuffleAlbum(
    List<Musica> musicasDoAlbum,
    Musica? musicaAtiva,
  ) {
    if (musicasDoAlbum.isEmpty) {
      limparShuffle();
      return;
    }

    // Copia e embaralha só as faixas deste álbum.
    filaReproducao = List<Musica>.from(musicasDoAlbum);
    filaReproducao.shuffle(Random());

    // A música atual fica em primeiro.
    if (musicaAtiva != null) {
      _travarMusicaNoTopo(musicaAtiva);
    }

    indiceFilaAtual = 0;
    modoShuffle = "Album";

    print(
      "🔀 Shuffle do álbum ativado "
      "(${filaReproducao.length} músicas).",
    );
  }

  // ==========================================================
  // COLOCAR MÚSICA ATUAL NO TOPO
  // ==========================================================

  void _travarMusicaNoTopo(Musica musicaAtiva) {
    final int indiceAtual = filaReproducao.indexWhere(
      (m) => _mesmaMusica(m, musicaAtiva),
    );

    if (indiceAtual == -1) {
      return;
    }

    final Musica musica = filaReproducao.removeAt(
      indiceAtual,
    );

    filaReproducao.insert(0, musica);
  }

  // ==========================================================
  // IDENTIFICAÇÃO DA MÚSICA
  // ==========================================================

  bool _mesmaMusica(
    Musica a,
    Musica b,
  ) {
    // A URL é a identidade mais segura agora,
    // pois as músicas são arquivos locais do celular.
    if (a.url.isNotEmpty && b.url.isNotEmpty) {
      return a.url == b.url;
    }

    // Fallback para IDs antigos.
    return a.id == b.id;
  }

  // ==========================================================
  // PRÓXIMA MÚSICA
  // ==========================================================

  Musica? obterProximaMusica() {
    if (filaReproducao.isEmpty) {
      return null;
    }

    if (indiceFilaAtual < filaReproducao.length - 1) {
      indiceFilaAtual++;

      final Musica proxima =
          filaReproducao[indiceFilaAtual];

      print(
        "🔀 Próxima do shuffle: "
        "${proxima.artista} - ${proxima.titulo}",
      );

      return proxima;
    }

    print("🔀 Fim da fila de shuffle.");

    limparShuffle();

    return null;
  }

  // ==========================================================
  // FAIXA ANTERIOR DA FILA
  // ==========================================================

  Musica? obterMusicaAnterior() {
    if (filaReproducao.isEmpty) {
      return null;
    }

    // No início da fila: reabre a primeira (reinicia).
    if (indiceFilaAtual > 0) {
      indiceFilaAtual--;
    }

    final Musica anterior = filaReproducao[indiceFilaAtual];

    print(
      "⏮️ Anterior do shuffle: "
      "${anterior.artista} - ${anterior.titulo}",
    );

    return anterior;
  }

  // ==========================================================
  // LIMPAR SHUFFLE
  // ==========================================================

  void limparShuffle() {
    filaReproducao.clear();
    indiceFilaAtual = 0;
    modoShuffle = "Desativado";
  }
}