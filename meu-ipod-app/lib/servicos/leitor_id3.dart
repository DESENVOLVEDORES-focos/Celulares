import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

// ==========================================================
// LEITOR DE ETIQUETAS ID3 (TUDO LOCAL, SEM INTERNET)
//
// Lê do próprio arquivo MP3:
//   - Título  (TIT2)
//   - Artista (TPE1 / TPE2)
//   - Álbum   (TALB)
//   - Faixa   (TRCK)
//   - Capa embutida (APIC)
//
// Funciona com ID3v2.2, v2.3, v2.4 e com o antigo ID3v1.
// ==========================================================

class TagsMp3 {
  final String? titulo;
  final String? artista;
  final String? album;
  final int faixa;
  final Uint8List? capaBruta;

  const TagsMp3({
    this.titulo,
    this.artista,
    this.album,
    this.faixa = 0,
    this.capaBruta,
  });
}

class LeitorId3 {
  // Limite de segurança para a tag (8 MB).
  static const int _limiteTag = 8 * 1024 * 1024;

  Future<TagsMp3> ler(File arquivo) async {
    RandomAccessFile? raf;

    try {
      raf = await arquivo.open();

      final int tamanho = await raf.length();

      TagsMp3 tags = const TagsMp3();

      // ------------------------------------------------------
      // ID3v2 (fica no INÍCIO do arquivo)
      // ------------------------------------------------------
      if (tamanho >= 10) {
        await raf.setPosition(0);
        final Uint8List cabecalho = await raf.read(10);

        if (cabecalho.length == 10 &&
            String.fromCharCodes(cabecalho, 0, 3) == 'ID3') {
          final int versao = cabecalho[3];
          final int flags = cabecalho[5];

          int tamanhoTag = _syncsafe(cabecalho, 6);

          if (tamanhoTag > _limiteTag) {
            tamanhoTag = _limiteTag;
          }

          final int totalLer = 10 + tamanhoTag;

          if (totalLer <= tamanho) {
            await raf.setPosition(0);
            final Uint8List dados = await raf.read(totalLer);

            tags = _analisarV2(dados, versao, flags, tamanhoTag);
          }
        }
      }

      // ------------------------------------------------------
      // ID3v1 (fica no FIM do arquivo) — só se faltou algo
      // ------------------------------------------------------
      final bool faltaInfo = tags.titulo == null ||
          tags.artista == null ||
          tags.album == null;

      if (faltaInfo && await raf.length() >= 128) {
        final int fim = await raf.length();
        await raf.setPosition(fim - 128);
        final Uint8List v1 = await raf.read(128);

        final TagsMp3 tagsV1 = _analisarV1(v1);

        tags = TagsMp3(
          titulo: tags.titulo ?? tagsV1.titulo,
          artista: tags.artista ?? tagsV1.artista,
          album: tags.album ?? tagsV1.album,
          faixa: tags.faixa,
          capaBruta: tags.capaBruta,
        );
      }

      return tags;
    } finally {
      await raf?.close();
    }
  }

  // ==========================================================
  // ID3v2
  // ==========================================================

  TagsMp3 _analisarV2(
    Uint8List d,
    int versao,
    int flags,
    int tamanhoTag,
  ) {
    int pos = 10;
    int fim = 10 + tamanhoTag;

    if (fim > d.length) {
      fim = d.length;
    }

    Uint8List corpo = d;

    // Unsincronização: onde aparecia 0xFF 0x00, o encoder
    // inseriu um 0x00 extra. Desfaz isso antes de analisar.
    if (flags & 0x80 != 0) {
      corpo = _desunsincronizacao(d, 10, fim);
      fim = corpo.length;
    }

    // Cabeçalho estendido (raro, mas existe).
    if (flags & 0x40 != 0 && pos + 4 <= fim) {
      final int tamExt = versao == 4
          ? _syncsafe(corpo, pos)
          : _be32(corpo, pos);

      if (tamExt > 0 && pos + tamExt < fim) {
        pos += (versao == 4) ? tamExt : tamExt + 4;
      } else if (tamExt <= 0) {
        pos += 4;
      }
    }

    String? titulo;
    String? artistaFaixa;
    String? artistaAlbum;
    String? album;
    int faixa = 0;
    Uint8List? capa;

    final int tamId = (versao == 2) ? 3 : 4;
    final int tamCab = (versao == 2) ? 6 : 10;

    while (pos + tamCab <= fim) {
      // Encontrou a área de padding (tudo zero): fim da tag.
      if (corpo[pos] == 0) {
        break;
      }

      final String id = String.fromCharCodes(
        corpo,
        pos,
        pos + tamId,
      );

      if (!RegExp(r'^[A-Za-z0-9]{3,4}$').hasMatch(id)) {
        break;
      }

      int tamanho;

      if (versao == 2) {
        tamanho = (corpo[pos + 3] << 16) |
            (corpo[pos + 4] << 8) |
            corpo[pos + 5];
      } else if (versao == 4) {
        tamanho = _syncsafe(corpo, pos + 4);

        // Alguns programas gravam o tamanho da v2.4 do jeito
        // "comum" (não-syncsafe). Se não encaixar, tenta assim.
        if (tamanho <= 0 || pos + tamCab + tamanho > fim) {
          final int alternativo = _be32(corpo, pos + 4);
          if (alternativo > 0 &&
              pos + tamCab + alternativo <= fim) {
            tamanho = alternativo;
          }
        }
      } else {
        tamanho = _be32(corpo, pos + 4);
      }

      if (tamanho <= 0 || pos + tamCab + tamanho > fim) {
        break;
      }

      final Uint8List payload = corpo.sublist(
        pos + tamCab,
        pos + tamCab + tamanho,
      );

      switch (id) {
        // v2.3 / v2.4
        case 'TIT2':
          titulo ??= _texto(payload);
          break;
        case 'TPE1':
          artistaFaixa ??= _texto(payload);
          break;
        case 'TPE2':
          artistaAlbum ??= _texto(payload);
          break;
        case 'TALB':
          album ??= _texto(payload);
          break;
        case 'TRCK':
          final String t = _texto(payload);
          faixa = int.tryParse(
                t.split('/').first.trim(),
              ) ??
              0;
          break;
        case 'APIC':
          capa ??= _extrairImagem(payload, versao);
          break;

        // v2.2 (antigo)
        case 'TT2':
          titulo ??= _texto(payload);
          break;
        case 'TP1':
          artistaFaixa ??= _texto(payload);
          break;
        case 'TAL':
          album ??= _texto(payload);
          break;
        case 'PIC':
          capa ??= _extrairImagem(payload, 2);
          break;
      }

      pos += tamCab + tamanho;
    }

    final String? artista =
        _vazio(artistaFaixa) ?? _vazio(artistaAlbum);

    return TagsMp3(
      titulo: _vazio(titulo),
      artista: artista,
      album: _vazio(album),
      faixa: faixa,
      capaBruta: capa,
    );
  }

  // ==========================================================
  // ID3v1 (o mais antigo: 128 bytes no fim do arquivo)
  // ==========================================================

  TagsMp3 _analisarV1(Uint8List b) {
    if (b.length < 128 ||
        String.fromCharCodes(b, 0, 3) != 'TAG') {
      return const TagsMp3();
    }

    String campo(int inicio, int tamanho) {
      return _limpar(
        latin1.decode(
          b.sublist(inicio, inicio + tamanho),
        ),
      );
    }

    return TagsMp3(
      titulo: _vazio(campo(3, 30)),
      artista: _vazio(campo(33, 30)),
      album: _vazio(campo(63, 30)),
    );
  }

  // ==========================================================
  // CAPA EMBUTIDA (APIC / PIC)
  // ==========================================================

  Uint8List? _extrairImagem(Uint8List p, int versao) {
    if (p.length < 6) return null;

    final int enc = p[0];
    int pos = 1;

    if (versao == 2) {
      // enc(1) + formato(3) + tipo(1) + descrição + imagem
      pos = 5;
    } else {
      // enc(1) + mime terminado em \0 + tipo(1) + descrição + imagem
      while (pos < p.length && p[pos] != 0) {
        pos++;
      }
      pos++; // pula o \0 do mime

      if (pos >= p.length) return null;
      pos++; // pula o tipo da imagem
    }

    // Descrição (terminada conforme a codificação do texto).
    if (enc == 1 || enc == 2) {
      // UTF-16: procura o terminador 00 00 em pares.
      if (pos + 1 < p.length &&
          ((p[pos] == 0xFE && p[pos + 1] == 0xFF) ||
              (p[pos] == 0xFF && p[pos + 1] == 0xFE))) {
        pos += 2; // pula o BOM
      }
      while (pos + 1 < p.length &&
          !(p[pos] == 0 && p[pos + 1] == 0)) {
        pos += 2;
      }
      pos += 2;
    } else {
      while (pos < p.length && p[pos] != 0) {
        pos++;
      }
      pos++;
    }

    if (pos >= p.length) return null;

    final Uint8List imagem = p.sublist(pos);

    if (!_pareceImagem(imagem)) return null;

    return imagem;
  }

  bool _pareceImagem(Uint8List b) {
    if (b.length < 24) return false;

    // JPEG
    if (b[0] == 0xFF && b[1] == 0xD8) return true;
    // PNG
    if (b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return true;
    }
    // GIF
    if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) {
      return true;
    }
    // BMP
    if (b[0] == 0x42 && b[1] == 0x4D) return true;
    // WEBP (RIFF....WEBP)
    if (b.length > 12 &&
        b[0] == 0x52 &&
        b[1] == 0x49 &&
        b[2] == 0x46 &&
        b[3] == 0x46 &&
        b[8] == 0x57 &&
        b[9] == 0x45 &&
        b[10] == 0x42 &&
        b[11] == 0x50) {
      return true;
    }

    return false;
  }

  // ==========================================================
  // DECODIFICAÇÃO DE TEXTO
  // ==========================================================

  String _texto(Uint8List p) {
    if (p.isEmpty) return '';

    final int enc = p[0];
    final Uint8List corpo = p.sublist(1);

    if (corpo.isEmpty) return '';

    try {
      switch (enc) {
        case 0: // ISO-8859-1 (Latin1)
          return _limpar(latin1.decode(corpo));

        case 1: // UTF-16 com BOM
          if (corpo.length >= 2) {
            if (corpo[0] == 0xFE && corpo[1] == 0xFF) {
              return _limpar(
                _utf16(corpo.sublist(2), Endian.big),
              );
            }
            if (corpo[0] == 0xFF && corpo[1] == 0xFE) {
              return _limpar(
                _utf16(corpo.sublist(2), Endian.little),
              );
            }
            return _limpar(_utf16(corpo, Endian.little));
          }
          return '';

        case 2: // UTF-16 sem BOM (sempre big endian)
          return _limpar(_utf16(corpo, Endian.big));

        default: // UTF-8
          return _limpar(
            utf8.decode(corpo, allowMalformed: true),
          );
      }
    } catch (_) {
      return _limpar(latin1.decode(corpo));
    }
  }

  String _utf16(Uint8List b, Endian ordem) {
    final ByteData dados = ByteData.sublistView(b);
    final List<int> codigos = <int>[];

    for (int i = 0; i + 1 < b.length; i += 2) {
      codigos.add(dados.getUint16(i, ordem));
    }

    // Dart já usa UTF-16 por baixo, então os pares de
    // surrogate (emoji) também funcionam.
    return String.fromCharCodes(codigos);
  }

  String _limpar(String s) {
    return s.replaceAll('\u0000', '').trim();
  }

  String? _vazio(String? s) {
    if (s == null) return null;
    final String t = s.trim();
    return t.isEmpty ? null : t;
  }

  // ==========================================================
  // UTILITÁRIOS
  // ==========================================================

  int _syncsafe(Uint8List b, int i) {
    return ((b[i] & 0x7F) << 21) |
        ((b[i + 1] & 0x7F) << 14) |
        ((b[i + 2] & 0x7F) << 7) |
        (b[i + 3] & 0x7F);
  }

  int _be32(Uint8List b, int i) {
    return (b[i] << 24) |
        (b[i + 1] << 16) |
        (b[i + 2] << 8) |
        b[i + 3];
  }

  Uint8List _desunsincronizacao(
    Uint8List d,
    int inicio,
    int fim,
  ) {
    final List<int> corpo = <int>[];

    for (int i = inicio; i < fim; i++) {
      corpo.add(d[i]);

      if (d[i] == 0xFF &&
          i + 1 < fim &&
          d[i + 1] == 0x00) {
        i++; // pula o 0x00 inserido pelo encoder
      }
    }

    final Uint8List saida = Uint8List(10 + corpo.length);
    saida.setRange(0, 10, d);
    saida.setRange(10, 10 + corpo.length, corpo);

    return saida;
  }

  // ==========================================================
  // CAPA → MINIATURA (reduz para 600px antes de salvar)
  // ==========================================================

  static Future<Uint8List?> prepararCapa(
    Uint8List bruta,
  ) async {
    try {
      final ui.Codec codec =
          await ui.instantiateImageCodec(
        bruta,
        targetWidth: 600,
      );

      final ui.Frame quadro =
          await codec.getNextFrame();

      final ByteData? dados = await quadro.image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      quadro.image.dispose();
      codec.dispose();

      if (dados == null) return null;

      return dados.buffer.asUint8List(
        dados.offsetInBytes,
        dados.lengthInBytes,
      );
    } catch (erro) {
      print('⚠️ [Capa] Imagem inválida: $erro');
      return null;
    }
  }
}
