import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/modelos/musica.dart';

import '../ipod/widgets/capa_album.dart';
import 'tela_reproducao_spotify.dart';

// ==========================================================
// MODELO PADRÃO — shell de navegação com duas abas:
// Início e Biblioteca. Listas reais: artistas → álbuns →
// músicas → tela de reprodução dedicada.
//
// CORES DE FUNDO (só deste modo): o shell mantém dois
// estados INDEPENDENTES reportados pra tela principal:
//   • SELEÇÃO — o conteúdo em foco (aba, nível, música
//     tocando); reportado a cada build.
//   • HOVER — capa do elemento sob o mouse; enquanto
//     existir, vence a seleção; ao sair, volta a seleção.
// A extração/cache das cores continua no CorAmbiente
// (intocado) — aqui só escolhemos QUAL capa manda.
// ==========================================================

class SpotifyShell extends StatefulWidget {
  const SpotifyShell({
    super.key,
    required this.controller,
    required this.audioMudo,
    required this.playerAberto,
    required this.aoAbrirPlayer,
    required this.aoFecharPlayer,
    required this.aoConfiguracoes,
    required this.aoClicarVolume,
    required this.aoShuffleAlbum,
    required this.aoShuffleGlobal,
    required this.aoHoverCor,
    required this.aoSelecaoCor,
    required this.cicloCapas,
  });

  final ControladorIpod controller;
  final bool audioMudo;

  // Tela de reprodução dedicada (estado na tela principal,
  // que também esconde a barra inferior enquanto ela abre).
  final bool playerAberto;
  final VoidCallback aoAbrirPlayer;
  final VoidCallback aoFecharPlayer;

  final VoidCallback aoConfiguracoes;
  final VoidCallback aoClicarVolume;
  final VoidCallback aoShuffleAlbum;
  final VoidCallback aoShuffleGlobal;

  // Cores de fundo do Modelo padrão (ver cabeçalho).
  final ValueChanged<String?> aoHoverCor;
  final ValueChanged<String?> aoSelecaoCor;

  // Contador do timer GLOBAL de alternância de capas
  // (o mesmo dos launchers — sem timer próprio aqui).
  final int cicloCapas;

  @override
  State<SpotifyShell> createState() => _SpotifyShellState();
}

class _SpotifyShellState extends State<SpotifyShell> {
  // 'inicio' | 'biblioteca'.
  String _aba = 'inicio';

  ControladorIpod get _c => widget.controller;

  @override
  Widget build(BuildContext context) {
    // Reporta a SELEÇÃO atual (conteúdo em foco) depois
    // do build; o hover continua independente e é
    // reportado pelos próprios elementos.
    _reportarSelecao();

    // Tela de reprodução dedicada por cima das listas.
    if (widget.playerAberto && _c.musicaAtiva != null) {
      return TelaReproducaoSpotify(
        controller: _c,
        audioMudo: widget.audioMudo,
        aoFechar: widget.aoFecharPlayer,
        aoClicarVolume: widget.aoClicarVolume,
        aoShuffleAlbum: widget.aoShuffleAlbum,
        aoShuffleGlobal: widget.aoShuffleGlobal,
      );
    }

    return Column(
      children: [
        Expanded(
          child: _aba == 'inicio'
              ? _construirInicio()
              : _construirBiblioteca(),
        ),
        _barraAbas(),
      ],
    );
  }

  // =========================================================
  // CORES — SELEÇÃO (conteúdo em foco)
  // =========================================================

  void _reportarSelecao() {
    final String capa = _capaSelecao();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.aoSelecaoCor(capa);
    });
  }

  // Qual capa representa o conteúdo que está na tela:
  // player aberto → música tocando; Início → música
  // tocando; Biblioteca → elemento em foco do nível
  // atual (artista selecionado / artista do nível de
  // álbuns / faixa selecionada = capa do álbum).
  String _capaSelecao() {
    final ControladorIpod c = _c;

    if (widget.playerAberto && c.musicaAtiva != null) {
      return c.musicaAtiva!.caminhoCapa;
    }

    if (_aba == 'inicio') {
      return c.musicaAtiva?.caminhoCapa ?? '';
    }

    final TelaEstado estado = c.estadoAtual;

    // Artistas: a linha selecionada (a destacada).
    if (estado == TelaEstado.listaArtistas) {
      if (c.artistas.isEmpty) return '';
      return _capaArtista(
        c.artistas[_indiceSeguro(c.indexSelecionado,
            c.artistas.length)],
      );
    }

    // Álbuns: o artista dono do nível (a cor dele
    // permanece enquanto estivermos vendo os álbuns
    // dele; o hover nos cards é independente).
    if (estado == TelaEstado.listaAlbuns) {
      if (c.artistaEscolhido.isEmpty) return '';
      return _capaArtista(c.artistaEscolhido);
    }

    // Faixas (e tocando navegando): a faixa selecionada
    // — a capa é a do álbum, então a cor fica certa.
    final faixas = c.faixasFiltradas;
    if (faixas.isEmpty) return '';
    return faixas[_indiceSeguro(
            c.indexSelecionado, faixas.length)]
        .caminhoCapa;
  }

  int _indiceSeguro(int i, int total) {
    if (i < 0) return 0;
    if (i >= total) return total - 1;
    return i;
  }

  // =========================================================
  // ABA INÍCIO — identidade + "tocando agora" + atalho
  // =========================================================

  Widget _construirInicio() {
    final musica = _c.musicaAtiva;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      children: [
        // Cabeçalho com acesso às Configurações.
        Row(
          children: [
            const Expanded(
              child: Text(
                'SondAudioPlay',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              constraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              padding: EdgeInsets.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                widget.aoConfiguracoes();
              },
              icon: Icon(
                Icons.settings_rounded,
                color: Colors.white.withOpacity(0.75),
                size: 24,
              ),
              tooltip: 'Configurações',
            ),
          ],
        ),
        const SizedBox(height: 12),

        _secao('Tocando agora'),
        const SizedBox(height: 10),

        if (musica == null)
          _cartaoVazio('Escolha uma música na Biblioteca.')
        else
          _cartaoTocando(musica),

        const SizedBox(height: 22),

        _secao('Sua biblioteca'),
        const SizedBox(height: 10),

        // Atalho real: contagem da biblioteca de verdade.
        _cartaoAtalhoBiblioteca(),
      ],
    );
  }

  Widget _secao(String texto) {
    return Text(
      texto,
      style: TextStyle(
        color: Colors.white.withOpacity(0.70),
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _cartaoVazio(String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
        ),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: Colors.white.withOpacity(0.55),
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _cartaoTocando(Musica musica) {
    // Hover no cartão: fundo acompanha a capa tocando.
    return MouseRegion(
      onEnter: (_) => widget.aoHoverCor(musica.caminhoCapa),
      onExit: (_) => widget.aoHoverCor(null),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          widget.aoAbrirPlayer();
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withOpacity(0.20),
            ),
          ),
          child: Row(
            children: [
              CapaAlbum(
                caminhoCapa: musica.caminhoCapa,
                tamanho: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      musica.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      musica.artista,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            Colors.white.withOpacity(0.70),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.play_circle_rounded,
                color: Colors.white.withOpacity(0.90),
                size: 34,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cartaoAtalhoBiblioteca() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _aba = 'biblioteca');
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.14),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.library_music_rounded,
              color: Colors.white,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Biblioteca',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_c.artistas.length} artista(s) · '
                    '${_c.todasAsMusicas.length} música(s)',
                    style: TextStyle(
                      color:
                          Colors.white.withOpacity(0.60),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.55),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ABA BIBLIOTECA — artistas → álbuns → músicas
  // (mesma máquina de estados dos launchers)
  // =========================================================

  Widget _construirBiblioteca() {
    final TelaEstado estado = _c.estadoAtual;
    final bool naRaiz = estado == TelaEstado.listaArtistas;

    // Título contextual do nível atual.
    String titulo = 'Artistas';
    if (estado == TelaEstado.listaAlbuns) {
      titulo = _c.artistaEscolhido;
    } else if (estado == TelaEstado.listaFaixas ||
        estado == TelaEstado.tocandoPlayer) {
      titulo = _c.faixasFiltradas.isNotEmpty
          ? _c.faixasFiltradas.first.album
          : 'Músicas';
    }

    return Column(
      children: [
        // Cabeçalho com voltar.
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 20, 6),
          child: Row(
            children: [
              if (!naRaiz)
                IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _c.pressionarBotaoMenu();
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24,
                  ),
                  tooltip: 'Voltar',
                ),
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _listaDoNivel(estado)),
      ],
    );
  }

  Widget _listaDoNivel(TelaEstado estado) {
    // ----- ARTISTAS -----
    if (estado == TelaEstado.listaArtistas) {
      final List<String> artistas = _c.artistas;

      if (artistas.isEmpty) return _vazio();

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        itemCount: artistas.length,
        itemBuilder: (context, i) {
          final String nome = artistas[i];
          return _linha(
            capa: _capaArtista(nome),
            titulo: nome,
            subtitulo:
                '${_qtdMusicasArtista(nome)} música(s)',
            selecionado: i == _c.indexSelecionado,
            aoTocar: () {
              HapticFeedback.lightImpact();
              // Mesmo fluxo dos launchers: seleciona e
              // abre os álbuns do artista.
              _c.tocarItem(i);
            },
          );
        },
      );
    }

    // ----- ÁLBUNS -----
    if (estado == TelaEstado.listaAlbuns) {
      final List<String> albuns = _c.albuns;

      if (albuns.isEmpty) return _vazio();

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        itemCount: albuns.length,
        itemBuilder: (context, i) {
          final String album = albuns[i];
          return _linha(
            capa: _capaAlbum(album),
            titulo: album,
            subtitulo:
                '${_qtdFaixasAlbum(album)} faixa(s)',
            selecionado: i == _c.indexSelecionado,
            aoTocar: () {
              HapticFeedback.lightImpact();
              _c.tocarItem(i);
            },
          );
        },
      );
    }

    // ----- MÚSICAS (listaFaixas ou tocandoPlayer) -----
    final faixas = _c.faixasFiltradas;

    if (faixas.isEmpty) return _vazio();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      itemCount: faixas.length,
      itemBuilder: (context, i) {
        final m = faixas[i];
        return _linha(
          capa: m.caminhoCapa,
          titulo: m.titulo,
          subtitulo: (m.faixa > 0)
              ? '${m.faixa}. ${m.artista}'
              : m.artista,
          selecionado: i == _c.indexSelecionado,
          aoTocar: () {
            HapticFeedback.lightImpact();
            // Toca e abre a tela de reprodução dedicada.
            _c.tocarItem(i);
            widget.aoAbrirPlayer();
          },
        );
      },
    );
  }

  Widget _vazio() {
    return Center(
      child: Text(
        'Nada por aqui ainda.',
        style: TextStyle(
          color: Colors.white.withOpacity(0.55),
          fontSize: 15,
        ),
      ),
    );
  }

  // Linha de lista no padrão visual do app. O MouseRegion
  // dá o HOVER da cor: entra → fundo da capa desta linha;
  // sai → volta pra seleção (estados independentes).
  Widget _linha({
    required String capa,
    required String titulo,
    required String subtitulo,
    required bool selecionado,
    required VoidCallback aoTocar,
  }) {
    return MouseRegion(
      onEnter: (_) => widget.aoHoverCor(capa),
      onExit: (_) => widget.aoHoverCor(null),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white
                .withOpacity(selecionado ? 0.12 : 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selecionado
                  ? Colors.white.withOpacity(0.24)
                  : Colors.white.withOpacity(0.10),
            ),
          ),
          child: Row(
            children: [
              CapaAlbum(caminhoCapa: capa, tamanho: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            Colors.white.withOpacity(0.62),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.white.withOpacity(0.45),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BARRA DE ABAS (Início / Biblioteca)
  // =========================================================

  Widget _barraAbas() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.10),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _abaItem('inicio', Icons.home_rounded, 'Início'),
            _abaItem(
              'biblioteca',
              Icons.library_music_rounded,
              'Biblioteca',
            ),
          ],
        ),
      ),
    );
  }

  Widget _abaItem(String id, IconData icone, String rotulo) {
    final bool ativa = _aba == id;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() => _aba = id);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icone,
                size: 23,
                color: ativa
                    ? Colors.white
                    : Colors.white.withOpacity(0.55),
              ),
              const SizedBox(height: 3),
              Text(
                rotulo,
                style: TextStyle(
                  color: ativa
                      ? Colors.white
                      : Colors.white.withOpacity(0.55),
                  fontSize: 11,
                  fontWeight:
                      ativa ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // CAPAS / CONTAGENS REAIS DA BIBLIOTECA
  // =========================================================

  // Capas do artista em ordem, SEM REPETIR (dedup). A
  // troca usa o MESMO contador global dos launchers
  // (cicloCapas): todos os artistas atualizam juntos, no
  // mesmo intervalo; artista com1 capa fica parado; capa
  // de álbum novo entra sozinha (recalculado a cada build).
  String _capaArtista(String artista) {
    final List<String> capas = <String>[];

    for (final m in _c.todasAsMusicas) {
      if (m.artista == artista &&
          m.caminhoCapa.isNotEmpty &&
          !capas.contains(m.caminhoCapa)) {
        capas.add(m.caminhoCapa);
      }
    }

    if (capas.isEmpty) return '';

    // Mesmo algoritmo do carrossel: índice = ciclo %
    // total → nunca repete a capa seguida (se houver
    // mais de uma).
    return capas[widget.cicloCapas % capas.length];
  }

  String _capaAlbum(String album) {
    for (final m in _c.todasAsMusicas) {
      if (m.album == album &&
          m.artista == _c.artistaEscolhido &&
          m.caminhoCapa.isNotEmpty) {
        return m.caminhoCapa;
      }
    }
    // Sem capa salva: primeira música do álbum serve.
    for (final m in _c.todasAsMusicas) {
      if (m.album == album &&
          m.artista == _c.artistaEscolhido) {
        return m.caminhoCapa;
      }
    }
    return '';
  }

  int _qtdMusicasArtista(String artista) {
    int n = 0;
    for (final m in _c.todasAsMusicas) {
      if (m.artista == artista) n++;
    }
    return n;
  }

  int _qtdFaixasAlbum(String album) {
    int n = 0;
    for (final m in _c.todasAsMusicas) {
      if (m.album == album &&
          m.artista == _c.artistaEscolhido) {
        n++;
      }
    }
    return n;
  }
}
