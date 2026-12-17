import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 12 · Caixote de LPs
/// Discos em perspectiva dentro de um caixote: arraste para folhear. O disco escolhido é
/// puxado para fora; nos álbuns ele se desdobra (flip 3D) e mostra o tracklist no verso.
class Animation12 extends StatefulWidget {
  const Animation12({super.key});

  @override
  State<Animation12> createState() => _Animation12State();
}

class _Animation12State extends State<Animation12> with TickerProviderStateMixin {
  int level = 0;
  Artist? artist;
  Album? opened;
  int focus = 0;
  int snapKey = 0;
  int playing = -1;
  bool busy = false;
  final ctl = SnapController();
  late final AnimationController outC = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final AnimationController inC = AnimationController(vsync: this, duration: const Duration(milliseconds: 650), value: 1);
  late final AnimationController flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  int get n => level == 0 ? kArtists.length : artist!.albums.length;

  Color get accent => level == 0 ? kArtists[focus.clamp(0, n - 1)].color : artist!.albums[focus.clamp(0, n - 1)].color;

  @override
  void dispose() {
    outC.dispose();
    inC.dispose();
    flip.dispose();
    super.dispose();
  }

  Future<void> _pull() async {
    if (busy) return;
    busy = true;
    if (level == 0) {
      final a = kArtists[focus];
      await outC.forward(from: 0);
      if (!mounted) return;
      setState(() {
        artist = a;
        level = 1;
        snapKey++;
        focus = 0;
      });
      outC.value = 0;
      await inC.forward(from: 0);
    } else {
      final al = artist!.albums[focus];
      setState(() {
        opened = al;
        playing = -1;
      });
      outC.forward(from: 0);
      await flip.forward(from: 0);
    }
    busy = false;
  }

  Future<void> _putBack() async {
    if (busy) return;
    busy = true;
    if (opened != null) {
      await flip.reverse();
      if (!mounted) return;
      setState(() => opened = null);
      await outC.reverse();
    } else if (level == 1) {
      await outC.forward(from: 0);
      if (!mounted) return;
      setState(() {
        level = 0;
        artist = null;
        snapKey++;
        focus = 0;
      });
      outC.value = 0;
      await inC.forward(from: 0);
    }
    busy = false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final s = math.min(w * .64, h * .38);
      final cy = h * .34;
      final boardTop = cy + s * .42;
      return Container(
        decoration: bgGradient([Color.lerp(accent, Colors.black, .78)!, const Color(0xFF08080B)]),
        child: Stack(
          children: [
            Positioned.fill(
              child: SnapScroll(
                key: ValueKey('crate$snapKey'),
                count: n,
                axis: Axis.vertical,
                reverse: true,
                pxPerItem: s * .32,
                controller: ctl,
                onIndexChanged: (i) => setState(() => focus = i),
                builder: (context, pos) => AnimatedBuilder(
                  animation: Listenable.merge([outC, inC]),
                  builder: (context, _) => _crate(w, h, s, cy, boardTop, pos),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Row(children: [
                if (level > 0 && opened == null) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _putBack), const SizedBox(width: 10)],
                Expanded(child: Crumbs(labels: ['Caixote', if (artist != null) artist!.name, if (opened != null) opened!.title])),
              ]),
            ),
            if (opened != null) _opened(w, h, s, cy),
          ],
        ),
      );
    });
  }

  Widget _crate(double w, double h, double s, double cy, double boardTop, double pos) {
    final out = Curves.easeIn.transform(outC.value);
    final inn = Curves.easeOutCubic.transform(inC.value);
    final slide = out * h * .5 + (1 - inn) * h * .55;
    final fade = (1 - out) * inn;
    final items = <Widget>[];
    for (var i = n - 1; i >= 0; i--) {
      final d = i - pos;
      if (d < -1.05 || d > 5.2) continue;
      final isFocus = d.abs() < .5;
      double ty = 0, rot = 0, sc = 1, op = 1, dark = 0;
      if (d >= 0) {
        ty = -d * s * .105;
        sc = math.pow(.93, d).toDouble();
        dark = clamp01(d * .22);
      } else {
        final k = -d;
        rot = -k * 1.2;
        ty = k * s * .18;
        op = 1 - ivl(k, .5, 1.02);
      }
      if (isFocus) ty -= out * s * .6;
      final art = level == 0 ? ArtistArt(kArtists[i], radius: 6) : AlbumArt(artist!.albums[i], radius: 6);
      items.add(Positioned(
        left: (w - s) / 2,
        top: cy - s / 2 + ty,
        width: s,
        height: s,
        child: Opacity(
          opacity: clamp01(op * (isFocus ? (1 - out * (opened != null ? .95 : .2)) * inn : fade)),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: persp(.0011)..rotateX(rot)..multiply(Matrix4.diagonal3Values(sc, sc, 1)),
            child: GestureDetector(
              onTap: () => isFocus ? _pull() : ctl.animateTo(i.toDouble()),
              child: Stack(fit: StackFit.expand, children: [
                DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 14)]),
                  child: art,
                ),
                IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Colors.black.o(dark * .7)))),
              ]),
            ),
          ),
        ),
      ));
    }
    final lbl = level == 0 ? kArtists[focus.clamp(0, n - 1)] : null;
    final alb = level == 1 ? artist!.albums[focus.clamp(0, n - 1)] : null;
    return Stack(
      children: [
        ...items,
        // tábua frontal do caixote
        Positioned(
          left: 0,
          right: 0,
          top: boardTop + slide * .25,
          bottom: -slide * .25 - 4,
          child: Opacity(
            opacity: clamp01(inn * (1 - out * .3)),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3B2618), Color(0xFF1B0F0A)]),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(top: BorderSide(color: Colors.white.o(.22), width: 2)),
                boxShadow: [BoxShadow(color: Colors.black.o(.6), blurRadius: 24, offset: const Offset(0, -6))],
              ),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: Row(children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Column(
                      key: ValueKey('$level-$focus'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lbl?.name ?? alb!.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(16)),
                        const SizedBox(height: 3),
                        Text(lbl != null ? '${lbl.genre} · ${lbl.albums.length} álbuns' : '${alb!.year} · ${alb.tracks.length} faixas',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: Colors.white.o(.65))),
                        const SizedBox(height: 3),
                        Text('${focus + 1} / $n  ·  arraste para folhear', style: mono(10, color: Colors.white.o(.45))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Pressable(
                  onTap: _pull,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(24)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.north, size: 15, color: Colors.black),
                      const SizedBox(width: 4),
                      Text('Puxar', style: body(12.5, color: Colors.black, weight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _opened(double w, double h, double s, double cy) {
    final al = opened!;
    return AnimatedBuilder(
      animation: flip,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(flip.value);
        final cw = lerpD(s, w * .9, t);
        final ch = lerpD(s, h * .78, t);
        final top = lerpD(cy - s / 2 - s * .5 * (1 - t), 52, t);
        final ang = t * math.pi;
        final back = ang > math.pi / 2;
        return Positioned(
          left: (w - cw) / 2,
          top: top,
          width: cw,
          height: ch,
          child: Transform(
            alignment: Alignment.center,
            transform: persp(.0009)..rotateY(ang),
            child: back
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: _backFace(al),
                  )
                : Stack(fit: StackFit.expand, children: [
                    DecoratedBox(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.o(.6), blurRadius: 28)]),
                      child: AlbumArt(al, radius: 8),
                    ),
                  ]),
          ),
        );
      },
    );
  }

  Widget _backFace(Album al) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [const Color(0xFFF2E8D5), Color.lerp(const Color(0xFFF2E8D5), al.palette[1], .35)!]),
        boxShadow: [BoxShadow(color: Colors.black.o(.6), blurRadius: 28)],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            AlbumArt(al, size: 46, radius: 6),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(al.title.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: condensed(26, color: const Color(0xFF1B1209), spacing: 1)),
                Text('${al.artist.name} · ${al.year}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: const Color(0xFF1B1209).o(.7))),
              ]),
            ),
            GestureDetector(
              onTap: _putBack,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF1B1209), borderRadius: BorderRadius.circular(12)),
                child: Text('Guardar', style: body(11.5, weight: FontWeight.w700)),
              ),
            ),
          ]),
          const Divider(color: Color(0x331B1209), height: 18),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: al.tracks.length,
              itemBuilder: (context, i) {
                final t = al.tracks[i];
                final p = playing == i;
                return GestureDetector(
                  onTap: () => setState(() => playing = p ? -1 : i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                    decoration: BoxDecoration(
                      color: p ? const Color(0xFF1B1209) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: const Border(bottom: BorderSide(color: Color(0x1F1B1209))),
                    ),
                    child: Row(children: [
                      SizedBox(width: 26, child: p ? PlayingBars(color: Colors.white, size: 13) : Text('${t.number}.', style: serif(14, color: const Color(0xFF1B1209).o(.6)))),
                      Expanded(child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: serif(14.5, color: p ? Colors.white : const Color(0xFF1B1209)))),
                      Text(t.duration, style: mono(11, color: p ? Colors.white70 : const Color(0xFF1B1209).o(.6))),
                    ]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
