import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import '../../../controle/controlador_ipod.dart';

class VisorArtistasAurora extends StatefulWidget {
  final ControladorIpod controller;
  final int index;
  final List<String> itensMenu;
  final Widget Function() construirFundoMetal;
  final Widget Function(String) construirRodape;

  const VisorArtistasAurora({
    super.key,
    required this.controller,
    required this.index,
    required this.itensMenu,
    required this.construirFundoMetal,
    required this.construirRodape,
  });

  @override
  State<VisorArtistasAurora> createState() =>
      _VisorArtistasAuroraState();
}

class _VisorArtistasAuroraState
    extends State<VisorArtistasAurora> {
  late int _centroVisual;

  // ============================================================
  // CAPAS POR ARTISTA
  // ============================================================

  final Map<String, List<String>> _capasPorArtista = {};

  final Map<String, Timer> _timersPorArtista = {};

  // Guarda quais artistas já foram sincronizados.
  Set<String> _artistasConhecidos = {};

  @override
  void initState() {
    super.initState();

    _centroVisual = widget.index;

    _sincronizarArtistas();
  }

  @override
  void didUpdateWidget(
    covariant VisorArtistasAurora oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (widget.itensMenu.isEmpty) {
      _centroVisual = 0;
      _sincronizarArtistas();
      return;
    }

    // ==========================================================
    // SINCRONIZA AS CAPAS SEM REINICIAR OS TIMERS EXISTENTES
    // ==========================================================

    _sincronizarArtistas();

    // ==========================================================
    // PROTEÇÃO DO ÍNDICE
    // ==========================================================

    final int quantidadeAtual =
        widget.itensMenu.length;

    if (widget.index < 0) {
      _centroVisual = 0;
    } else if (widget.index >= quantidadeAtual) {
      _centroVisual = quantidadeAtual - 1;
    }

    // ==========================================================
    // LÓGICA DO CARROSSEL INFINITO
    // ==========================================================

    if (oldWidget.itensMenu.length !=
        widget.itensMenu.length) {
      _centroVisual = widget.index.clamp(
        0,
        quantidadeAtual - 1,
      );
      return;
    }

    final int quantidade =
        widget.itensMenu.length;

    if (quantidade <= 1) {
      _centroVisual = 0;
      return;
    }

    final int indiceAnterior =
        ((oldWidget.index % quantidade) +
            quantidade) %
        quantidade;

    final int novoIndice =
        ((widget.index % quantidade) +
            quantidade) %
        quantidade;

    int diferenca =
        novoIndice - indiceAnterior;

    // ==========================================================
    // ÚLTIMO → PRIMEIRO
    //
    // Exemplo:
    // 4 → 0
    //
    // Visualmente isso é apenas +1.
    // ==========================================================

    if (indiceAnterior == quantidade - 1 &&
        novoIndice == 0) {
      diferenca = 1;
    }

    // ==========================================================
    // PRIMEIRO → ÚLTIMO
    //
    // Exemplo:
    // 0 → 4
    //
    // Visualmente isso é apenas -1.
    // ==========================================================

    else if (indiceAnterior == 0 &&
        novoIndice == quantidade - 1) {
      diferenca = -1;
    }

    // ==========================================================
    // MOVIMENTO NORMAL
    // ==========================================================

    _centroVisual += diferenca;
  }

  // ============================================================
  // SINCRONIZAÇÃO DOS ARTISTAS
  // ============================================================

  void _sincronizarArtistas() {
    final Set<String> artistasAtuais =
        widget.itensMenu.toSet();

    // ------------------------------------------------------------
    // REMOVE ARTISTAS QUE NÃO EXISTEM MAIS
    // ------------------------------------------------------------

    final List<String> artistasRemovidos =
        _artistasConhecidos
            .difference(artistasAtuais)
            .toList();

    for (final artista in artistasRemovidos) {
      _timersPorArtista[artista]?.cancel();
      _timersPorArtista.remove(artista);

      _capasPorArtista.remove(artista);
    }

    // ------------------------------------------------------------
    // CRIA / ATUALIZA ARTISTAS NOVOS
    // ------------------------------------------------------------

    for (final artista in artistasAtuais) {
      if (!_capasPorArtista.containsKey(artista)) {
        _carregarCapasDoArtista(artista);
      }
    }

    _artistasConhecidos = artistasAtuais;
  }

  // ============================================================
  // CARREGA CAPAS DE UM ARTISTA
  // ============================================================

  void _carregarCapasDoArtista(String nomeArtista) {
    final List<String> novasCapas = widget
        .controller
        .todasAsMusicas
        .where(
          (musica) {
            final String capa =
                musica.caminhoCapa.trim();

            return musica.artista == nomeArtista &&
                capa.isNotEmpty;
          },
        )
        .map(
          (musica) => musica.caminhoCapa.trim(),
        )
        .toSet()
        .toList();

    _capasPorArtista[nomeArtista] = novasCapas;

    // ==========================================================
    // O ÍNDICE AGORA FICA NO CONTROLADOR
    // ==========================================================

    widget.controller
        .indiceCapaAuroraPorArtista[nomeArtista] ??= 0;

    if (novasCapas.isNotEmpty &&
        widget.controller
                .indiceCapaAuroraPorArtista[nomeArtista]! >=
            novasCapas.length) {
      widget.controller
          .indiceCapaAuroraPorArtista[nomeArtista] = 0;
    }

    debugPrint(
      '🎨 $nomeArtista: '
      '${novasCapas.length} capa(s) encontrada(s).',
    );

    for (int i = 0; i < novasCapas.length; i++) {
      debugPrint(
        '   [$i] ${novasCapas[i]}',
      );
    }

    // ------------------------------------------------------------
    // CADA ARTISTA RECEBE SEU PRÓPRIO TIMER
    // ------------------------------------------------------------

    _agendarTrocaArtista(nomeArtista);
  }

  // ============================================================
  // TIMER INDIVIDUAL DO ARTISTA
  // ============================================================

  void _agendarTrocaArtista(String nomeArtista) {
    _timersPorArtista[nomeArtista]?.cancel();

    final List<String>? capas =
        _capasPorArtista[nomeArtista];

    if (capas == null || capas.length <= 1) {
      debugPrint(
        '⏸️ $nomeArtista: '
        'menos de 2 capas diferentes.',
      );

      return;
    }

    const Duration intervalo =
        Duration(seconds: 25);

    debugPrint(
      '⏱️ $nomeArtista: '
      'próxima troca em 25 segundos.',
    );

    _timersPorArtista[nomeArtista] = Timer(
      intervalo,
      () => _trocarCapaArtista(nomeArtista),
    );
  }

  // ============================================================
  // TROCA A CAPA DE UM ARTISTA ESPECÍFICO
  // ============================================================

  void _trocarCapaArtista(String nomeArtista) {
    if (!mounted) {
      return;
    }

    final List<String>? capas =
        _capasPorArtista[nomeArtista];

    if (capas == null || capas.length <= 1) {
      return;
    }

    // ==========================================================
    // PEGA O ÍNDICE QUE ESTÁ NO CONTROLADOR
    // ==========================================================

    final int capaAnterior =
        widget.controller
            .indiceCapaAuroraPorArtista[nomeArtista] ??
        0;

    final int novaCapa =
        (capaAnterior + 1) % capas.length;

    debugPrint(
      '🖼️ $nomeArtista: '
      'trocando ${capaAnterior + 1}/${capas.length} '
      '→ ${novaCapa + 1}/${capas.length}',
    );

    setState(() {
      // ========================================================
      // SALVA O NOVO ÍNDICE NO CONTROLADOR
      // ========================================================

      widget.controller
          .indiceCapaAuroraPorArtista[nomeArtista] =
          novaCapa;
    });

    // ----------------------------------------------------------
    // O MESMO ARTISTA GANHA OUTROS 25 SEGUNDOS
    // ----------------------------------------------------------

    _agendarTrocaArtista(nomeArtista);
  }

  // ============================================================
  // CAPA ATUAL DO ARTISTA
  // ============================================================

  String? _obterCapaAtual(String nomeArtista) {
    final List<String>? capas =
        _capasPorArtista[nomeArtista];

    if (capas == null || capas.isEmpty) {
      return null;
    }

    // ==========================================================
    // PEGA O ÍNDICE SALVO NO CONTROLADOR
    // ==========================================================

    int indice =
        widget.controller
            .indiceCapaAuroraPorArtista[nomeArtista] ??
        0;

    if (indice < 0 || indice >= capas.length) {
      indice = 0;

      widget.controller
          .indiceCapaAuroraPorArtista[nomeArtista] = 0;
    }

    return capas[indice];
  }

  // ============================================================
  // ÍNDICE REAL DO CARROSSEL
  // ============================================================

  int _indiceReal(int indiceVisual) {
    final int quantidade =
        widget.itensMenu.length;

    if (quantidade == 0) {
      return 0;
    }

    return ((indiceVisual % quantidade) +
            quantidade) %
        quantidade;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (widget.itensMenu.isEmpty) {
      return Stack(
        children: [
          widget.construirFundoMetal(),
        ],
      );
    }

    // ==========================================================
    // PROTEÇÃO DO ÍNDICE DO RODAPÉ
    // ==========================================================

    final int quantidadeItens =
        widget.itensMenu.length;

    final int indiceRodapeSeguro =
        ((widget.index % quantidadeItens) +
            quantidadeItens) %
        quantidadeItens;

    // Arrasto com o dedo/mouse: passa os artistas
    // no carrossel (substitui a roda).
    double arrasto = 0.0;

    return GestureDetector(
      onHorizontalDragUpdate: (d) {
        arrasto += d.delta.dx;

        // Arrastou pra direita = anterior; pra
        // esquerda = próximo. Chegou no fim, volta
        // ao começo (carrossel infinito).
        if (arrasto > 55) {
          arrasto = 0;
          widget.controller.selecionarItem(
            (widget.index - 1 + quantidadeItens) %
                quantidadeItens,
          );
        } else if (arrasto < -55) {
          arrasto = 0;
          widget.controller.selecionarItem(
            (widget.index + 1) % quantidadeItens,
          );
        }
      },
      child: Stack(
      children: [
        widget.construirFundoMetal(),

        Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (
                  context,
                  constraints,
                ) {
                  final double larguraCentro =
                      constraints.maxWidth / 2;

                  /*
                   * Criamos várias posições virtuais:
                   *
                   * -3  -2  -1   0  +1  +2  +3
                   *
                   * Isso permite que o carrossel continue
                   * infinitamente.
                   */

                  final List<int> posicoesVisuais = [];

                  for (
                    int distancia = -3;
                    distancia <= 3;
                    distancia++
                  ) {
                    posicoesVisuais.add(
                      _centroVisual + distancia,
                    );
                  }

                  // ==================================================
                  // RECORTE DA ÁREA DA TELA
                  // ==================================================

                  return ClipRect(
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.hardEdge,
                      children: posicoesVisuais.map(
                        (indiceVisual) {
                          final int indiceReal =
                              _indiceReal(
                            indiceVisual,
                          );

                          final int distanciaDoCentro =
                              indiceVisual -
                                  _centroVisual;

                          final bool ehOAtivo =
                              distanciaDoCentro == 0;

                          final String nomeArtista =
                              widget.itensMenu[
                                indiceReal
                              ];

                          final String? capaAtual =
                              _obterCapaAtual(
                            nomeArtista,
                          );

                          double deslocamentoX =
                              distanciaDoCentro *
                                  80.0;

                          if (distanciaDoCentro > 0) {
                            deslocamentoX += 20.0;
                          }

                          if (distanciaDoCentro < 0) {
                            deslocamentoX -= 20.0;
                          }

                          /*
                           * A chave continua sendo o índice
                           * VISUAL.
                           *
                           * Isso mantém o movimento do
                           * carrossel funcionando.
                           *
                           * O timer das capas NÃO depende
                           * dessa chave.
                           */

                          return AnimatedPositioned(
                            key: ValueKey(
                              'artista-visual-$indiceVisual',
                            ),
                            duration:
                                const Duration(
                              milliseconds: 200,
                            ),
                            curve:
                                Curves.easeOutCubic,
                            left:
                                (larguraCentro - 55) +
                                    deslocamentoX,
                            child:
                                GestureDetector(
                              behavior:
                                  HitTestBehavior.opaque,
                              onTap: () {
                                // 1º toque = centralizar o
                                // artista no carrossel.
                                // 2º toque no ativo = entrar
                                // nos álbuns dele.
                                if (ehOAtivo) {
                                  widget.controller
                                      .tocarItem(
                                    indiceReal,
                                  );
                                } else {
                                  widget.controller
                                      .selecionarItem(
                                    indiceReal,
                                  );
                                }
                              },
                              child: _CardArtistaRotativo(
                                nomeArtista:
                                    nomeArtista,
                                capaAtual:
                                    capaAtual,
                                ehOAtivo:
                                    ehOAtivo,
                                distanciaDoCentro:
                                    distanciaDoCentro,
                              ),
                            ),
                          );
                        },
                      ).toList(),
                    ),
                  );
                },
              ),
            ),

            // ==================================================
            // RODAPÉ PROTEGIDO
            // ==================================================

            widget.construirRodape(
              widget.itensMenu[
                indiceRodapeSeguro
              ],
            ),
          ],
        ),
      ],
      ),
    );
  }

  // ============================================================
  // LIMPEZA
  // ============================================================

  @override
  void dispose() {
    for (final timer
        in _timersPorArtista.values) {
      timer.cancel();
    }

    _timersPorArtista.clear();

    super.dispose();
  }
}

// ================================================================
// CARD DO ARTISTA
// ================================================================

class _CardArtistaRotativo
    extends StatelessWidget {
  final String nomeArtista;
  final String? capaAtual;
  final bool ehOAtivo;
  final int distanciaDoCentro;

  const _CardArtistaRotativo({
    required this.nomeArtista,
    required this.capaAtual,
    required this.ehOAtivo,
    required this.distanciaDoCentro,
  });

  @override
  Widget build(BuildContext context) {
    final bool temCapa =
        capaAtual != null &&
        capaAtual!.isNotEmpty;

    final bool deveAparecer =
        distanciaDoCentro.abs() <= 2;

    return AnimatedScale(
      scale: ehOAtivo ? 1.0 : 0.75,
      duration:
          const Duration(milliseconds: 200),
      child: AnimatedOpacity(
        opacity: ehOAtivo
            ? 1.0
            : (deveAparecer ? 0.5 : 0.0),
        duration:
            const Duration(milliseconds: 200),
        child: IgnorePointer(
          ignoring: !deveAparecer,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(8),

              border: Border.all(
                color: ehOAtivo
                    ? const Color(0xFF2196F3)
                    : Colors.black45,
                width:
                    ehOAtivo ? 2.5 : 1.0,
              ),

              boxShadow: ehOAtivo
                  ? [
                      BoxShadow(
                        color:
                            const Color(
                          0xFF2196F3,
                        ).withOpacity(0.4),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color:
                            Colors.black.withOpacity(
                          0.5,
                        ),
                        blurRadius: 6,
                      ),
                    ],
            ),

            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(6),

              child: temCapa
                  ? AnimatedSwitcher(
                      duration:
                          const Duration(
                        milliseconds: 1400,
                      ),
                      switchInCurve:
                          Curves.easeInOut,
                      switchOutCurve:
                          Curves.easeInOut,

                      transitionBuilder:
                          (
                        Widget child,
                        Animation<double>
                            animation,
                      ) {
                        return FadeTransition(
                          opacity: animation,
                          child: child,
                        );
                      },

                      child: Image(
                        image: capaAtual!.startsWith(
                                  'http://',
                                ) ||
                                capaAtual!.startsWith(
                                  'https://',
                                )
                            ? NetworkImage(capaAtual!)
                            : FileImage(
                                File(capaAtual!),
                              ),
                        key: ValueKey(
                          capaAtual,
                        ),
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,

                        loadingBuilder:
                            (
                          context,
                          child,
                          loadingProgress,
                        ) {
                          if (loadingProgress ==
                              null) {
                            return child;
                          }

                          return const Center(
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          );
                        },

                        errorBuilder:
                            (
                          context,
                          error,
                          stackTrace,
                        ) {
                          debugPrint(
                            '❌ Erro ao carregar capa:',
                          );

                          debugPrint(
                            'Artista: '
                            '$nomeArtista',
                          );

                          debugPrint(
                            'URL: $capaAtual',
                          );

                          debugPrint(
                            'Erro: $error',
                          );

                          return const Center(
                            child: Icon(
                              Icons.album,
                              size: 50,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.album,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}