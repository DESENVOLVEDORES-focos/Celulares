import 'dart:io';

import 'package:flutter/material.dart';
import '../../../controle/controlador_ipod.dart';

class VisorAlbunsFliperama extends StatelessWidget {
  final ControladorIpod controller;
  final int index;
  final List<String> itensMenu;
  final Widget Function() construirFundoMetal;
  final Widget Function(String) construirRodape;

  const VisorAlbunsFliperama({
    super.key,
    required this.controller,
    required this.index,
    required this.itensMenu,
    required this.construirFundoMetal,
    required this.construirRodape,
  });

  @override
  Widget build(BuildContext context) {
    // Arrasto com o dedo/mouse: passa os álbuns
    // na fila (substitui a roda).
    double arrasto = 0.0;

    return GestureDetector(
      onVerticalDragUpdate: (d) {
        arrasto += d.delta.dy;

        // Na tela dos ÁLBUNS a fila PARA nas pontas:
        // não pula do primeiro pro último (isso
        // bagunçava a animação). Arrastou pra baixo =
        // anterior, pra cima = próximo.
        final int qtd = itensMenu.length;

        if (qtd == 0) return;

        if (arrasto > 55) {
          arrasto = 0;
          if (index > 0) {
            controller.selecionarItem(index - 1);
          }
        } else if (arrasto < -55) {
          arrasto = 0;
          if (index < qtd - 1) {
            controller.selecionarItem(index + 1);
          }
        }
      },
      child: Stack(
        children: [
          construirFundoMetal(),
          Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final alturaCentro =
                        constraints.maxHeight / 2;

                    return Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: List.generate(itensMenu.length, (i) {
                        final bool ehOAtivo = i == index;
                        final String nomeAlbum = itensMenu[i];

                        final musicaDoAlbum =
                            controller.todasAsMusicas.firstWhere(
                          (m) =>
                              m.artista ==
                                  controller.artistaEscolhido &&
                              m.album == nomeAlbum,
                        );

                        final String caminhoCapa =
                            musicaDoAlbum.caminhoCapa;

                        final int distanciaVertical = i - index;

                        return AnimatedPositioned(
                          duration:
                              const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          top: (alturaCentro - 50) +
                              (distanciaVertical * 82.0),
                          child: AnimatedScale(
                            scale: ehOAtivo ? 1.0 : 0.76,
                            duration:
                                const Duration(milliseconds: 220),
                            child: AnimatedOpacity(
                              opacity: ehOAtivo
                                  ? 1.0
                                  : (distanciaVertical.abs() > 1
                                      ? 0.0
                                      : 0.35),
                              duration:
                                  const Duration(milliseconds: 220),
                              child: IgnorePointer(
                                // Capas fora da área visível não
                                // podem pegar o toque.
                                ignoring: distanciaVertical
                                        .abs() >
                                    1,
                                child: GestureDetector(
                                  behavior:
                                      HitTestBehavior.opaque,
                                  onTap: () {
                                    // 1º toque = girar a capa
                                    // até o centro (seleção).
                                    // 2º toque na capa do centro =
                                    // entrar no álbum.
                                    if (ehOAtivo) {
                                      controller.tocarItem(i);
                                    } else {
                                      controller.selecionarItem(i);
                                    }
                                  },
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0025)
                                      ..rotateX(
                                        distanciaVertical < 0
                                            ? 0.45
                                            : (distanciaVertical > 0
                                                ? -0.45
                                                : 0.0),
                                      ),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(
                                                6),
                                        border: Border.all(
                                          color: ehOAtivo
                                              ? const Color(
                                                  0xFF2196F3)
                                              : Colors.black87,
                                          width:
                                              ehOAtivo ? 2.5 : 1.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: ehOAtivo
                                                ? const Color(
                                                        0xFF2196F3)
                                                    .withOpacity(0.3)
                                                : Colors.black38,
                                            blurRadius:
                                                ehOAtivo ? 12 : 6,
                                            offset: const Offset(
                                                0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(
                                                4),
                                        child: caminhoCapa.isNotEmpty
                                            ? Image(
                                                image: caminhoCapa
                                                            .startsWith(
                                                                'http://') ||
                                                        caminhoCapa
                                                            .startsWith(
                                                                'https://')
                                                    ? NetworkImage(
                                                        caminhoCapa,
                                                      )
                                                    : FileImage(
                                                        File(
                                                          caminhoCapa,
                                                        ),
                                                      ),
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return Container(
                                                    color: Colors
                                                        .grey
                                                        .shade900,
                                                  );
                                                },
                                              )
                                            : Container(
                                                color: Colors
                                                    .grey.shade900,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              construirRodape(itensMenu[index]),
            ],
          ),
        ],
      ),
    );
  }
}
