import 'dart:io';

import 'package:path_provider/path_provider.dart';

// ==========================================================
// GUARDA A PASTA DE MÚSICAS ESCOLHIDA PELO USUÁRIO
//
// Assim, na próxima vez que o app abrir, ele já sabe
// onde estão os MP3s e não precisa perguntar de novo.
// ==========================================================

class PastaMusica {
  static Future<File> _arquivo() async {
    final Directory docs =
        await getApplicationDocumentsDirectory();

    return File(
      '${docs.path}/pasta_musica_selecionada.txt',
    );
  }

  static Future<String?> ler() async {
    try {
      final File arquivo = await _arquivo();

      if (!await arquivo.exists()) return null;

      final String texto =
          (await arquivo.readAsString()).trim();

      return texto.isEmpty ? null : texto;
    } catch (erro) {
      print('⚠️ [Pasta] Erro ao ler pasta salva: $erro');
      return null;
    }
  }

  static Future<void> salvar(String caminho) async {
    try {
      final File arquivo = await _arquivo();
      await arquivo.writeAsString(caminho, flush: true);
      print('💾 [Pasta] Salva: $caminho');
    } catch (erro) {
      print('⚠️ [Pasta] Erro ao salvar: $erro');
    }
  }

  static Future<void> limpar() async {
    try {
      final File arquivo = await _arquivo();
      if (await arquivo.exists()) {
        await arquivo.delete();
      }
    } catch (_) {
      // Sem problema se não existir.
    }
  }
}
