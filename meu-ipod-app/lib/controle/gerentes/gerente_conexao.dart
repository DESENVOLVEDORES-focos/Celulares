import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

enum EstadoConexao {
  testando,
  boa,
  lenta,
  offline,
}

class GerenteConexao extends ChangeNotifier {
  EstadoConexao estado = EstadoConexao.testando;

  /// Velocidade aproximada em Mbps.
  double velocidadeMbps = 0;

  /// Tempo que levou para começar a receber os dados.
  int latenciaMs = 0;

  Timer? _timer;
  bool _testandoAgora = false;

  final Random _random = Random();

  GerenteConexao() {
    testarConexao();

    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => testarConexao(),
    );
  }

  Future<void> testarConexao() async {
    if (_testandoAgora) return;

    _testandoAgora = true;

    try {
      print('🌐 [Conexão] Procurando uma música para testar...');

      final AssetManifest manifest =
          await AssetManifest.loadFromAssetBundle(rootBundle);

      final arquivosJson = manifest
          .listAssets()
          .where(
            (caminho) =>
                caminho.startsWith('assets/bibliotecas/') &&
                caminho.toLowerCase().endsWith('.json'),
          )
          .toList();

      if (arquivosJson.isEmpty) {
        print(
          '⚠️ [Conexão] Nenhum JSON encontrado em '
          'assets/bibliotecas/.',
        );

        estado = EstadoConexao.offline;
        velocidadeMbps = 0;
        latenciaMs = 0;

        notifyListeners();
        return;
      }

      // Escolhe um JSON aleatório.
      final jsonEscolhido =
          arquivosJson[_random.nextInt(arquivosJson.length)];

      print(
        '📖 [Conexão] JSON escolhido: $jsonEscolhido',
      );

      final ByteData dadosBytes =
          await rootBundle.load(jsonEscolhido);

      final String textoJson = utf8.decode(
        dadosBytes.buffer.asUint8List(),
        allowMalformed: true,
      );

      final dynamic dados = json.decode(textoJson);

      if (dados is! List || dados.isEmpty) {
        print(
          '⚠️ [Conexão] JSON vazio ou inválido.',
        );

        estado = EstadoConexao.offline;
        velocidadeMbps = 0;
        latenciaMs = 0;

        notifyListeners();
        return;
      }

      // Procura somente músicas que tenham uma URL HTTP/HTTPS.
      final musicasValidas = dados.where((item) {
        if (item is! Map) return false;

        final url = item['url']?.toString() ?? '';

        return url.startsWith('http://') ||
            url.startsWith('https://');
      }).toList();

      if (musicasValidas.isEmpty) {
        print(
          '⚠️ [Conexão] Nenhuma URL de MP3 válida encontrada.',
        );

        estado = EstadoConexao.offline;
        velocidadeMbps = 0;
        latenciaMs = 0;

        notifyListeners();
        return;
      }

      // Escolhe uma música aleatória.
      final musicaEscolhida =
          musicasValidas[_random.nextInt(musicasValidas.length)];

      final String url =
          musicaEscolhida['url'].toString();

      print(
        '🎵 [Conexão] MP3 escolhido para teste: $url',
      );

      await _medirVelocidade(url);
    } catch (erro) {
      velocidadeMbps = 0;
      latenciaMs = 0;
      estado = EstadoConexao.offline;

      if (kDebugMode) {
        print(
          '❌ [Conexão] Falha no teste: $erro',
        );
      }

      notifyListeners();
    } finally {
      _testandoAgora = false;
    }
  }

  Future<void> _medirVelocidade(String url) async {
    final client = http.Client();

    try {
      final stopwatch = Stopwatch()..start();

      final request = http.Request(
        'GET',
        Uri.parse(url),
      );

      final resposta = await client
          .send(request)
          .timeout(
            const Duration(seconds: 5),
          );

      // Se o servidor respondeu, consideramos que a conexão
      // conseguiu localizar o MP3.
      final tempoInicioDados =
          stopwatch.elapsedMilliseconds;

      latenciaMs = tempoInicioDados;

      if (resposta.statusCode < 200 ||
          resposta.statusCode >= 400) {
        throw Exception(
          'HTTP ${resposta.statusCode}',
        );
      }

      int bytesRecebidos = 0;

      const int limiteBytes =
          512 * 1024; // 512 KB

      await for (final bloco in resposta.stream) {
        bytesRecebidos += bloco.length;

        // Não precisamos baixar a música inteira.
        // Assim que temos 512 KB, já conseguimos
        // uma estimativa da velocidade.
        if (bytesRecebidos >= limiteBytes) {
          break;
        }
      }

      stopwatch.stop();

      final int tempoTotalMs =
          stopwatch.elapsedMilliseconds;

      if (bytesRecebidos <= 0 ||
          tempoTotalMs <= 0) {
        throw Exception(
          'Nenhum dado recebido.',
        );
      }

      final double segundos =
          tempoTotalMs / 1000.0;

      final double bitsRecebidos =
          bytesRecebidos * 8.0;

      velocidadeMbps =
          bitsRecebidos / segundos / 1000000.0;

      // Classificação baseada na velocidade real
      // de transferência.
      if (velocidadeMbps >= 10) {
        estado = EstadoConexao.boa;
      } else if (velocidadeMbps >= 2) {
        estado = EstadoConexao.lenta;
      } else {
        estado = EstadoConexao.lenta;
      }

      print(
        '🌐 [Conexão] Teste concluído.',
      );

      print(
        '📦 [Conexão] Dados recebidos: '
        '${(bytesRecebidos / 1024).toStringAsFixed(1)} KB',
      );

      print(
        '⏱️ [Conexão] Tempo: ${tempoTotalMs} ms',
      );

      print(
        '🚀 [Conexão] Velocidade: '
        '${velocidadeMbps.toStringAsFixed(2)} Mbps',
      );

      print(
        '📡 [Conexão] Estado: $texto',
      );

      notifyListeners();
    } catch (erro) {
      velocidadeMbps = 0;
      latenciaMs = 0;
      estado = EstadoConexao.offline;

      if (kDebugMode) {
        print(
          '❌ [Conexão] Não conseguiu ler o MP3: $erro',
        );
      }

      notifyListeners();
    } finally {
      client.close();
    }
  }

  String get texto {
    switch (estado) {
      case EstadoConexao.testando:
        return 'Testando...';

      case EstadoConexao.boa:
        return 'Conexão boa';

      case EstadoConexao.lenta:
        return 'Conexão lenta';

      case EstadoConexao.offline:
        return 'Sem conexão';
    }
  }

  String get icone {
    switch (estado) {
      case EstadoConexao.testando:
        return '◌';

      case EstadoConexao.boa:
        return '●';

      case EstadoConexao.lenta:
        return '●';

      case EstadoConexao.offline:
        return '●';
    }
  }

  bool get estaOnline {
    return estado == EstadoConexao.boa ||
        estado == EstadoConexao.lenta;
  }

  bool get estaBoa {
    return estado == EstadoConexao.boa;
  }

  bool get estaLenta {
    return estado == EstadoConexao.lenta;
  }

  bool get estaOffline {
    return estado == EstadoConexao.offline;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}