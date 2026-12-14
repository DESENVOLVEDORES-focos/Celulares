import 'dart:io';

void main() async {
  final Directory pastaBase = Directory('assets/artistas');

  if (!await pastaBase.exists()) {
    print("❌ Erro: A pasta '${pastaBase.path}' nao foi encontrada na raiz!");
    return;
  }

  print("=================================================");
  print("🧼 INICIANDO FAXINA RECURSIVA DE ARQUIVOS .MP3");
  print("📁 ALVO: ${pastaBase.absolute.path}");
  print("=================================================");

  int totalArquivosLimpos = 0;

  // Varre todas as subpastas procurando arquivos .mp3
  final List<FileSystemEntity> todasEntidades = pastaBase.listSync(recursive: true);

  for (var entidade in todasEntidades) {
    if (entidade is File && entidade.path.toLowerCase().endsWith('.mp3')) {
      // ✅ CORRIGIDO: Nome da variável alterado de entidad para entidade para sanar o erro do terminal
      final String nomeAntigo = entidade.uri.pathSegments.last;

      // 🧠 MOTOR DE DETECÇÃO AUTOMÁTICA DE SUJEIRA
      String novoNome = nomeAntigo
          .replaceAll(RegExp(r'\((OfficialVideo|Official Video|OfficialAudio|Official Audio|Audio|Video|Lyrics|Lyric Video|Remastered|Remaster|Shortened Version|Extended Version)\)', caseSensitive: false), '')
          .replaceAll(RegExp(r'\[(OfficialVideo|Official Video|OfficialAudio|Official Audio|Audio|Video|Lyrics|Lyric Video|Remastered|Remaster|Shortened Version|Extended Version)\]', caseSensitive: false), '')
          .trim();

      // Se a música tiver um traço " - ", remove o prefixo do artista
      if (novoNome.contains(" - ")) {
        final partes = novoNome.split(" - ");
        if (partes.length >= 2) {
          novoNome = partes.sublist(1).join(" - ");
        }
      }

      // Limpeza final de rebarbas textuais comuns e espaços duplos
      novoNome = novoNome
          .replaceAll(" (Official Video)", "")
          .replaceAll(" (Official Audio)", "")
          .replaceAll(" (Audio)", "")
          .replaceAll(" (Shortened Version)", "")
          .replaceAll(RegExp(r'\s+'), ' ') // Transforma espaços múltiplos em um espaço único
          .trim();

      // Garante que a extensão .mp3 não foi deletada por engano
      if (!novoNome.toLowerCase().endsWith('.mp3')) {
        if (novoNome.endsWith('.')) {
          novoNome = "${novoNome}mp3";
        } else {
          novoNome = "${novoNome}.mp3";
        }
      }

      // Trava cirúrgica: Arranca o espaço fantasma antes do ponto e gruda a extensão!
      novoNome = novoNome.replaceAll(" .mp3", ".mp3").replaceAll(" .MP3", ".mp3").trim();

      // Se o nome processado ficou diferente do nome antigo, renomeia no armazenamento do celular/PC
      if (nomeAntigo != novoNome) {
        final String caminhoDiretorio = entidade.parent.path;
        final String caminhoNovoCompleto = "$caminhoDiretorio/$novoNome";

        try {
          await entidade.rename(caminhoNovoCompleto);
          print("✅ CORRIGIDO: '$nomeAntigo' -> '$novoNome'");
          totalArquivosLimpos++;
        } catch (e) {
          print("❌ Falha ao renomear '$nomeAntigo': $e");
        }
      }
    }
  }

  print("\n=================================================");
  print("🏁 FAXINA CONCLUÍDA COM SUCESSO!");
  print("🎵 Total de arquivos reestruturados: $totalArquivosLimpos");
  print("=================================================");
}
