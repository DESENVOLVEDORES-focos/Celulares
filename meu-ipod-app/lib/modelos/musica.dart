class Musica {
  final String id;
  final String titulo;
  final String artista;
  final String album;

  // URL da música no Supabase
  final String url;

  // Mantido para compatibilidade com partes antigas do aplicativo
  final String caminhoAudio;

  // URL da capa do álbum ou do single
  final String caminhoCapa;

  final String? caminhoVideo;

  // ============================================================
  // NÚMERO DA FAIXA (da etiqueta ID3, quando existe)
  // ============================================================
  final int faixa;

  Musica({
    required this.id,
    required this.titulo,
    required this.artista,
    required this.album,
    required this.url,
    required this.caminhoAudio,
    required this.caminhoCapa,
    this.caminhoVideo,
    this.faixa = 0,
  });

  factory Musica.fromMap(Map<String, dynamic> map) {
    // URL do MP3
    final String urlMusica =
        map['url']?.toString() ??
        map['caminho_audio']?.toString() ??
        '';

    // URL da capa do álbum/single
    final String capa =
        map['capa']?.toString() ??
        map['caminho_capa']?.toString() ??
        '';

    return Musica(
      id: map['id']?.toString() ?? '',

      titulo:
          map['titulo']?.toString() ??
          'Música Desconhecida',

      artista:
          map['artista']?.toString() ??
          'Artista Desconhecido',

      album:
          map['album']?.toString() ??
          'Álbum Desconhecido',

      // URL do Supabase
      url: urlMusica,

      // Compatibilidade com o restante do aplicativo
      caminhoAudio: urlMusica,

      // Capa do álbum ou single
      caminhoCapa: capa,

      caminhoVideo:
          map['caminho_video']?.toString(),
      faixa: int.tryParse(
            map['faixa']?.toString() ?? '',
          ) ??
          0,
    );
  }
}


// ==========================================================
// MODELO AUXILIAR
// ==========================================================

class AlbumAgrupado {
  final String nome;
  final String artista;
  final String caminhoCapa;
  final List<Musica> faixas;

  AlbumAgrupado({
    required this.nome,
    required this.artista,
    required this.caminhoCapa,
    required this.faixas,
  });
}