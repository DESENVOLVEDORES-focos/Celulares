import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 20 · Treemap com Zoom
/// Artistas (ouvintes), álbuns (execuções) e faixas (execuções) como retângulos
/// proporcionais. A câmera dá zoom no retângulo escolhido, que revela o nível seguinte.
class Animation20 extends StatefulWidget {
  const Animation20({super.key});

  @override
  State<Animation20> createState() => _Animation20State();
}

class _N {
  final String label;
  final String sub;
  final double weight;
  final Artist? artist;
  final Album? album;
  final Track? track;
  final int index;
  Rect rect = Rect.zero;
  List<_N> kids = [];
  _N? parent;
  _N(this.label, this.sub, this.weight, {this.artist, this.album, this.track, this.index = 0});
}

class _Cam {
  final double cx, cy, z;
  const _Cam(this.cx, this.cy, this.z);
}

class _Animation20State extends State<Animation20> with SingleTickerProviderStateMixin {
  late final AnimationController mv = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);
  _N? root;
  Size laidFor = Size.zero;
  _N? focus;
  _Cam from = const _Cam(0, 0, 1), to = const _Cam(0, 0, 1);
  int playing = -1;

  @override
  void dispose() {
    mv.dispose();
    super.dispose();
  }

  _N _build() {
    final r = _N('Artistas', '', 1);
    for (final a in kArtists) {
      final an = _N(a.name, a.genre, a.listeners.toDouble(), artist: a)..parent = r;
      for (final al in a.albums) {
        final aln = _N(al.title, '${al.year}', al.plays.toDouble(), artist: a, album: al)..parent = an;
        for (final t in al.tracks) {
          aln.kids.add(_N(t.title, t.duration, t.plays.toDouble(), artist: a, album: al, track: t, index: t.number - 1)..parent = aln);
        }
        an.kids.add(aln);
      }
      r.kids.add(an);
    }
    return r;
  }

  void _split(List<_N> items, Rect r) {
    if (items.isEmpty) return;
    if (items.length == 1) {
      items[0].rect = r;
      return;
    }
    final total = items.fold(0.0, (a, b) => a + b.weight);
    var acc = 0.0;
    var k = 0;
    while (k < items.length - 1 && acc + items[k].weight <= total / 2) {
      acc += items[k].weight;
      k++;
    }
    if (k == 0) {
      acc = items[0].weight;
      k = 1;
    }
    final f = acc / total;
    final first = items.sublist(0, k), second = items.sublist(k);
    if (r.width >= r.height) {
      final wl = r.width * f;
      _split(first, Rect.fromLTWH(r.left, r.top, wl, r.height));
      _split(second, Rect.fromLTWH(r.left + wl, r.top, r.width - wl, r.height));
    } else {
      final hl = r.height * f;
      _split(first, Rect.fromLTWH(r.left, r.top, r.width, hl));
      _split(second, Rect.fromLTWH(r.left, r.top + hl, r.width, r.height - hl));
    }
  }

  void _layout(_N n, double pad) {
    if (n.kids.isEmpty) return;
    final sorted = [...n.kids]..sort((a, b) => b.weight.compareTo(a.weight));
    _split(sorted, n.rect.deflate(pad));
    for (final k in n.kids) {
      _layout(k, pad * .8);
    }
  }

  void _ensure(Size s) {
    if (root != null && laidFor == s) return;
    final wasFocus = focus;
    root = _build();
    root!.rect = Rect.fromLTWH(6, 54, s.width - 12, s.height - 60);
    _layout(root!, 3.5);
    laidFor = s;
    focus = root;
    if (wasFocus != null && wasFocus.parent != null) {
      // mantém a hierarquia (aproximada) após redimensionar
      focus = root;
    }
    final cam = _camFor(root!, s);
    from = to = cam;
    mv.value = 1;
  }

  _Cam _camFor(_N n, Size s) {
    if (n.parent == null) return _Cam(s.width / 2, s.height / 2, 1);
    final z = math.min((s.width - 16) / n.rect.width, (s.height - 74) / n.rect.height);
    return _Cam(n.rect.center.dx, n.rect.center.dy - 20 / z, z);
  }

  _Cam get cam {
    final t = Curves.easeInOutCubic.transform(mv.value);
    final z = from.z * math.pow(to.z / from.z, t).toDouble();
    return _Cam(lerpD(from.cx, to.cx, t), lerpD(from.cy, to.cy, t), z);
  }

  void _focusOn(_N n, Size s) {
    from = cam;
    focus = n;
    to = _camFor(n, s);
    final dz = (math.log(to.z / from.z)).abs();
    mv.duration = Duration(milliseconds: (650 + 160 * dz).round());
    mv.forward(from: 0);
    setState(() => playing = -1);
  }

  Rect _screen(Rect r, _Cam c, Size s) => Rect.fromLTWH((r.left - c.cx) * c.z + s.width / 2, (r.top - c.cy) * c.z + s.height / 2, r.width * c.z, r.height * c.z);

  void _tap(Offset p, Size s) {
    final f = focus!;
    final c = cam;
    for (final k in f.kids) {
      if (_screen(k.rect, c, s).contains(p)) {
        if (k.track != null) {
          setState(() => playing = playing == k.index ? -1 : k.index);
        } else {
          _focusOn(k, s);
        }
        return;
      }
    }
    if (f.parent != null) _focusOn(f.parent!, s);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final s = Size(box.maxWidth, box.maxHeight);
      _ensure(s);
      final f = focus!;
      return Container(
        color: const Color(0xFF0A0A0E),
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTapUp: (d) => _tap(d.localPosition, s),
                child: AnimatedBuilder(
                  animation: mv,
                  builder: (context, _) => CustomPaint(painter: _TreePainter(root!, cam, s, f, playing)),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Row(children: [
                if (f.parent != null) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: () => _focusOn(f.parent!, s)), const SizedBox(width: 10)],
                Expanded(
                  child: Crumbs(
                    labels: [
                      'Artistas',
                      if (f.artist != null) f.artist!.name,
                      if (f.album != null) f.album!.title,
                    ],
                  ),
                ),
                Text(f.parent == null ? 'área = ouvintes' : (f.album == null ? 'área = execuções' : 'área = plays'), style: mono(9.5, color: Colors.white.o(.45))),
              ]),
            ),
          ],
        ),
      );
    });
  }
}

class _TreePainter extends CustomPainter {
  final _N root;
  final _Cam cam;
  final Size size0;
  final _N focus;
  final int playing;
  _TreePainter(this.root, this.cam, this.size0, this.focus, this.playing);

  Rect _screen(Rect r) => Rect.fromLTWH((r.left - cam.cx) * cam.z + size0.width / 2, (r.top - cam.cy) * cam.z + size0.height / 2, r.width * cam.z, r.height * cam.z);

  @override
  void paint(Canvas canvas, Size size) {
    for (final a in root.kids) {
      _draw(canvas, a, 0, 1);
    }
  }

  void _draw(Canvas canvas, _N n, int depth, double alpha) {
    final sr = _screen(n.rect);
    final view = Offset.zero & size0;
    if (!sr.overlaps(view.inflate(10)) || sr.width < 2 || sr.height < 2 || alpha <= .01) return;
    final rr = RRect.fromRectAndRadius(sr.deflate(.8), Radius.circular(math.min(14.0, math.min(sr.width, sr.height) * .12)));
    final needLayer = alpha < .99;
    if (needLayer) canvas.saveLayer(sr.inflate(2), Paint()..color = Colors.white.o(alpha));
    canvas.save();
    canvas.clipRRect(rr);
    if (n.track != null) {
      final al = n.album!;
      final on = playing == n.index;
      canvas.drawRect(
          sr,
          Paint()
            ..shader = LinearGradient(colors: [Color.lerp(al.palette[0], al.palette[2], n.index / math.max(1, al.tracks.length)) !, al.palette[2]])
                .createShader(sr));
      if (on) canvas.drawRect(sr, Paint()..color = Colors.white.o(.28));
    } else {
      canvas.translate(sr.left, sr.top);
      final painter = n.album != null
          ? CoverPainter(style: n.album!.style, palette: n.album!.palette, seed: n.album!.seed)
          : ArtistPainter(n.artist!);
      painter.paint(canvas, sr.size);
      canvas.drawRect(Offset.zero & sr.size, Paint()..color = Colors.black.o(depth == 0 ? .28 : .18));
      canvas.translate(-sr.left, -sr.top);
    }
    canvas.restore();
    if (n.track != null && playing == n.index) {
      canvas.drawRRect(rr, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white);
    }

    // filhos (aparecem conforme o retângulo cresce)
    if (n.kids.isNotEmpty) {
      final fade = ivl(math.min(sr.width, sr.height), 95, 190);
      if (fade > 0) {
        canvas.save();
        canvas.clipRRect(rr);
        for (final k in n.kids) {
          _draw(canvas, k, depth + 1, fade);
        }
        canvas.restore();
      }
    }
    // rótulo
    final minSide = math.min(sr.width, sr.height);
    if (sr.width > 54 && sr.height > 24) {
      final childFade = n.kids.isEmpty ? 0.0 : ivl(minSide, 95, 190);
      final big = n.track == null;
      final fs = (big ? (depth == 0 ? 13.0 : 11.5) : 10.5) + (minSide > 240 && big ? 3 : 0);
      final tp = TextPainter(
        text: TextSpan(children: [
          TextSpan(text: n.track != null ? '${n.index + 1}  ' : '', style: mono(fs - 1, color: Colors.white.o(.7))),
          TextSpan(text: n.label, style: (big ? display(fs, height: 1.1) : body(fs, weight: FontWeight.w700))),
        ]),
        maxLines: 2,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(10, sr.width - 16));
      final lw = tp.width + 12, lh = tp.height + 8;
      final lr = RRect.fromRectAndRadius(Rect.fromLTWH(sr.left + 5, sr.top + 5, lw, lh), const Radius.circular(8));
      if (big) canvas.drawRRect(lr, Paint()..color = Colors.black.o(.5 * (1 - childFade * .4) * alpha.clamp(0, 1)));
      tp.paint(canvas, Offset(sr.left + 11, sr.top + 9));
      if (!big && sr.height > 44) {
        final st = TextPainter(text: TextSpan(text: n.sub, style: mono(9.5, color: Colors.white.o(.75))), textDirection: TextDirection.ltr)..layout(maxWidth: sr.width - 16);
        st.paint(canvas, Offset(sr.left + 11, sr.top + 9 + tp.height + 2));
      }
    }
    if (needLayer) canvas.restore();
  }

  @override
  bool shouldRepaint(_TreePainter old) => true;
}
