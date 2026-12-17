import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 19 · Favo Hexagonal
/// Colmeia de hexágonos. Ao tocar numa célula, uma onda de giros 3D se propaga a partir
/// dela: cada hexágono vira e revela o próximo nível com atraso proporcional à distância.
class Animation19 extends StatefulWidget {
  const Animation19({super.key});

  @override
  State<Animation19> createState() => _Animation19State();
}

class _St {
  final int level;
  final Artist? artist;
  final Album? album;
  const _St(this.level, this.artist, this.album);
}

class _Animation19State extends State<Animation19> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  _St from = const _St(0, null, null);
  _St to = const _St(0, null, null);
  int origin = 8;
  int sel = -1;

  static const rowsN = [3, 4, 3, 4, 3, 4, 3];
  static const artistCells = [4, 5, 7, 8, 9, 11, 12, 13];
  static const albumCells = [4, 9, 11];
  static const trackCells = [4, 5, 7, 9, 11, 12, 6];
  static const centerCell = 8;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  _St get cur => to;

  Future<void> _go(_St next, int o) async {
    if (c.isAnimating) return;
    setState(() {
      from = to;
      to = next;
      origin = o;
      sel = -1;
    });
    await c.forward(from: 0);
    if (mounted) setState(() => from = to);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      const top = 54.0, bottom = 78.0;
      final s = math.min((w - 16) / (4 * math.sqrt(3)), (h - top - bottom) / 11);
      final hw = math.sqrt(3) * s, hh = 2 * s;
      final gridH = 11 * s;
      final y0 = top + (h - top - bottom - gridH) / 2;
      final centers = <Offset>[];
      for (var r = 0; r < rowsN.length; r++) {
        final n = rowsN[r];
        final sx = (w - n * hw) / 2 + hw / 2;
        for (var k = 0; k < n; k++) {
          centers.add(Offset(sx + k * hw, y0 + s + r * 1.5 * s));
        }
      }
      var maxD = 1.0;
      for (final p in centers) {
        maxD = math.max(maxD, (p - centers[origin]).distance);
      }
      final state = cur;
      return Container(
        decoration: bgGradient([Color.lerp(state.artist?.color ?? const Color(0xFFFFBE0B), Colors.black, .82)!, const Color(0xFF08080B)]),
        child: Stack(
          children: [
            Positioned(
              top: 12,
              left: 14,
              right: 14,
              child: Row(children: [
                if (state.level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: () => _goBack(centers)), const SizedBox(width: 10)],
                Expanded(child: Crumbs(labels: ['Colmeia', if (state.artist != null) state.artist!.name, if (state.album != null) state.album!.title])),
              ]),
            ),
            AnimatedBuilder(
              animation: c,
              builder: (context, _) => Stack(
                children: [
                  for (var i = 0; i < centers.length; i++) _cell(i, centers[i], hw, hh, s, (centers[i] - centers[origin]).distance / maxD),
                ],
              ),
            ),
            Positioned(left: 16, right: 16, bottom: 14, height: 56, child: _caption(state)),
          ],
        ),
      );
    });
  }

  void _goBack(List<Offset> centers) {
    if (to.level == 2) {
      _go(_St(1, to.artist, null), centerCell);
    } else if (to.level == 1) {
      _go(const _St(0, null, null), centerCell);
    }
  }

  Widget _caption(_St st) {
    String a, b;
    if (st.level == 0) {
      a = 'Toque num hexágono';
      b = 'A onda de giros nasce na célula tocada';
    } else if (st.level == 1) {
      a = st.artist!.name;
      b = 'Escolha um álbum · toque no centro para voltar';
    } else if (sel >= 0) {
      a = st.album!.tracks[sel].title;
      b = 'Faixa ${sel + 1} · ${st.album!.tracks[sel].duration}';
    } else {
      a = st.album!.title;
      b = 'Toque numa faixa · centro volta aos álbuns';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.o(.07), borderRadius: BorderRadius.circular(16)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(a, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(14)),
        Text(b, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.6))),
      ]),
    );
  }

  /// Conteúdo de uma célula (idx) para um estado.
  Widget _content(_St st, int idx, double s) {
    final hex = s * 1.7;
    Widget deco() => Stack(fit: StackFit.expand, children: [
          AlbumArt(kAlbums[(idx * 5 + 3) % kAlbums.length], radius: 0),
          ColoredBox(color: const Color(0xFF08080B).o(.82)),
        ]);
    if (st.level == 0) {
      final k = artistCells.indexOf(idx);
      if (k < 0) return deco();
      final a = kArtists[k];
      return _label(ArtistArt(a, radius: 0), a.name, hex);
    }
    if (st.level == 1) {
      if (idx == centerCell) return _label(ArtistArt(st.artist!, radius: 0), 'voltar', hex, icon: Icons.undo);
      final k = albumCells.indexOf(idx);
      if (k < 0) return deco();
      final al = st.artist!.albums[k];
      return _label(AlbumArt(al, radius: 0), al.title, hex);
    }
    if (idx == centerCell) return _label(AlbumArt(st.album!, radius: 0), 'voltar', hex, icon: Icons.undo);
    final k = trackCells.indexOf(idx);
    if (k < 0 || k >= st.album!.tracks.length) return deco();
    final al = st.album!;
    final on = sel == k;
    return Container(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: on ? [Colors.white, al.palette[1]] : [al.palette[0], al.palette[2]])),
      alignment: Alignment.center,
      child: on
          ? PlayingBars(color: Colors.black, size: s * .6)
          : Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${k + 1}', style: display(s * .5)),
              Text(al.tracks[k].duration, style: mono(s * .2, color: Colors.white.o(.85))),
            ]),
    );
  }

  Widget _label(Widget art, String text, double hex, {IconData? icon}) => Stack(fit: StackFit.expand, children: [
        art,
        DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.82)]))),
        Align(
          alignment: const Alignment(0, .62),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: icon != null
                ? Icon(icon, size: hex * .3)
                : Text(text, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(math.max(8.0, hex * .145), weight: FontWeight.w700, height: 1.05)),
          ),
        ),
      ]);

  Widget _cell(int idx, Offset ctr, double hw, double hh, double s, double dist) {
    final delay = dist * .5;
    final p = Curves.easeInOutCubic.transform(ivl(c.value, delay, delay + .5));
    final animating = c.isAnimating || (c.value > 0 && c.value < 1);
    final angle = animating ? p * math.pi : 0.0;
    final back = angle > math.pi / 2;
    final st = animating && !back ? from : to;
    final content = ClipPath(clipper: const _HexClipper(), child: SizedBox(width: hw, height: hh, child: _content(st, idx, s)));
    final lift = math.sin(p * math.pi) * 10;
    return Positioned(
      left: ctr.dx - hw / 2,
      top: ctr.dy - hh / 2,
      width: hw,
      height: hh,
      child: Transform(
        alignment: Alignment.center,
        transform: persp(.0012)..multiply(tr3(0, 0, lift))..rotateY(angle),
        child: Transform.scale(
          scale: .955,
          child: GestureDetector(
            onTap: () => _tap(idx),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(back ? math.pi : 0),
              child: Stack(fit: StackFit.expand, children: [
                content,
                IgnorePointer(child: CustomPaint(painter: _HexBorder(Colors.white.o(.28)))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _tap(int idx) {
    final st = to;
    if (c.isAnimating) return;
    if (st.level == 0) {
      final k = artistCells.indexOf(idx);
      if (k >= 0) _go(_St(1, kArtists[k], null), idx);
    } else if (st.level == 1) {
      if (idx == centerCell) {
        _go(const _St(0, null, null), idx);
        return;
      }
      final k = albumCells.indexOf(idx);
      if (k >= 0) _go(_St(2, st.artist, st.artist!.albums[k]), idx);
    } else {
      if (idx == centerCell) {
        _go(_St(1, st.artist, null), idx);
        return;
      }
      final k = trackCells.indexOf(idx);
      if (k >= 0 && k < st.album!.tracks.length) setState(() => sel = sel == k ? -1 : k);
    }
  }
}

class _HexClipper extends CustomClipper<Path> {
  const _HexClipper();
  @override
  Path getClip(Size size) => hexPath(size);
  @override
  bool shouldReclip(_HexClipper old) => false;
}

Path hexPath(Size s) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(w / 2, 0)
    ..lineTo(w, h * .25)
    ..lineTo(w, h * .75)
    ..lineTo(w / 2, h)
    ..lineTo(0, h * .75)
    ..lineTo(0, h * .25)
    ..close();
}

class _HexBorder extends CustomPainter {
  final Color color;
  _HexBorder(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
        hexPath(size),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = color);
  }

  @override
  bool shouldRepaint(_HexBorder old) => false;
}
