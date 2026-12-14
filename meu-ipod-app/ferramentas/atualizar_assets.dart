import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  print('');
  print('=====================================');
  print('        ATUALIZANDO ASSETS');
  print('=====================================');
  print('');

  final pastaBibliotecas = Directory(
    'assets/bibliotecas',
  );

  final pubspec = File(
    'pubspec.yaml',
  );

  if (!await pastaBibliotecas.exists()) {
    print(
      'ERRO: A pasta assets/bibliotecas nao existe.',
    );
    exitCode = 1;
    return;
  }

  if (!await pubspec.exists()) {
    print(
      'ERRO: O arquivo pubspec.yaml nao foi encontrado.',
    );
    exitCode = 1;
    return;
  }

  final arquivos = await pastaBibliotecas
      .list(followLinks: false)
      .where((arquivo) => arquivo is File)
      .cast<File>()
      .where(
        (arquivo) =>
            arquivo.path.toLowerCase().endsWith('.json'),
      )
      .toList();

  arquivos.sort(
    (a, b) {
      final nomeA =
          a.uri.pathSegments.last.toLowerCase();

      final nomeB =
          b.uri.pathSegments.last.toLowerCase();

      return nomeA.compareTo(nomeB);
    },
  );

  if (arquivos.isEmpty) {
    print(
      'ERRO: Nenhum JSON encontrado em '
      'assets/bibliotecas.',
    );

    exitCode = 1;
    return;
  }

  print(
    'JSONs encontrados: ${arquivos.length}',
  );
  print('');

  final assets = <String>[];

  for (final arquivo in arquivos) {
    final nome = arquivo.uri.pathSegments.last;

    final caminho = 'assets/bibliotecas/$nome';

    assets.add('    - $caminho');

    print(
      'JSON encontrado: $caminho',
    );
  }

  final conteudo = await pubspec.readAsString(
    encoding: utf8,
  );

  final linhas = conteudo.split(
    RegExp(r'\r?\n'),
  );

  // ==================================================
  // ENCONTRA SOMENTE O "flutter:" PRINCIPAL.
  //
  // O "flutter:" dentro de dependencies começa
  // com dois espaços:
  //
  //   flutter:
  //
  // Já o bloco correto começa na coluna zero:
  //
  // flutter:
  // ==================================================

  var linhaFlutter = -1;

  for (var i = 0; i < linhas.length; i++) {
    if (linhas[i] == 'flutter:') {
      linhaFlutter = i;
      break;
    }
  }

  if (linhaFlutter == -1) {
    print('');
    print(
      'ERRO: O bloco flutter: principal '
      'nao foi encontrado.',
    );

    exitCode = 1;
    return;
  }

  print('');
  print(
    'Bloco flutter: encontrado na linha '
    '${linhaFlutter + 1}.',
  );

  // ==================================================
  // PROCURA O "assets:" DENTRO DO BLOCO flutter:
  // ==================================================

  var linhaAssets = -1;

  for (
    var i = linhaFlutter + 1;
    i < linhas.length;
    i++
  ) {
    final linha = linhas[i];

    // Chegou em outro bloco principal.
    if (linha.isNotEmpty &&
        !linha.startsWith(' ')) {
      break;
    }

    if (linha == '  assets:') {
      linhaAssets = i;
      break;
    }
  }

  // ==================================================
  // SE JÁ EXISTE "assets:", SUBSTITUI SOMENTE A LISTA
  // DE ASSETS.
  // ==================================================

  if (linhaAssets != -1) {
    var fimAssets = linhaAssets + 1;

    while (fimAssets < linhas.length) {
      final linha = linhas[fimAssets];

      if (linha.startsWith('    - ')) {
        fimAssets++;
        continue;
      }

      break;
    }

    linhas.removeRange(
      linhaAssets,
      fimAssets,
    );

    linhas.insertAll(
      linhaAssets,
      [
        '  assets:',
        ...assets,
      ],
    );
  }

  // ==================================================
  // SE NÃO EXISTE "assets:", CRIA DENTRO DO flutter:
  // ==================================================

  else {
    var posicao = linhaFlutter + 1;

    while (posicao < linhas.length) {
      final linha = linhas[posicao];

      // Continua dentro do bloco flutter.
      if (linha.isEmpty ||
          linha.startsWith('  ')) {
        posicao++;
      } else {
        break;
      }
    }

    linhas.insertAll(
      posicao,
      [
        '',
        '  assets:',
        ...assets,
      ],
    );
  }

  var novoConteudo = linhas.join('\n');

  if (!novoConteudo.endsWith('\n')) {
    novoConteudo += '\n';
  }

  await pubspec.writeAsString(
    novoConteudo,
    encoding: utf8,
  );

  print('');
  print('=====================================');
  print('        ASSETS ATUALIZADOS');
  print('=====================================');
  print('');
  print(
    'Total de JSONs: ${assets.length}',
  );
  print('');
  print(
    'pubspec.yaml atualizado com sucesso.',
  );
  print('');
}