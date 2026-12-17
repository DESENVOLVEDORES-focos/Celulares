import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 14 · Baralho de Artistas
/// Os artistas são um baralho: arraste a carta do topo (rotação + arremesso). Toque para
/// distribuir a mão de álbuns em leque. A carta de álbum escolhida vira e mostra as faixas.
class Animation14 extends StatefulWidget {
  const Animation14({super.key});

  @override
  State<Animation14> createState() => _Animation14State();
}

class _Animation14State extends State<Animation14> with TickerProviderStateMixin {
  final order = List<int>.generate(kArtists.length, (i) => i);
  Offset drag = Offset.zero;
  late final AnimationController snap = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final AnimationController hand = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Album? pick;
  int playing = -1;
  bool animating = false;

  Artist get top => kArtists[order[0]];

  @override
  void dispose() {
    snap.dispose();
    hand.dispose();
    flip.dispose();
    super.dispose();
  }

  void _animDrag(Offset to, Curve curve, {VoidCallback? done, int ms = 380}) {
    final from = drag;
    snap.duration = Duration(milliseconds: ms);
    void l() => setState(() => drag = Offset.lerp(from, to, curve.transform(snap.value))!);
    snap.addListener(l);
    snap.forward(from: 0).whenComplete(() {
      snap.removeListener(l);
      done?.call();
    });
  }

  void _dragEnd(double vx, double w) {
    final fling = drag.dx.abs() > w * .28 || vx.abs() > 900;
    if (fling) {
      final dir = (drag.dx.abs() > 8 ? drag.dx : vx).sign;
      _animDrag(Offset(dir * w * 1.5, drag.dy + 60), Curves.easeIn, ms: 320, done: () {
        if (!mounted) return;
        setState(() {
          order.add(order.removeAt(0));
          drag = Offset.zero;
        });
      });
    } else {
      _animDrag(Offset.zero, Curves.easeOutBack);
    }
  }

  Future<void> _deal() async {
    if (animating) return;
    animating = true;
    await hand.forward(from: 0);
    animating = false;
  }

  Future<void> _undeal() async {
    if (animating) return;
    animating = true;
    if (pick != null) {
      await flip.reverse();
      if (mounted) setState(() => pick = null);
    }
    await hand.reverse();
    animating = false;
  }

  Future<void> _pickAlbum(Album a) async {
    if (animating) return;
    animating = true;
    setState(() {
      pick = a;
      playing = -1;
    });
    await flip.forward(from: 0);
    animating = false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      var ch = math.min(h * .56, w * .68 * 1.32);
      final cw = ch / 1.32;
      return Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(center: const Alignment(0, -.3), radius: 1.2, colors: [Color.lerp(top.color, Colors.black, .72)!, const Color(0xFF0A0A0F)]),
        ),
        child: AnimatedBuilder(
          animation: Listenable.merge([hand, flip]),
          builder: (context, _) {
            final ht = Curves.easeInOutCubic.transform(hand.value);
            final ft = Curves.easeInOutCubic.transform(flip.value);
            final deckC = Offset(w / 2, h * .43);
            final albums = top.albums;
            final children = <Widget>[];
            final p = clamp01(drag.dx.abs() / (w * .35));

            // --- cartas do baralho (atrás -> frente)
            for (var j = math.min(3, order.length - 1); j >= 1; j--) {
              final e = math.max(0.0, j - p);
              final sc = (1 - .06 * e) * (1 - .35 * ht);
              children.add(Positioned(
                left: deckC.dx - cw / 2,
                top: deckC.dy - ch / 2 + 15 * e - ht * 40,
                width: cw,
                height: ch,
                child: Opacity(opacity: (1 - ht).clamp(0.0, 1.0), child: Transform.scale(scale: sc, child: _artistCard(kArtists[order[j]], dim: e * .22))),
              ));
            }

            // --- mão de álbuns
            final hw = math.min(w * .36, ch * .62), hh = hw * 1.32;
            final mid = (albums.length - 1) / 2;
            for (var k = 0; k < albums.length; k++) {
              final al = albums[k];
              final tk = Curves.easeOutBack.transform(ivl(hand.value, k * .12, .7 + k * .1));
              if (tk <= 0.001 && pick == null) continue;
              final tx = w / 2 + (k - mid) * hw * .78;
              final ty = h * .77 + (k - mid).abs() * hw * .1;
              final rotH = (k - mid) * .24;
              final isPick = pick == al;
              final c0 = Offset(deckC.dx, deckC.dy - ht * 40);
              var cx = lerpD(c0.dx, tx, tk), cy = lerpD(c0.dy, ty, tk);
              var cwk = lerpD(cw * .55, hw, tk), chk = lerpD(ch * .55, hh, tk);
              var rz = rotH * tk;
              var op = 1.0;
              if (pick != null) {
                if (isPick) {
                  cx = lerpD(cx, w / 2, ft);
                  cy = lerpD(cy, h * .5, ft);
                  cwk = lerpD(cwk, w * .88, ft);
                  chk = lerpD(chk, h * .76, ft);
                  rz = rz * (1 - ft);
                } else {
                  cy += ft * h * .25;
                  op = 1 - ft;
                }
              }
              final angle = isPick ? ft * math.pi : 0.0;
              final back = angle > math.pi / 2;
              children.add(Positioned(
                left: cx - cwk / 2,
                top: cy - chk / 2,
                width: cwk,
                height: chk,
                child: Opacity(
                  opacity: clamp01(op),
                  child: GestureDetector(
                    onTap: pick == null ? () => _pickAlbum(al) : null,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: persp(.001)..rotateZ(rz)..rotateY(angle),
                      child: back ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: _trackSide(al)) : _albumCard(al),
                    ),
                  ),
                ),
              ));
            }

            // --- carta do topo (arrastável)
            final topCenter = Offset.lerp(deckC, Offset(w / 2, h * .24), ht)!;
            final scTop = lerpD(1, .62, ht);
            final dragK = 1 - ht;
            children.add(Positioned(
              left: topCenter.dx - cw / 2 + drag.dx * dragK,
              top: topCenter.dy - ch / 2 + drag.dy * dragK,
              width: cw,
              height: ch,
              child: Opacity(
                opacity: (1 - ft).clamp(0.0, 1.0),
                child: GestureDetector(
                  onTap: () => hand.value > .5 ? _undeal() : _deal(),
                  onPanUpdate: hand.value > 0 || animating ? null : (d) => setState(() => drag += d.delta),
                  onPanEnd: hand.value > 0 || animating ? null : (d) => _dragEnd(d.velocity.pixelsPerSecond.dx, w),
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..rotateZ(drag.dx / w * .55 * dragK)
                      ..multiply(Matrix4.diagonal3Values(scTop, scTop, 1)),
                    child: _artistCard(top),
                  ),
                ),
              ),
            ));

            return Stack(
              children: [
                // título
                Positioned(
                  top: 12,
                  left: 14,
                  right: 14,
                  child: Row(children: [
                    if (ht > .5) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _undeal), const SizedBox(width: 10)],
                    Expanded(
                      child: Crumbs(labels: ['Baralho', if (ht > .5) top.name, if (pick != null) pick!.title]),
                    ),
                  ]),
                ),
                ...children,
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Opacity(
                    opacity: (1 - ht - ft).clamp(0.0, 1.0),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.swipe, size: 16, color: Colors.white.o(.5)),
                      const SizedBox(width: 6),
                      Flexible(child: Text('arraste a carta  ·  toque para abrir a mão', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: Colors.white.o(.5)))),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      );
    });
  }

  Widget _artistCard(Artist a, {double dim = 0}) => DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 20, offset: const Offset(0, 8))]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(fit: StackFit.expand, children: [
            ArtistArt(a, radius: 0),
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.85)]))),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(a.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(15, height: 1.1)),
                const SizedBox(height: 3),
                Text(a.genre, style: body(11.5, color: Colors.white.o(.75))),
              ]),
            ),
            Positioned(top: 12, left: 14, child: Text('${a.albums.length}', style: condensed(28))),
            if (dim > 0) ColoredBox(color: Colors.black.o(dim)),
            DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.o(.22), width: 1.5))),
          ]),
        ),
      );

  Widget _albumCard(Album al) => DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 16, offset: const Offset(0, 6))]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(fit: StackFit.expand, children: [
            AlbumArt(al, radius: 0),
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.8)]))),
            Positioned(left: 10, right: 10, bottom: 8, child: Text(al.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(12, weight: FontWeight.w700, height: 1.15))),
            DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.o(.25), width: 1.2))),
          ]),
        ),
      );

  Widget _trackSide(Album al) => Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(al.color, Colors.black, .55)!, al.dark]),
          border: Border.all(color: Colors.white.o(.25), width: 1.5),
        ),
        child: Column(children: [
          Row(children: [
            AlbumArt(al, size: 44, radius: 8),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(14)), Text('${al.year} · ${al.totalLabel}', style: body(11, color: Colors.white.o(.7)))])),
            RoundBtn(icon: Icons.close, size: 32, onTap: _undeal),
          ]),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: al.tracks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 5),
              itemBuilder: (context, i) => TrackRow(
                track: al.tracks[i],
                accent: al.palette[1],
                playing: playing == i,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                fontSize: 13,
                onTap: () => setState(() => playing = playing == i ? -1 : i),
              ),
            ),
          ),
        ]),
      );
}
