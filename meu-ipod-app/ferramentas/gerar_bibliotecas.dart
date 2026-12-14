import 'dart:convert';
import 'dart:io';

import 'buckets.dart';

Future<void> main() async {
  final client = HttpClient();

  final Map<String, List<Map<String, dynamic>>> musicasPorArtista = {};

  try {
    print('');
    print('=====================================');
    print('      GERANDO BIBLIOTECAS');
    print('=====================================');
    print('');

    for (final projeto in projetos) {
      print('');
      print('#####################################');
      print(' ${projeto.nome}');
      print('#####################################');
      print('');

      for (final bucket in projeto.buckets) {
        print('-------------------------------------');
        print('BUCKET: $bucket');
        print('-------------------------------------');
        print('');

        final arquivos = await varrerBucket(
          client,
          projeto,
          bucket,
        );

        final musicas = arquivos
            .where((arquivo) =>
                arquivo.nomeArquivo.toLowerCase().endsWith('.mp3'))
            .toList();

        final imagens = arquivos
            .where((arquivo) =>
                arquivo.nomeArquivo.toLowerCase().endsWith('.png'))
            .toList();

        print('');
        print('MP3 encontrados: ${musicas.length}');
        print('PNG encontrados: ${imagens.length}');
        print('');

        for (final musica in musicas) {
          final dados = criarDadosMusica(
            musica,
            imagens,
            bucket,
          );

          if (dados == null) {
            continue;
          }

          final artista = dados['artista'].toString();

          musicasPorArtista
              .putIfAbsent(artista, () => [])
              .add(dados);
        }
      }
    }

    await salvarBibliotecas(
      musicasPorArtista,
    );

    print('');
    print('=====================================');
    print('     BIBLIOTECAS ATUALIZADAS');
    print('=====================================');
    print('');

    for (final entrada in musicasPorArtista.entries) {
      print(
        '${entrada.key}: '
        '${entrada.value.length} música(s) encontrada(s) agora',
      );
    }

    print('');
  } catch (erro, stackTrace) {
    print('');
    print('=====================================');
    print('               ERRO');
    print('=====================================');
    print('');
    print(erro);
    print('');
    print(stackTrace);
  } finally {
    client.close();
  }
}

class ArquivoSupabase {
  final String bucket;
  final String path;
  final String nomeArquivo;
  final String url;

  ArquivoSupabase({
    required this.bucket,
    required this.path,
    required this.nomeArquivo,
    required this.url,
  });
}

Future<List<ArquivoSupabase>> varrerBucket(
  HttpClient client,
  ProjetoSupabase projeto,
  String bucket,
) async {
  final arquivos = <ArquivoSupabase>[];

  Future<List<Map<String, dynamic>>> listarPagina(
    String prefixo,
    int offset,
  ) async {
    final endpoint =
        'https://${projeto.projetoId}.supabase.co'
        '/storage/v1/object/list/$bucket';

    final request = await client.postUrl(
      Uri.parse(endpoint),
    );

    request.headers.set(
      'apikey',
      projeto.apiKey,
    );

    request.headers.set(
      'Authorization',
      'Bearer ${projeto.apiKey}',
    );

    request.headers.set(
      'Content-Type',
      'application/json',
    );

    request.write(
      jsonEncode({
        'prefix': prefixo,
        'limit': 1000,
        'offset': offset,
        'sortBy': {
          'column': 'name',
          'order': 'asc',
        },
      }),
    );

    final response = await request.close();

    final body = await response
        .transform(utf8.decoder)
        .join();

    print(
      'Supabase [$bucket] '
      '"${prefixo.isEmpty ? "/" : prefixo}" '
      'HTTP ${response.statusCode}',
    );

    if (response.statusCode != 200) {
      print(
        'ERRO AO CONSULTAR "$bucket": $body',
      );

      return [];
    }

    final dados = jsonDecode(body);

    if (dados is! List) {
      return [];
    }

    return dados
        .whereType<Map>()
        .map(
          (item) => Map<String, dynamic>.from(item),
        )
        .toList();
  }

  Future<void> varrerPasta(
    String prefixo,
  ) async {
    var offset = 0;

    while (true) {
      final dados = await listarPagina(
        prefixo,
        offset,
      );

      if (dados.isEmpty) {
        break;
      }

      for (final item in dados) {
        final nome = item['name']?.toString();

        if (nome == null || nome.isEmpty) {
          continue;
        }

        if (item['id'] == null) {
          final novaPasta = prefixo.isEmpty
              ? '$nome/'
              : '$prefixo$nome/';

          print('PASTA [$bucket]: $novaPasta');

          await varrerPasta(novaPasta);
          continue;
        }

        final caminho = prefixo.isEmpty
            ? nome
            : '$prefixo$nome';

        final lower = nome.toLowerCase();

        if (!lower.endsWith('.mp3') &&
            !lower.endsWith('.png')) {
          continue;
        }

        arquivos.add(
          ArquivoSupabase(
            bucket: bucket,
            path: caminho,
            nomeArquivo: nome,
            url: criarUrlPublica(
              projeto.projetoId,
              bucket,
              caminho,
            ),
          ),
        );

        print(
          '${lower.endsWith('.mp3') ? 'MP3' : 'PNG'} '
          '[$bucket]: $caminho',
        );
      }

      if (dados.length < 1000) {
        break;
      }

      offset += 1000;
    }
  }

  await varrerPasta('');

  return arquivos;
}

String criarUrlPublica(
  String projetoId,
  String bucket,
  String caminho,
) {
  final partes = caminho
      .split('/')
      .where((parte) => parte.isNotEmpty)
      .map(Uri.encodeComponent)
      .join('/');

  return 'https://$projetoId.supabase.co'
      '/storage/v1/object/public/'
      '$bucket/$partes';
}


// ==========================================================
// CRIAR DADOS DA MÚSICA
// ==========================================================

Map<String, dynamic>? criarDadosMusica(
  ArquivoSupabase musica,
  List<ArquivoSupabase> imagens,
  String bucket,
) {
  final partes = musica.path.split('/');

  // ==========================================================
  // ESTRUTURA ESPERADA
  // ==========================================================
  //
  // ÁLBUM NORMAL:
  //
  // Artista/albuns/Album/Musica.mp3
  //
  // SINGLE:
  //
  // Artista/singles/Musica.mp3
  //
  // ==========================================================

  if (partes.length < 3) {
    print('');
    print('CAMINHO IGNORADO:');
    print('$bucket/${musica.path}');
    print('Motivo: caminho muito curto.');
    return null;
  }

  final pastaArtista = partes[0];
  final segundaPasta = partes[1].toLowerCase();

  final artista = pastaArtista.replaceAll('_', ' ');

  // ==========================================================
  // IDENTIFICA SE É SINGLE OU ÁLBUM
  // ==========================================================

  final bool ehSingle =
      segundaPasta == 'singles';

  final bool ehAlbum =
      segundaPasta == 'albuns' &&
      partes.length >= 4;

  if (!ehSingle && !ehAlbum) {
    print('');
    print('CAMINHO IGNORADO:');
    print('$bucket/${musica.path}');
    print('Motivo: estrutura não reconhecida.');
    return null;
  }

  // ==========================================================
  // DESCOBRIR ÁLBUM
  // ==========================================================

  late String pastaAlbum;

  if (ehSingle) {
    pastaAlbum = 'Singles';
  } else {
    pastaAlbum = partes[2];
  }

  // ==========================================================
  // DESCOBRIR TÍTULO
  // ==========================================================

  var titulo = musica.nomeArquivo;

  if (titulo.toLowerCase().endsWith('.mp3')) {
    titulo = titulo.substring(
      0,
      titulo.length - 4,
    );
  }

  // ==========================================================
  // ENCONTRAR CAPA
  // ==========================================================

  String? capa;

  // ==========================================================
  // SINGLE
  // ==========================================================
  //
  // Exemplo:
  //
  // Bonnie_Tyler/
  //   singles/
  //     Total Eclipse of the Heart.mp3
  //     Total Eclipse of the Heart.png
  //
  // ==========================================================

  if (ehSingle) {
    final pastaDoSingle =
        '$pastaArtista/singles/';

    final nomeCapaEsperada =
        '$titulo.png';

    final capaCorrespondente =
        imagens.where(
      (imagem) {
        return imagem.bucket == bucket &&
            imagem.path.startsWith(pastaDoSingle) &&
            imagem.nomeArquivo.toLowerCase() ==
                nomeCapaEsperada.toLowerCase();
      },
    ).toList();

    if (capaCorrespondente.isNotEmpty) {
      capa = capaCorrespondente.first.url;

      print(
        'CAPA DO SINGLE: '
        '${capaCorrespondente.first.path}',
      );
    } else {
      print(
        'CAPA DO SINGLE NÃO ENCONTRADA: '
        '$bucket/$pastaDoSingle$nomeCapaEsperada',
      );
    }
  }

  // ==========================================================
  // ÁLBUM NORMAL
  // ==========================================================
  //
  // Exemplo:
  //
  // Artista/albuns/Album/Album.png
  //
  // Usa a primeira PNG encontrada dentro da pasta.
  //
  // ==========================================================

  else {
    final pastaDoAlbum =
        '$pastaArtista/albuns/$pastaAlbum/';

    final imagensDoAlbum =
        imagens.where(
      (imagem) {
        return imagem.bucket == bucket &&
            imagem.path.startsWith(pastaDoAlbum);
      },
    ).toList();

    if (imagensDoAlbum.isNotEmpty) {
      capa = imagensDoAlbum.first.url;

      print(
        'CAPA DO ÁLBUM: '
        '${imagensDoAlbum.first.path}',
      );
    } else {
      print(
        'CAPA DO ÁLBUM NÃO ENCONTRADA: '
        '$bucket/$pastaDoAlbum',
      );
    }
  }

  // ==========================================================
  // RESULTADO
  // ==========================================================

  return {
    'id': 0,
    'titulo': titulo,
    'artista': artista,
    'album': pastaAlbum,
    'url': musica.url,
    'capa': capa,
    'path': musica.path,
  };
}

Future<void> salvarBibliotecas(
  Map<String, List<Map<String, dynamic>>> novasMusicas,
) async {
  final pasta = Directory(
    'assets/bibliotecas',
  );

  await pasta.create(
    recursive: true,
  );

  for (final entrada in novasMusicas.entries) {
    final artista = entrada.key;
    final novas = entrada.value;

    final nomeArquivo =
        '${sanitizarNomeArquivo(artista)}.json';

    final arquivo = File(
      '${pasta.path}/$nomeArquivo',
    );

    List<Map<String, dynamic>> existentes = [];

    if (await arquivo.exists()) {
      try {
        final conteudo = await arquivo.readAsString();

        final dados = jsonDecode(conteudo);

        if (dados is List) {
          existentes = dados
              .whereType<Map>()
              .map(
                (item) =>
                    Map<String, dynamic>.from(item),
              )
              .toList();
        }
      } catch (erro) {
        print(
          'ERRO AO LER $nomeArquivo: $erro',
        );
      }
    }

    final caminhosExistentes = existentes
        .map(
          (musica) => musica['path']?.toString(),
        )
        .whereType<String>()
        .toSet();

    var adicionadas = 0;

    for (final nova in novas) {
      final path = nova['path']?.toString();

      if (path == null) {
        continue;
      }

      final indiceExistente = existentes.indexWhere(
        (musica) => musica['path']?.toString() == path,
      );

      if (indiceExistente != -1) {
        existentes[indiceExistente] = nova;
        continue;
      }

      if (caminhosExistentes.contains(path)) {
        continue;
      }

      existentes.add(nova);
      caminhosExistentes.add(path);
      adicionadas++;
    }

    ordenarMusicas(existentes);

    for (var i = 0; i < existentes.length; i++) {
      existentes[i]['id'] = i + 1;
    }

    final jsonFinal =
        const JsonEncoder.withIndent('  ')
            .convert(existentes);

    await arquivo.writeAsString(
      jsonFinal,
      encoding: utf8,
    );

    print('');
    print('BIBLIOTECA: $nomeArquivo');
    print('Total: ${existentes.length}');
    print('Novas: $adicionadas');
    print('Arquivo: ${arquivo.path}');
    print('');
  }
}

void ordenarMusicas(
  List<Map<String, dynamic>> musicas,
) {
  musicas.sort((a, b) {
    final albumA =
        (a['album'] ?? '')
            .toString()
            .toLowerCase();

    final albumB =
        (b['album'] ?? '')
            .toString()
            .toLowerCase();

    final comparacaoAlbum =
        albumA.compareTo(albumB);

    if (comparacaoAlbum != 0) {
      return comparacaoAlbum;
    }

    final tituloA =
        (a['titulo'] ?? '')
            .toString()
            .toLowerCase();

    final tituloB =
        (b['titulo'] ?? '')
            .toString()
            .toLowerCase();

    return tituloA.compareTo(tituloB);
  });
}

String sanitizarNomeArquivo(
  String nome,
) {
  return nome
      .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
      .trim();
}