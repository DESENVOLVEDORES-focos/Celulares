import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../modelos/musica.dart';

class LeitorBiblioteca {
  Future<List<Musica>> lerBibliotecaJson() async {
    try {
      print(
        "📚 [iPod] Procurando bibliotecas...",
      );

      // O AssetManifest contém todos os assets
      // declarados no pubspec.yaml.
      final AssetManifest manifest =
          await AssetManifest.loadFromAssetBundle(
        rootBundle,
      );

      // Pega somente os JSONs dentro de
      // assets/bibliotecas/.
      final arquivos = manifest
          .listAssets()
          .where(
            (caminho) =>
                caminho.startsWith(
                  'assets/bibliotecas/',
                ) &&
                caminho.toLowerCase().endsWith('.json'),
          )
          .toList();

      arquivos.sort(
        (a, b) => a.toLowerCase().compareTo(
              b.toLowerCase(),
            ),
      );

      print(
        "📚 [iPod] Bibliotecas encontradas: "
        "${arquivos.length}",
      );

      if (arquivos.isEmpty) {
        print(
          "⚠️ [iPod] Nenhum JSON encontrado em "
          "assets/bibliotecas/.",
        );

        return [];
      }

      final List<Musica> biblioteca = [];

      // Carrega cada biblioteca individualmente.
      for (final caminho in arquivos) {
        try {
          print(
            "📖 [iPod] Carregando: $caminho",
          );

          final ByteData dadosBytes =
              await rootBundle.load(caminho);

          final String resposta = utf8.decode(
            dadosBytes.buffer.asUint8List(),
            allowMalformed: true,
          );

          final dynamic dadosBrutos =
              json.decode(resposta);

          if (dadosBrutos is! List) {
            print(
              "⚠️ [iPod] JSON ignorado: "
              "$caminho não contém uma lista.",
            );

            continue;
          }

          for (final item in dadosBrutos) {
            if (item is! Map) {
              continue;
            }

            biblioteca.add(
              Musica.fromMap(
                Map<String, dynamic>.from(item),
              ),
            );
          }

          print(
            "✅ [iPod] Carregado: $caminho "
            "(${dadosBrutos.length} músicas)",
          );
        } catch (erro) {
          print(
            "⚠️ [iPod] Erro ao carregar "
            "$caminho: $erro",
          );
        }
      }

      print('');
      print(
        "✅ [iPod] Biblioteca completa carregada: "
        "${biblioteca.length} músicas.",
      );

      if (kIsWeb) {
        print(
          "🌐 [iPod Web] Bibliotecas carregadas com sucesso.",
        );
      } else {
        print(
          "📱 [iPod Android] Bibliotecas carregadas com sucesso.",
        );
      }

      return biblioteca;
    } catch (erro) {
      print(
        "❌ [Erro Crítico no Leitor] "
        "Falha ao carregar as bibliotecas: $erro",
      );

      return [];
    }
  }
}