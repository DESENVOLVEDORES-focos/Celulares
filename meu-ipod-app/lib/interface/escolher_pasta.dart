import 'dart:io';

import 'package:flutter/material.dart';

import '../servicos/permissao_armazenamento.dart';

// ==========================================================
// TELA DE ESCOLHA DA PASTA DE MÚSICAS
// (aparece só na primeira execução, ou se a pasta salva
//  não tiver mais MP3s)
// ==========================================================

class EscolherPasta extends StatefulWidget {
  final String? aviso;
  final Future<bool> Function(String caminho) onEscolher;

  const EscolherPasta({
    super.key,
    required this.onEscolher,
    this.aviso,
  });

  @override
  State<EscolherPasta> createState() =>
      _EscolherPastaState();
}

class _EscolherPastaState extends State<EscolherPasta> {
  // Raízes possíveis conforme o sistema.
  List<String> _raizesPlataforma() {
    // --------------------------------------------------------
    // Windows: começa na pasta Músicas do usuário (onde
    // geralmente estão os MP3s) e oferece os drives.
    // --------------------------------------------------------
    if (Platform.isWindows) {
      final List<String> raizes = <String>[];

      final String? userProfile =
          Platform.environment['USERPROFILE'];

      if (userProfile != null) {
        final String musicas = '$userProfile\\Music';

        if (Directory(musicas).existsSync()) {
          raizes.add(musicas);
        }
      }

      for (int i = 0; i < 26; i++) {
        final String drive =
            '${String.fromCharCode(65 + i)}:\\';

        if (Directory(drive).existsSync()) {
          raizes.add(drive);
        }
      }

      if (raizes.isEmpty) {
        raizes.add('C:\\');
      }

      return raizes;
    }

    // --------------------------------------------------------
    // Android (celular).
    // --------------------------------------------------------
    return const <String>[
      '/storage/emulated/0',
      '/sdcard',
      '/storage/self/primary',
      '/mnt/sdcard',
    ];
  }

  final List<String> _historico = [];

  String _atual = '';
  List<String> _subpastas = [];

  bool _carregando = true;
  bool _salvando = false;
  bool _semPermissao = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _preparar();
  }

  // Pede permissão e abre a raiz do celular.
  Future<void> _preparar() async {
    setState(() {
      _carregando = true;
      _erro = null;
      _semPermissao = false;
    });

    final bool concedida =
        await PermissaoArmazenamento.solicitarAudio();

    if (!concedida) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _semPermissao = true;
      });
      return;
    }

    String? raiz;

    for (final String candidata
        in _raizesPlataforma()) {
      try {
        final Directory dir = Directory(candidata);

        if (!await dir.exists()) continue;

        // Tenta abrir de verdade (pega 1 entrada e para).
        await dir.list().take(1).toList();

        raiz = candidata;
        break;
      } catch (_) {
        // Tenta a próxima raiz.
      }
    }

    if (raiz == null) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro =
            'Não consegui abrir o armazenamento do celular.';
      });
      return;
    }

    await _listar(raiz);
  }

  Future<void> _listar(String caminho) async {
    if (!mounted) return;

    setState(() {
      _carregando = true;
      _erro = null;
      _atual = caminho;
      _subpastas = [];
    });

    try {
      final Directory dir = Directory(caminho);
      final List<FileSystemEntity> itens =
          await dir.list().toList();

      final List<String> pastas = <String>[];

      for (final FileSystemEntity item in itens) {
        if (item is! Directory) continue;

        final String nome = item.path
            .split(RegExp(r'[/\\]'))
            .last;

        if (nome.isEmpty || nome.startsWith('.')) continue;

        pastas.add(nome);
      }

      pastas.sort(
        (a, b) =>
            a.toLowerCase().compareTo(b.toLowerCase()),
      );

      if (!mounted) return;
      setState(() {
        _subpastas = pastas;
        _carregando = false;
      });
    } on FileSystemException catch (e) {
      if (!mounted) return;
      setState(() {
        _erro =
            'Sem acesso a esta pasta (${e.message}).';
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = 'Erro ao abrir a pasta: $e';
        _carregando = false;
      });
    }
  }

  void _entrarNaPasta(String nome) {
    _historico.add(_atual);

    final String base =
        (_atual.endsWith('/') ||
            _atual.endsWith('\\'))
        ? _atual
        : _atual + Platform.pathSeparator;

    _listar(base + nome);
  }

  bool _temPastaPai() {
    if (_atual.isEmpty) return false;

    final String pai =
        Directory(_atual).parent.path;

    if (pai.isEmpty) return false;

    return pai.toLowerCase() != _atual.toLowerCase();
  }

  void _irParaPastaPai() {
    if (!_temPastaPai()) return;

    final String pai =
        Directory(_atual).parent.path;

    _historico.add(_atual);
    _listar(pai);
  }

  void _voltar() {
    if (_historico.isEmpty) return;
    final String anterior = _historico.removeLast();
    _listar(anterior);
  }

  Future<void> _usarEstaPasta() async {
    if (_atual.isEmpty || _salvando) return;

    setState(() => _salvando = true);

    final bool ok = await widget.onEscolher(_atual);

    if (!mounted) return;

    // Deu certo: o controlador já trocou a tela do app.
    // Deu errado: mostramos o aviso e ficamos aqui.
    if (!ok) {
      setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        leading: _historico.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _voltar,
              )
            : const SizedBox.shrink(),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escolher pasta de músicas',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              _atual.isEmpty ? '...' : _atual,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white54,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.aviso != null &&
              widget.aviso!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:
                    Colors.red.shade700.withOpacity(0.25),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: Colors.redAccent),
              ),
              child: Text(
                widget.aviso!,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          Expanded(child: _corpo()),
        ],
      ),
      bottomNavigationBar: _atual.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  8,
                  12,
                  12,
                ),
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _salvando
                        ? null
                        : _usarEstaPasta,
                    icon: _salvando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      _salvando
                          ? 'Procurando MP3s...'
                          : 'Usar esta pasta',
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _corpo() {
    // -------------------------------------------------------
    // Sem permissão
    // -------------------------------------------------------
    if (_semPermissao) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                color: Colors.white54,
                size: 52,
              ),
              const SizedBox(height: 12),
              const Text(
                'Preciso de permissão para ler\nas músicas do celular.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _preparar,
                child: const Text('Permitir acesso'),
              ),
            ],
          ),
        ),
      );
    }

    // -------------------------------------------------------
    // Carregando a lista de pastas
    // -------------------------------------------------------
    if (_carregando) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ),
      );
    }

    // -------------------------------------------------------
    // Erro
    // -------------------------------------------------------
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _erro!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _preparar,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }

    // -------------------------------------------------------
    // Lista de subpastas
    // -------------------------------------------------------
    if (_subpastas.isEmpty) {
      return const Center(
        child: Text(
          'Nenhuma subpasta aqui.\n'
          'Você pode usar esta mesma pasta.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    final bool temPai = _temPastaPai();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount:
          _subpastas.length + (temPai ? 1 : 0),
      itemBuilder: (context, i) {
        // Primeiro item: subir para a pasta anterior.
        if (temPai && i == 0) {
          return ListTile(
            leading: const Icon(
              Icons.arrow_upward,
              color: Colors.white54,
            ),
            title: const Text(
              '.. (pasta anterior)',
              style: TextStyle(
                color: Colors.white70,
              ),
            ),
            onTap: _irParaPastaPai,
          );
        }

        final String nome =
            _subpastas[temPai ? i - 1 : i];

        return ListTile(
          leading: const Icon(
            Icons.folder,
            color: Color(0xFFFFC94D),
          ),
          title: Text(
            nome,
            style: const TextStyle(color: Colors.white),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: Colors.white38,
          ),
          onTap: () => _entrarNaPasta(nome),
        );
      },
    );
  }
}
