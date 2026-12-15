import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/capa_album.dart';
import 'package:meu_ipod_app/modelos/musica.dart';

import 'tela_player_completa.dart';

// ==========================================================
// TELA PRINCIPAL — interface moderna de tela cheia
// (artistas → álbuns → faixas) + player completo + mini-player.
// Sem roda de clique, sem botãozinhos: tudo no toque.
// ==========================================================

class TelaIpodCompleto extends StatelessWidget {
  const TelaIpodCompleto({super.key});

  @override
  Widget build(BuildContext context) {
    final ControladorIpod controller =
        Provider.of<ControladorIpod>(context);

    // Primeira vez (ou troca de pasta) → escolher pasta.
    if (controller.precisaEscolherPasta) {
      return EscolherPasta(
        aviso: controller.avisoPasta,
        onEscolher: controller.definirPasta,
      );
    }

    // Tela cheia do player.
    if (controller.estadoAtual == TelaEstado.tocandoPlayer) {
      return const TelaPlayerCompleta();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1B1B1D),
              Color(0xFF141416),
              Color(0xFF101012),
            ],
          ),
        ),
        child: SafeArea(child: _corpoLista(controller)),
      ),
      bottomNavigationBar: _miniPlayer(controller),
    );
  }

  // ==========================================================
  // CORPO — uma lista por tela
  // ==========================================================

  Widget _corpoLista(ControladorIpod c) {
    switch (c.estadoAtual) {
      case TelaEstado.carregando:
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );

      case TelaEstado.listaAlbuns:
        return _telaAlbuns(c);

      case TelaEstado.listaFaixas:
        return _telaFaixas(c);

      case TelaEstado.listaArtistas:
      default:
        return _telaArtistas(c);
    }
  }

  // ==========================================================
  // ARTISTAS (raiz)
  // ==========================================================

  Widget _telaArtistas(ControladorIpod c) {
    final List<String> artistas = c.artistas;

    final Map<String, String> capas = <String, String>{};
    final Map<String, int> contagens = <String, int>{};

    for (final Musica m in c.todasAsMusicas) {
      capas.putIfAbsent(m.artista, () => m.caminhoCapa);
      contagens[m.artista] = (contagens[m.artista] ?? 0) + 1;
    }

    return Column(
      children: [
        _BarraTopo(
          titulo: 'Artistas',
          legenda: '${artistas.length} artista(s)',
          aoVoltar: null,
          aoTrocarPasta: c.trocarPasta,
        ),
        Expanded(
          child: _lista(
            itemCount: artistas.length,
            indiceSelecionado: c.indexSelecionado,
            aoTocar: c.tocarItem,
            linha: (context, i) {
              final String nome = artistas[i];
              return _LinhaComum(
                capa: capas[nome] ?? '',
                titulo: nome,
                legenda: '${contagens[nome] ?? 0} música(s)',
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // ÁLBUNS DO ARTISTA ESCOLHIDO
  // ==========================================================

  Widget _telaAlbuns(ControladorIpod c) {
    final List<String> albuns = c.albuns;

    final Map<String, String> capas = <String, String>{};
    final Map<String, int> contagens = <String, int>{};

    for (final Musica m in c.todasAsMusicas) {
      if (m.artista != c.artistaEscolhido) {
        continue;
      }
      capas.putIfAbsent(m.album, () => m.caminhoCapa);
      contagens[m.album] = (contagens[m.album] ?? 0) + 1;
    }

    return Column(
      children: [
        _BarraTopo(
          titulo: 'Álbuns',
          legenda: c.artistaEscolhido,
          aoVoltar: c.pressionarBotaoMenu,
        ),
        Expanded(
          child: _lista(
            itemCount: albuns.length,
            indiceSelecionado: c.indexSelecionado,
            aoTocar: c.tocarItem,
            linha: (context, i) {
              final String album = albuns[i];
              return _LinhaComum(
                capa: capas[album] ?? '',
                titulo: album,
                legenda: '${contagens[album] ?? 0} faixa(s)',
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // FAIXAS DO ÁLBUM ESCOLHIDO
  // ==========================================================

  Widget _telaFaixas(ControladorIpod c) {
    final List<Musica> faixas = c.faixasFiltradas;

    return Column(
      children: [
        _BarraTopo(
          titulo: 'Faixas',
          legenda: '${c.artistaEscolhido} • ${c.albumEscolhido}',
          aoVoltar: c.pressionarBotaoMenu,
        ),
        Expanded(
          child: _lista(
            itemCount: faixas.length,
            indiceSelecionado: c.indexSelecionado,
            aoTocar: c.tocarItem,
            linha: (context, i) {
              final Musica m = faixas[i];
              final bool ativa = c.musicaAtiva?.id == m.id;

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            m.titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ativa
                                  ? const Color(0xFFFFC94D)
                                  : Colors.white,
                              fontSize: 15,
                              fontWeight:
                                  ativa ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.artista,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (ativa)
                      const Icon(
                        Icons.graphic_eq,
                        color: Color(0xFFFFC94D),
                        size: 20,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // LISTA PADRÃO (largura confortável, toque em qualquer linha)
  // ==========================================================

  Widget _lista({
    required int itemCount,
    required int indiceSelecionado,
    required void Function(int) aoTocar,
    required Widget Function(BuildContext, int) linha,
  }) {
    if (itemCount == 0) {
      return const Center(
        child: Text(
          'Nada por aqui ainda.',
          style: TextStyle(color: Colors.white38, fontSize: 15),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          itemCount: itemCount,
          itemBuilder: (context, i) {
            final bool selecionado = i == indiceSelecionado;

            return Material(
              color: selecionado
                  ? Colors.white.withOpacity(0.07)
                  : Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  aoTocar(i);
                },
                child: linha(context, i),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================================
  // MINI-PLAYER (barra fixa enquanto navega)
  // ==========================================================

  Widget? _miniPlayer(ControladorIpod c) {
    final Musica? atual = c.musicaAtiva;

    if (atual == null) {
      return null;
    }

    return Material(
      color: const Color(0xFF1A1A1C),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white12)),
        ),
        child: SafeArea(
          top: false,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              // Menu longo: abre a tela cheia do player.
              c.pressionarBotaoMenuLongo();
            },
            child: SizedBox(
              height: 64,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    CapaAlbum(
                      caminhoCapa: atual.caminhoCapa,
                      tamanho: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            atual.titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            atual.artista,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.alternarPlayPause();
                      },
                      icon: Icon(
                        c.estaTocando ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.tocarProximaDaFila();
                      },
                      icon: const Icon(
                        Icons.skip_next,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================================
// BARRA DE TOPO (voltar + título + legenda)
// ==========================================================

class _BarraTopo extends StatelessWidget {
  final String titulo;
  final String? legenda;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoTrocarPasta;

  const _BarraTopo({
    required this.titulo,
    this.legenda,
    this.aoVoltar,
    this.aoTrocarPasta,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        aoVoltar == null ? 20 : 6,
        10,
        8,
        6,
      ),
      child: Row(
        children: [
          if (aoVoltar != null)
            IconButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                aoVoltar!();
              },
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (legenda != null && legenda!.isNotEmpty)
                  Text(
                    legenda!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          if (aoTrocarPasta != null)
            IconButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                aoTrocarPasta!();
              },
              icon: const Icon(Icons.folder_open, color: Colors.white54),
              tooltip: 'Trocar pasta',
            ),
        ],
      ),
    );
  }
}

// ==========================================================
// LINHA PADRÃO DE LISTA (capa + textos + seta)
// ==========================================================

class _LinhaComum extends StatelessWidget {
  final String capa;
  final String titulo;
  final String legenda;

  const _LinhaComum({
    required this.capa,
    required this.titulo,
    required this.legenda,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          CapaAlbum(caminhoCapa: capa, tamanho: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  legenda,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white24, size: 26),
        ],
      ),
    );
  }
}
