import 'dart:io';

import 'package:flutter/material.dart';
import '../../../controle/controlador_ipod.dart';

class VisorMusicasVinil extends StatelessWidget {
  final ControladorIpod controller;
  final int index;
  final List<String> itensMenu;
  final String tituloMenu;
  final ScrollController scrollController;
  final Widget Function() construirFundoMetal;
  final Widget Function(String) construirCabecalho;

  const VisorMusicasVinil({
    super.key,
    required this.controller,
    required this.index,
    required this.itensMenu,
    required this.tituloMenu,
    required this.scrollController,
    required this.construirFundoMetal,
    required this.construirCabecalho,
  });

  @override
  Widget build(BuildContext context) {
    final String imagemCapaMusicas =
        controller.faixasFiltradas.isNotEmpty
            ? controller.faixasFiltradas.first.caminhoCapa
            : "";

    Widget construirImagemCapa({
      BoxFit fit = BoxFit.cover,
      bool circular = false,
    }) {
      final Widget imagem = imagemCapaMusicas.isNotEmpty
          ? Image(
              image: imagemCapaMusicas
                      .startsWith('http://') ||
                  imagemCapaMusicas.startsWith('https://')
                  ? NetworkImage(imagemCapaMusicas)
                  : FileImage(
                      File(imagemCapaMusicas),
                    ),
              fit: fit,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade900,
                );
              },
            )
          : Container(
              color: Colors.grey.shade900,
            );

      if (circular) {
        return ClipOval(child: imagem);
      }

      return imagem;
    }

    return Stack(
      children: [
        construirFundoMetal(),
        Column(
          children: [
            construirCabecalho(tituloMenu),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 45,
                            child: Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF111111),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withOpacity(0.5),
                                    blurRadius: 6,
                                    offset: const Offset(3, 2),
                                  ),
                                ],
                                border: Border.all(
                                  color:
                                      Colors.white.withOpacity(0.04),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.black26,
                                    width: 2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: ClipOval(
                                  child: SizedBox(
                                    width: 26,
                                    height: 26,
                                    child: construirImagemCapa(
                                      circular: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(5),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      Colors.black.withOpacity(0.7),
                                  blurRadius: 10,
                                  offset: const Offset(1, 4),
                                ),
                              ],
                              border: Border.all(
                                color:
                                    Colors.white.withOpacity(0.12),
                                width: 0.8,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(4),
                              child: construirImagemCapa(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        scrollbarTheme: ScrollbarThemeData(
                          thumbColor:
                              WidgetStateProperty.all(
                            Colors.white12,
                          ),
                        ),
                      ),
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: itensMenu.length,
                        itemExtent: 38.0,
                        padding:
                            const EdgeInsets.symmetric(vertical: 6),
                        itemBuilder: (context, i) {
                          final bool itemSelecionado =
                              i == index;

                          return GestureDetector(
                            // Tocar na faixa = tocar na hora.
                            onTap: () =>
                                controller.tocarItem(i),
                            child: AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 80),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              gradient: itemSelecionado
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF1E88E5),
                                        Color(0xFF1565C0),
                                      ],
                                    )
                                  : null,
                              borderRadius:
                                  BorderRadius.circular(4),
                              border: itemSelecionado
                                  ? Border.all(
                                      color:
                                          const Color(0xFF64B5F6),
                                      width: 0.5,
                                    )
                                  : null,
                            ),
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            child: Row(
                              children: [
                                if (itemSelecionado)
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      right: 5.0,
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                Expanded(
                                  child: Text(
                                    itensMenu[i],
                                    style: TextStyle(
                                      color: itemSelecionado
                                          ? Colors.white
                                          : const Color(0xFFB0B0B0),
                                      fontWeight: itemSelecionado
                                          ? FontWeight.w900
                                          : FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}