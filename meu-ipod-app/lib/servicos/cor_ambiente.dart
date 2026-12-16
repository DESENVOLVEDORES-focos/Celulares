import 'dart:io';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// ==========================================================
// COR AMBIENTE — extrai a cor dominante da capa que está
// no centro do carrossel e usa como fundo do app (aquele
// fundo iluminado da referência, mas com a cor da capa
// atual).
// ==========================================================

class CorAmbiente {
  static final Map<String, Color> _cache = <String, Color>{};

  static Color? obter(String caminho) {
    if (caminho.isEmpty) return null;
    return _cache[caminho];
  }

  static Future<void> carregar(
    String caminho,
    void Function() aoPronto,
  ) async {
    if (caminho.isEmpty || _cache.containsKey(caminho)) {
      return;
    }

    try {
      final bytes = await File(caminho).readAsBytes();

      // Decodifica bem pequeno: só pra pegar a média
      // das cores (barato na memória).
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 24,
        targetHeight: 24,
      );

      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      // Libera a imagem decodificada (evita vazamento e
      // problema de textura no fim do app).
      frame.image.dispose();

      if (data == null) {
        _cache[caminho] = const Color(0xFF6E5A44);
        aoPronto();
        return;
      }

      final pixels = data.buffer.asUint8List();

      int r = 0, g = 0, b = 0, n = 0;
      for (int i = 0; i + 3 < pixels.length; i += 4) {
        r += pixels[i];
        g += pixels[i + 1];
        b += pixels[i + 2];
        n++;
      }

      if (n == 0) {
        _cache[caminho] = const Color(0xFF6E5A44);
        aoPronto();
        return;
      }

      r ~/= n;
      g ~/= n;
      b ~/= n;

      // Deixa a cor mais viva (fundo parece iluminado
      // pela capa) — MAS capas quase cinzas (ex.: Metallica
      // preto/branco) NÃO ganham saturação: o aumento
      // exagera o leve tom que existe e o fundo fica
      // verdoso. Só intensifica cores que já existem.
      final HSLColor base = HSLColor.fromColor(
        Color.fromARGB(255, r, g, b),
      );

      final double sat = base.saturation;
      final double novaSat = sat < 0.10
          ? sat * 0.2
          : (sat * 1.8).clamp(0.0, 1.0).toDouble();

      final Color viva = base
          .withSaturation(novaSat)
          .withLightness(
            (base.lightness * 0.55 + 0.30)
                .clamp(0.0, 0.70)
                .toDouble(),
          )
          .toColor();

      _cache[caminho] = viva;
      aoPronto();
    } catch (_) {
      // Sem capa ou imagem corrompida: tom quente neutro.
      _cache[caminho] = const Color(0xFF6E5A44);
      aoPronto();
    }
  }
}
