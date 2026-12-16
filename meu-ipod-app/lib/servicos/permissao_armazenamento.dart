import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';

// ==========================================================
// PERMISSÃO DE ÁUDIO (via canal nativo no MainActivity.kt)
//
// Android 13+  → READ_MEDIA_AUDIO
// Android ≤12  → READ_EXTERNAL_STORAGE
// ==========================================================

class PermissaoArmazenamento {
  static const MethodChannel _canal =
      MethodChannel('sondaudioplay/permissao');

  static Future<bool> solicitarAudio() async {
    // Só o Android tem permissão de mídia. No Windows
    // (e nas outras plataformas) segue direto.
    if (!Platform.isAndroid) return true;

    try {
      final bool? concedida = await _canal
          .invokeMethod<bool>('solicitarAudio')
          .timeout(const Duration(seconds: 30));

      print(
        concedida == true
            ? '✅ [Permissão] Áudio liberado.'
            : '🚫 [Permissão] Áudio NEGADO.',
      );

      return concedida == true;
    } on TimeoutException {
      print(
        '⚠️ [Permissão] Tempo esgotado ao pedir permissão.',
      );
      return false;
    } on PlatformException catch (erro) {
      print('⚠️ [Permissão] Erro: $erro');
      return false;
    } catch (erro) {
      print('⚠️ [Permissão] Erro inesperado: $erro');
      return false;
    }
  }
}
