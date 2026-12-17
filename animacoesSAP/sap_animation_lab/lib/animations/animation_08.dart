import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 08 · Estilhaço de Interface
/// A tela atual é fotografada (toImage), quebrada em uma grade de peças que voam a partir
/// do ponto do toque; em seguida a nova tela é fotografada e remonta, peça por peça.
class Animation08 extends StatefulWidget {
  const Animation08({super.key});

  @override
  State<Animation08> createState() => _Animation08State();
}

class _Animation08State extends State<Animation08> with SingleTickerProviderStateMixin {
  final boundaryKey = GlobalKey();
  final stageKey = GlobalKey();
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  Artist? artist;
  Album? album;
  int playing = -1;
  bool overlay = false;
  bool busy = false;
  ui.Image? oldImg;
  ui.Image? newImg;
  Offset origin = Offset.zero;
  Offset lastDown = Offset.zero;
  double pr = 1;

  int get level => artist == null ? 0 : (album == null ? 1 : 2);

  @override
  void dispose() {
    c.dispose();
    oldImg?.dispose();
    newImg?.dispose();
    super.dispose();
  }

  Future<ui.Image> _capture() async {
    final b = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    return b.toImage(pixelRatio: pr);
  }

  Future<void> _go(VoidCallback change) async {
    if (busy) return;
    busy = true;
    var changed = false;
    try {
      pr = math.min(MediaQuery.of(context).devicePixelRatio, 2.0);
      final stage = stageKey.currentContext!.findRenderObject() as RenderBox;
      final o = stage.globalToLocal(lastDown);
      final old = await _capture();
      if (!mounted) return;
      setState(() {
        oldImg = old;
        newImg = null;
        origin = o;
        overlay = true;
      });
      c.value = 0;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      setState(() {
        change();
        changed = true;
      });
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      final nw = await _capture();
      if (!mounted) return;
      setState(() => newImg = nw);
      await c.forward(from: 0);
    } catch (_) {
      if (!changed && mounted) setState(change);
    } finally {
      if (mounted) {
        setState(() => overlay = false);
        oldImg?.dispose();
        newImg?.dispose();
        oldImg = null;
        newImg = null;
      }
      busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (e) => lastDown = e.position,
      child: Stack(
        key: stageKey,
        children: [
          Positioned.fill(child: ColoredBox(color: const Color(0xFF0D0D12))),
          Positioned.fill(child: RepaintBoundary(key: boundaryKey, child: _content())),
          if (overlay)
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: const Color(0xFF0D0D12),
                  child: AnimatedBuilder(
                    animation: c,
                    builder: (context, _) => CustomPaint(
                      painter: _ShatterPainter(oldImg, newImg, newImg == null ? 0 : c.value, origin, pr),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _content() {
    return ColoredBox(
      color: const Color(0xFF0D0D12),
      child: level == 0 ? _artists() : (level == 1 ? _albums() : _tracks()),
    );
  }

  Widget _header(String title, String sub, {bool back = false}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Row(children: [
          if (back) ...[
            RoundBtn(
              icon: Icons.arrow_back,
              size: 38,
              onTap: () => _go(() {
                if (album != null) {
                  album = null;
                } else {
                  artist = null;
                }
              }),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(18)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: Colors.white.o(.6))),
            ]),
          ),
        ]),
      );

  Widget _artists() {
    return Column(
      children: [
        _header('Artistas', 'Toque para quebrar a tela'),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              children: [
                for (var r = 0; r < 4; r++)
                  Expanded(
                    child: Row(
                      children: [
                        for (var k = 0; k < 2; k++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: _artistTile(kArtists[r * 2 + k]),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _artistTile(Artist a) => GestureDetector(
        onTap: () => _go(() => artist = a),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(fit: StackFit.expand, children: [
            ArtistArt(a, radius: 0),
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.8)]))),
            Positioned(left: 10, right: 10, bottom: 8, child: Text(a.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(11, height: 1.15))),
          ]),
        ),
      );

  Widget _albums() {
    final a = artist!;
    return Container(
      decoration: bgGradient([Color.lerp(a.color, Colors.black, .75)!, const Color(0xFF0D0D12)]),
      child: Column(
        children: [
          _header(a.name, a.tagline, back: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(children: [
                for (final al in a.albums)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: GestureDetector(
                        onTap: () => _go(() {
                          album = al;
                          playing = -1;
                        }),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(fit: StackFit.expand, children: [
                            AlbumArt(al, radius: 0),
                            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Colors.black.o(.75), Colors.transparent]))),
                            Positioned(
                              left: 16,
                              top: 0,
                              bottom: 0,
                              right: 80,
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(al.title, maxLines: 2, style: display(16, height: 1.1)),
                                const SizedBox(height: 4),
                                Text('${al.year} · ${al.tracks.length} faixas', style: body(12, color: Colors.white.o(.75))),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tracks() {
    final al = album!;
    return Container(
      decoration: bgGradient([Color.lerp(al.color, Colors.black, .7)!, const Color(0xFF0D0D12)]),
      child: Column(
        children: [
          _header(al.title, '${al.artist.name} · ${al.year}', back: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(builder: (context, b) {
              final s = math.min(b.maxWidth * .4, 150.0);
              return Row(children: [
                AlbumArt(al, size: s, radius: 14, shadow: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${al.tracks.length} faixas', style: display(15)),
                    Text(al.totalLabel, style: body(12.5, color: Colors.white.o(.65))),
                    const SizedBox(height: 6),
                    Text('${al.plays} mil execuções', style: mono(11, color: al.palette[1])),
                  ]),
                ),
              ]);
            }),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              itemCount: al.tracks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, i) => TrackRow(
                track: al.tracks[i],
                accent: al.palette[1],
                playing: playing == i,
                onTap: () => setState(() => playing = playing == i ? -1 : i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShatterPainter extends CustomPainter {
  final ui.Image? oldImg;
  final ui.Image? newImg;
  final double t;
  final Offset origin;
  final double pr;
  _ShatterPainter(this.oldImg, this.newImg, this.t, this.origin, this.pr);

  static const cols = 8, rows = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final tw = size.width / cols, th = size.height / rows;
    final maxD = math.sqrt(size.width * size.width + size.height * size.height);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    for (var r = 0; r < rows; r++) {
      for (var cc = 0; cc < cols; cc++) {
        final cx = (cc + .5) * tw, cy = (r + .5) * th;
        final rnd = math.Random(r * 31 + cc * 7 + 3);
        final v = Offset(cx, cy) - origin;
        final dist = (v.distance / maxD).clamp(0.0, 1.0);
        final dirv = v.distance < 1 ? Offset(rnd.nextDouble() - .5, rnd.nextDouble() - .5) : v / v.distance;
        final rotSpin = (rnd.nextDouble() - .5) * 4;
        final fly = size.longestSide * (.45 + rnd.nextDouble() * .7);
        final aEnd = .22 + dist * .26;
        final bStart = .3 + dist * .2;
        final la = ivl(t, 0, aEnd);
        final lb = ivl(t, bStart, bStart + .3 + (1 - dist) * .05);
        final src = Rect.fromLTWH(cc * tw * pr, r * th * pr, tw * pr, th * pr);
        final dst = Rect.fromCenter(center: Offset.zero, width: tw + .8, height: th + .8);
        if (lb > 0 && newImg != null) {
          final p = 1 - Curves.easeOutCubic.transform(lb);
          _draw(canvas, newImg!, src, dst, Offset(cx, cy) + Offset(-dirv.dx, -dirv.dy) * fly * p * .6, -rotSpin * p, 1 - .5 * p, 1 - p, paint);
        } else if (la < 1 && oldImg != null) {
          final p = Curves.easeIn.transform(la);
          _draw(canvas, oldImg!, src, dst, Offset(cx, cy) + dirv * fly * p, rotSpin * p, 1 - .45 * p, 1 - p * p, paint);
        }
      }
    }
  }

  void _draw(Canvas canvas, ui.Image img, Rect src, Rect dst, Offset pos, double rot, double scale, double op, Paint p) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rot);
    canvas.scale(scale);
    p.color = Colors.white.o(clamp01(op));
    canvas.drawImageRect(img, src, dst, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShatterPainter old) => true;
}
