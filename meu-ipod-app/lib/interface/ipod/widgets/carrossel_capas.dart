import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:meu_ipod_app/servicos/config_app.dart';

// Item de uma posição do carrossel.
class ItemCarrossel {
  final String capa;
  final String titulo;
  final String subtitulo;

  const ItemCarrossel({
    required this.capa,
    required this.titulo,
    required this.subtitulo,
  });
}

// ==========================================================
// CARROSSEL 3D DE CAPAS (estilo da referência):
// a capa do centro fica grande e de frente, as laterais
// encolhem e viram pra dentro. Arrasta com dedo ou mouse,
// roda do mouse passa as capas, toca no centro pra abrir
// e toca na lateral pra trazer até o centro.
// ==========================================================

class CarrosselCapas extends StatefulWidget {
  final List<ItemCarrossel> itens;
  final int indexSelecionado;

  // Identifica o nível (artistas/álbuns/músicas) — quando
  // muda, o carrossel centraliza na hora, sem animação
  // atravessando listas diferentes.
  final String chave;

  final void Function(int) aoSelecionarLado;
  final void Function(int) aoTocarCentro;

  // Eixo do carrossel: Axis.horizontal (padrão — o
  // launcher atual, intacto) ou Axis.vertical (Launcher
  // de carrossel vertical: mesma matriz, eixo trocado).
  final Axis eixo;

  const CarrosselCapas({
    super.key,
    required this.itens,
    required this.indexSelecionado,
    required this.chave,
    required this.aoSelecionarLado,
    required this.aoTocarCentro,
    this.eixo = Axis.horizontal,
  });

  @override
  State<CarrosselCapas> createState() => _CarrosselCapasState();
}

class _CarrosselCapasState extends State<CarrosselCapas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  // Posição "flutuante" do carrossel (fracionária durante
  // o arrasto — dá aquele efeito de seguir o dedo).
  double _de = 0;
  double _para = 0;

  bool _arrastando = false;
  double _posicaoArrasto = 0;
  double _arrastoAcumulado = 0;

  // Quadrado: a maioria das capas gravadas dentro do
  // MP3 é quadrada, então a altura acompanha a largura.
  static const double _larguraCartao = 220;
  static const double _alturaCartao = _larguraCartao;
  static const double _sensibilidade = 150;

  // ===== ESPAÇAMENTO HORIZONTAL DAS CAPAS =====
  // Aumente esse número pra afastar mais as capas
  // (padrão 200). Diminua pra juntar. Vale pra todos
  // os níveis: artistas, álbuns e músicas.
  static const double _espacamentoCapas = 200;

  @override
  void initState() {
    super.initState();

    _anim = AnimationController(
      vsync: this,
      duration: Efeitos.duracaoCarrossel,
    );

    // Reconstrói a cada frame da animação.
    _anim.addListener(() {
      if (mounted) setState(() {});
    });

    final int inicial = _indiceSeguro(widget.indexSelecionado);
    _de = inicial.toDouble();
    _para = _de;
    _anim.value = 1;
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  double get _posicaoAtual => _de + (_para - _de) * _anim.value;

  int _indiceSeguro(int i) {
    final int ultimo = math.max(0, widget.itens.length - 1);
    if (i < 0) return 0;
    if (i > ultimo) return ultimo;
    return i;
  }

  // Rampa0→1 entre a e b.
  double _trecho(double v, double a, double b) {
    final double t = (v - a) / (b - a);
    if (t < 0) return 0;
    if (t > 1) return 1;
    return t;
  }

  @override
  void didUpdateWidget(covariant CarrosselCapas old) {
    super.didUpdateWidget(old);

    // O modo de animação pode ter mudado nas configurações.
    _anim.duration = Efeitos.duracaoCarrossel;

    // Trocou de nível ou de lista: centraliza na hora.
    if (old.chave != widget.chave ||
        old.itens.length != widget.itens.length) {
      _anim.stop();
      final int alvo = _indiceSeguro(widget.indexSelecionado);
      _de = alvo.toDouble();
      _para = _de;
      _anim.value = 1;
      return;
    }

    if (_arrastando) return;

    // O controlador mudou a seleção (toque na lateral,
    // roda do mouse): anima até a nova posição.
    if (widget.indexSelecionado != old.indexSelecionado) {
      final double alvo =
          _indiceSeguro(widget.indexSelecionado).toDouble();
      if (alvo != _posicaoAtual) {
        _anim.stop();
        _de = _posicaoAtual;
        _para = alvo;
        _anim.forward(from: 0);
      }
    }
  }

  // -------------------------------------------------------
  // GESTOS
  // -------------------------------------------------------

  void _iniciarArrasto() {
    _anim.stop();
    _de = _posicaoAtual;
    _para = _de;
    _anim.value = 1;
    _arrastando = true;
    _posicaoArrasto = _posicaoAtual;
    _arrastoAcumulado = 0;
  }

  void _atualizarArrasto(double delta) {
    _arrastoAcumulado += delta;
    final double limite =
        math.max(0, widget.itens.length - 1).toDouble();

    setState(() {
      _para = (_posicaoArrasto - _arrastoAcumulado / _sensibilidade)
          .clamp(0.0, limite)
          .toDouble();
    });
  }

  void _encerrarArrasto() {
    _arrastando = false;

    final int alvo = _indiceSeguro(_posicaoAtual.round());

    if (alvo != widget.indexSelecionado) {
      // Solto numa posição nova: o controlador confirma e
      // o didUpdateWidget anima até lá.
      widget.aoSelecionarLado(alvo);
    } else if (_posicaoAtual != alvo.toDouble()) {
      // Colou numa posição fracionária da própria seleção:
      // só ajusta a animação por conta própria.
      _anim.stop();
      _de = _posicaoAtual;
      _para = alvo.toDouble();
      _anim.forward(from: 0);
    }
  }

  void _aoRolar(PointerScrollEvent e) {
    if (_arrastando || widget.itens.isEmpty) return;

    final double delta =
        e.scrollDelta.dy != 0 ? e.scrollDelta.dy : e.scrollDelta.dx;
    if (delta.abs() < 0.5) return;

    final int passo = delta > 0 ? 1 : -1;
    widget.aoSelecionarLado(
      _indiceSeguro(widget.indexSelecionado + passo),
    );
  }

  // -------------------------------------------------------
  // DESENHO
  // -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (widget.itens.isEmpty) {
      return const Center(
        child: Text(
          'Nada por aqui ainda.',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    final double pos = _posicaoAtual;
    final List<Widget> cartoes = <Widget>[];

    for (int i = 0; i < widget.itens.length; i++) {
      final double d = i - pos;
      final double ad = d.abs();
      if (ad > 2.9) continue;

      // Escala: centro grande, laterais menores.
      double escala = 1.0;
      escala -= 0.22 * _trecho(ad, 0, 1);
      escala -= 0.16 * _trecho(ad, 1, 2);
      escala -= 0.12 * _trecho(ad, 2, 3);

      // Rotação: boca das laterais viradas pra dentro.
      double angulo = 0.85 * _trecho(ad, 0, 1) +
          0.15 * _trecho(ad, 1, 2);
      if (d < 0) angulo = -angulo;

      // Empurrão lateral (controlado por _espacamentoCapas).
      final double empurrao =
          _espacamentoCapas * _trecho(ad, 0, 1) +
              (_espacamentoCapas * 0.80) *
                  _trecho(ad, 1, 2) +
              (_espacamentoCapas * 0.65) *
                  _trecho(ad, 2, 3);
      final double tx = d < 0 ? -empurrao : empurrao;

      // Profundidade (fica pra trás).
      final double z = -85 * _trecho(ad, 0, 1) -
          80 * _trecho(ad, 1, 2) -
          70 * _trecho(ad, 2, 3);

      double opacidade = 1.0;
      if (ad > 2.4) {
        opacidade = ((2.9 - ad) / 0.5).clamp(0.0, 1.0).toDouble();
      }

      // No vertical o empurrão e a rotação trocam de eixo;
      // a escala/profundidade são idênticas.
      final bool naVertical = widget.eixo == Axis.vertical;

      final Matrix4 m = Matrix4.identity()
        ..setEntry(3, 2, -0.0016)
        ..translate(
          naVertical ? 0.0 : tx,
          naVertical ? tx : 0.0,
          z,
        );
      if (naVertical) {
        // Espelho vertical: a borda de fora (longe do
        // centro) recua pra trás, como no horizontal.
        m.rotateX(-angulo);
      } else {
        m.rotateY(angulo);
      }
      m.scale(escala);

      cartoes.add(
        Opacity(
          opacity: opacidade,
          child: IgnorePointer(
            ignoring: opacidade <= 0.05,
            child: Transform(
              alignment: Alignment.center,
              transform: m,
              child: _construirCartao(
                widget.itens[i],
                i,
                d.abs() < 0.5,
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onPanStart: (_) => _iniciarArrasto(),
      onPanUpdate: (d) => _atualizarArrasto(
        widget.eixo == Axis.vertical ? d.delta.dy : d.delta.dx,
      ),
      onPanEnd: (_) => _encerrarArrasto(),
      onPanCancel: () => _arrastando = false,
      child: Listener(
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) _aoRolar(e);
        },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: cartoes,
        ),
      ),
    );
  }

  Widget _construirCartao(
    ItemCarrossel item,
    int indice,
    bool ehCentro,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (ehCentro) {
          widget.aoTocarCentro(indice);
        } else {
          widget.aoSelecionarLado(indice);
        }
      },
      child: Container(
        width: _larguraCartao,
        height: _alturaCartao,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withOpacity(
              ehCentro ? 0.28 : 0.14,
            ),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.45),
              blurRadius: 26,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Recorte extra: garante que a capa fica100%
            // dentro do quadrado (cantos e laterais).
            ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: _construirCapa(item.capa),
            ),

            // Faixa de vidro com o nome (igual referência).
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(17),
                  bottomRight: Radius.circular(17),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 14,
                    sigmaY: 14,
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      12,
                      10,
                      12,
                      12,
                    ),
                    color: Colors.white.withOpacity(0.16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirCapa(String caminho) {
    if (caminho.isEmpty) {
      return Container(
        color: const Color(0xFF2A2A2A),
        child: const Center(
          child: Icon(
            Icons.music_note,
            color: Colors.white24,
            size: 56,
          ),
        ),
      );
    }

    return Image(
      image: caminho.startsWith('http://') ||
              caminho.startsWith('https://')
          ? NetworkImage(caminho)
          : FileImage(File(caminho)),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFF2A2A2A),
          child: const Center(
            child: Icon(
              Icons.music_note,
              color: Colors.white24,
              size: 56,
            ),
          ),
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: const Color(0xFF232323),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white38,
              ),
            ),
          ),
        );
      },
    );
  }
}
