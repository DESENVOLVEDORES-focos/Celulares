import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../modelos/musica.dart';
import 'leitor_id3.dart';

// ==========================================================
// ESCANEIA UMA PASTA DO CELULAR PROCURANDO MP3s
//
// Para cada arquivo:
//   1. Lê as etiquetas ID3 (título, artista, álbum, faixa)
//   2. Extrai a capa embutida, reduz e salva em cache
//   3. Monta o objeto Musica com o CAMINHO LOCAL do arquivo
//
// Tudo local: zero internet.
// ==========================================================

class LeitorLocal {
  // Profundidade máxima de subpastas (evita loops eternos).
  static const int _profundidadeMaxima = 10;

  Future<List<Musica>> escanearPasta(String raiz) async {
    final String caminho = _normalizarRaiz(raiz);
    final Directory inicio = Directory(caminho);

    if (!await _existeComNovaTentativa(inicio)) {
      print('❌ [Local] Pasta não existe: $caminho');
      return [];
    }

    print('🔎 [Local] Procurando MP3s em: $caminho');

    final List<File> arquivos = <File>[];
    await _coletar(inicio, arquivos, 0);

    // Ordem estável (por caminho) antes do processamento.
    arquivos.sort(
      (a, b) => a.path
          .toLowerCase()
          .compareTo(b.path.toLowerCase()),
    );

    print(
      '🎵 [Local] ${arquivos.length} arquivo(s) encontrado(s).',
    );

    if (arquivos.isEmpty) return [];

    final Directory dirCapas = await _pastaCapas();

    // chave (artista|álbum) → caminho da capa salva ('' = sem capa)
    final Map<String, String> cacheCapas = <String, String>{};

    final List<Musica> musicas = <Musica>[];
    final Set<String> capasUsadas = <String>{};

    int processadas = 0;

    for (final File arquivo in arquivos) {
      TagsMp3 tags = const TagsMp3();

      try {
        tags = await LeitorId3().ler(arquivo);
      } catch (erro) {
        print('⚠️ [Local] Tags falharam em $arquivo: $erro');
      }

      final String nomeArquivo = _ultimoSegmento(
        arquivo.path,
      );

      final String titulo = (tags.titulo != null)
          ? tags.titulo!
          : _semExtensao(nomeArquivo);

      final String artista = (tags.artista != null)
          ? tags.artista!
          : 'Artista Desconhecido';

      final String album = (tags.album != null)
          ? tags.album!
          : _nomeDaPastaPai(arquivo.path);

      final String caminhoCapa = await _capaDaMusica(
        tags: tags,
        artista: artista,
        album: album,
        dirCapas: dirCapas,
        cache: cacheCapas,
        usadas: capasUsadas,
      );

      musicas.add(
        Musica(
          id: arquivo.path,
          titulo: titulo,
          artista: artista,
          album: album,
          url: arquivo.path,
          caminhoAudio: arquivo.path,
          caminhoCapa: caminhoCapa,
          faixa: tags.faixa,
        ),
      );

      processadas++;

      if (processadas % 50 == 0) {
        print(
          '⏳ [Local] $processadas/${arquivos.length} analisadas...',
        );
      }
    }

    // Organiza: artista → álbum → nº da faixa → título.
    musicas.sort((a, b) {
      int c = a.artista
          .toLowerCase()
          .compareTo(b.artista.toLowerCase());
      if (c != 0) return c;

      c = a.album
          .toLowerCase()
          .compareTo(b.album.toLowerCase());
      if (c != 0) return c;

      final int fa = (a.faixa == 0) ? 9999 : a.faixa;
      final int fb = (b.faixa == 0) ? 9999 : b.faixa;
      if (fa != fb) return fa - fb;

      // Sem número de faixa: mantém a ordem dos arquivos.
      return a.url.toLowerCase().compareTo(b.url.toLowerCase());
    });

    await _limparCapasAntigas(dirCapas, capasUsadas);

    print(
      '✅ [Local] Biblioteca pronta: ${musicas.length} música(s).',
    );

    return musicas;
  }

  // ==========================================================
  // COLETA RECURSIVA DOS ARQUIVOS .mp3
  // ==========================================================

  Future<void> _coletar(
    Directory dir,
    List<File> saida,
    int nivel,
  ) async {
    if (nivel > _profundidadeMaxima) return;

    List<FileSystemEntity> itens;

    try {
      itens = await dir.list(followLinks: false).toList();
    } catch (_) {
      // Sem permissão nesta subpasta: ignora e segue.
      return;
    }

    for (final FileSystemEntity item in itens) {
      final String nome = _ultimoSegmento(item.path);

      if (nome.isEmpty || nome.startsWith('.')) continue;

      if (item is Directory) {
        await _coletar(item, saida, nivel + 1);
      } else if (item is File) {
        if (nome.toLowerCase().endsWith('.mp3')) {
          saida.add(item);
        }
      }
    }
  }

  // ==========================================================
  // CAPA: extrai, reduz e guarda em arquivo próprio
  // ==========================================================

  Future<String> _capaDaMusica({
    required TagsMp3 tags,
    required String artista,
    required String album,
    required Directory dirCapas,
    required Map<String, String> cache,
    required Set<String> usadas,
  }) async {
    if (tags.capaBruta == null) return '';

    final String chave =
        '${artista.toLowerCase()}|${album.toLowerCase()}';

    // Já vimos este álbum nesta rodada?
    if (cache.containsKey(chave)) {
      final String caminho = cache[chave]!;
      if (caminho.isNotEmpty) usadas.add(caminho);
      return caminho;
    }

    // Já existe de uma rodada anterior?
    final String caminho = dirCapas.path +
        Platform.pathSeparator +
        '${_hash(chave)}.png';

    if (await File(caminho).exists()) {
      cache[chave] = caminho;
      usadas.add(caminho);
      return caminho;
    }

    // Extrai e reduz pela primeira vez.
    final Uint8List? miniatura =
        await LeitorId3.prepararCapa(tags.capaBruta!);

    String salvo = '';

    if (miniatura != null) {
      try {
        await File(caminho).writeAsBytes(
          miniatura,
          flush: true,
        );
        salvo = caminho;
        usadas.add(caminho);
      } catch (erro) {
        print('⚠️ [Capa] Não consegui salvar: $erro');
      }
    }

    cache[chave] = salvo;

    return salvo;
  }

  Future<Directory> _pastaCapas() async {
    final Directory docs =
        await getApplicationDocumentsDirectory();

    final Directory capas = Directory(
      '${docs.path}${Platform.pathSeparator}capas',
    );

    if (!await capas.exists()) {
      await capas.create(recursive: true);
    }

    return capas;
  }

  // Remove capas de álbuns que não existem mais.
  Future<void> _limparCapasAntigas(
    Directory dirCapas,
    Set<String> usadas,
  ) async {
    try {
      final List<FileSystemEntity> arquivos =
          await dirCapas.list().toList();

      // Compara só pelo NOME do arquivo: os caminhos em `usadas`
      // podem ter "/" e o Windows devolve "\" — comparando o
      // caminho inteiro, ele apagava as capas recém-salvas.
      final Set<String> nomesUsados =
          usadas.map(_ultimoSegmento).toSet();

      for (final FileSystemEntity item in arquivos) {
        if (item is File &&
            !nomesUsados.contains(_ultimoSegmento(item.path))) {
          try {
            await item.delete();
          } catch (_) {
            // Melhor esforço.
          }
        }
      }
    } catch (_) {
      // Melhor esforço.
    }
  }

  // ==========================================================
  // UTILITÁRIOS
  // ==========================================================

  // Raiz de disco: "D:" vira "D:\" (o Windows às vezes
  // guarda sem a barra final) e remove espaços/aspas
  // invisíveis que fazem a checagem falhar à toa.
  String _normalizarRaiz(String raiz) {
    String c = raiz.trim().replaceAll('"', '');
    if (RegExp(r'^[A-Za-z]:$').hasMatch(c)) c = '$c\\';
    return c;
  }

  // No início do app o disco pode demorar um instante pra
  // responder (disco removível / acesso inicial): espera um
  // pouco e tenta de novo antes de desistir.
  Future<bool> _existeComNovaTentativa(Directory dir) async {
    if (await dir.exists()) return true;
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return dir.exists();
  }

  String _ultimoSegmento(String caminho) {
    final int corte = caminho.lastIndexOf(RegExp(r'[/\\]'));
    if (corte < 0) return caminho;
    return caminho.substring(corte + 1);
  }

  String _semExtensao(String nome) {
    final int corte = nome.lastIndexOf('.');
    if (corte <= 0) return nome;
    return nome.substring(0, corte);
  }

  String _nomeDaPastaPai(String caminho) {
    String c = caminho;

    final int fim = c.lastIndexOf(RegExp(r'[/\\]'));
    if (fim >= 0) c = c.substring(0, fim);

    final int inicio = c.lastIndexOf(RegExp(r'[/\\]'));
    if (inicio < 0) return 'Álbum Desconhecido';

    final String nome = c.substring(inicio + 1);

    return nome.isEmpty ? 'Álbum Desconhecido' : nome;
  }

  // FNV-1a: nomes de arquivo estáveis entre execuções.
  String _hash(String texto) {
    int h = 0x811C9DC5;

    for (final int b in texto.codeUnits) {
      h ^= b;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }

    return h.toRadixString(16).padLeft(8, '0');
  }
}
