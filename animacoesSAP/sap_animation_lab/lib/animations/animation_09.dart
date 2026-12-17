import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 09 · Mapa de Painéis
/// Cada nível fica numa direção do plano: artistas no eixo X, álbuns abaixo e músicas à
/// direita de cada álbum. Uma câmera desliza entre painéis; o minimapa mostra a posição.
class Animation09 extends StatefulWidget {
  const Animation09({super.key});

  @override
  State<Animation09> createState() => _Animation09State();
}

class _Animation09State extends State<Animation09> with SingleTickerProviderStateMixin {
  late final AnimationController mv =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 800), value: 1);
  Offset from = Offset.zero, to = Offset.zero, drag = Offset.zero;
  int gx = 0, gy = 0;
  int playing = -1;
  double dragDx = 0, dragDy = 0;

  static const cols = 16; // 2 colunas por artista

  @override
  void dispose() {
    mv.dispose();
    super.dispose();
  }

  Offset get cam => Offset.lerp(from, to, Curves.easeInOutCubic.transform(mv.value))! + drag;

  (int, int)? _target(String dir) {
    final even = gx.isEven;
    switch (dir) {
      case 'right':
        if (gy == 0) {
          final nx = even ? gx + 2 : gx + 1;
          return nx < cols ? (nx, 0) : null;
        }
        return even ? (gx + 1, gy) : null;
      case 'left':
        if (gy == 0) {
          final nx = even ? gx - 2 : gx - 1;
          return nx >= 0 ? (nx, 0) : null;
        }
        return even ? null : (gx - 1, gy);
      case 'down':
        if (gy == 0 && !even) return null;
        return gy < 3 ? (gx, gy + 1) : null;
      case 'up':
        return gy > 0 ? (gx, gy - 1) : null;
    }
    return null;
  }

  void _move(String dir) {
    final t = _target(dir);
    _goTo(t);
  }

  void _goTo((int, int)? t) {
    final start = cam;
    from = start;
    drag = Offset.zero;
    if (t != null) {
      if (t.$1 != gx || t.$2 != gy) playing = -1;
      gx = t.$1;
      gy = t.$2;
    }
    to = Offset(gx.toDouble(), gy.toDouble());
    final dist = (to - start).distance;
    mv.duration = Duration(milliseconds: (450 + 280 * dist).round());
    mv.forward(from: 0);
    setState(() {});
  }

  Artist get artist => kArtists[gx ~/ 2];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final pw = w - 56;
      final ph = h - 48 - 64;
      final sx = pw + 12, sy = ph + 12;
      return Container(
        color: const Color(0xFF09090D),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => dragDx = 0,
          onHorizontalDragUpdate: (d) {
            dragDx += d.delta.dx;
            setState(() => drag = Offset((drag.dx - d.delta.dx / sx * .55).clamp(-.4, .4), drag.dy));
          },
          onHorizontalDragEnd: (_) {
            if (dragDx < -40) {
              _move('right');
            } else if (dragDx > 40) {
              _move('left');
            } else {
              _goTo(null);
            }
          },
          onVerticalDragStart: (_) => dragDy = 0,
          onVerticalDragUpdate: (d) {
            dragDy += d.delta.dy;
            setState(() => drag = Offset(drag.dx, (drag.dy - d.delta.dy / sy * .55).clamp(-.4, .4)));
          },
          onVerticalDragEnd: (_) {
            if (dragDy < -40) {
              _move('down');
            } else if (dragDy > 40) {
              _move('up');
            } else {
              _goTo(null);
            }
          },
          child: AnimatedBuilder(
            animation: mv,
            builder: (context, _) {
              final c = cam;
              final panels = <Widget>[];
              for (var x = 0; x < cols; x++) {
                for (var y = 0; y < 4; y++) {
                  if ((x - c.dx).abs() > 1.25 || (y - c.dy).abs() > 1.25) continue;
                  panels.add(Positioned(
                    key: ValueKey('p$x-$y'),
                    left: 28 + (x - c.dx) * sx,
                    top: 48 + (y - c.dy) * sy,
                    width: pw,
                    height: ph,
                    child: ClipRRect(borderRadius: BorderRadius.circular(26), child: _panel(x, y)),
                  ));
                }
              }
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  ...panels,
                  Positioned(left: 0, right: 0, top: 0, height: 46, child: const ColoredBox(color: Color(0xFF09090D))),
                  Positioned(left: 0, right: 0, bottom: 0, height: 64, child: const ColoredBox(color: Color(0xFF09090D))),
                  Positioned(top: 12, left: 16, right: 16, child: _crumbs()),
                  Positioned(left: 14, right: 14, bottom: 10, height: 48, child: _bottom(c)),
                ],
              );
            },
          ),
        ),
      );
    });
  }

  Widget _crumbs() {
    final a = artist;
    final labels = <String>['Artistas'];
    if (gx.isEven && gy == 0) {
      labels.add(a.name);
    } else if (gy == 0) {
      labels.addAll([a.name, 'Sobre']);
    } else {
      labels.addAll([a.name, a.albums[gy - 1].title]);
      if (gx.isOdd) labels.add('Faixas');
    }
    return Crumbs(labels: labels, size: 12.5);
  }

  Widget _bottom(Offset c) {
    Widget btn(IconData i, String dir) => Padding(
          padding: const EdgeInsets.only(right: 5),
          child: RoundBtn(icon: i, size: 34, onTap: _target(dir) == null ? null : () => _move(dir)),
        );
    return Row(
      children: [
        btn(Icons.arrow_back, 'left'),
        btn(Icons.arrow_upward, 'up'),
        btn(Icons.arrow_downward, 'down'),
        btn(Icons.arrow_forward, 'right'),
        const Spacer(),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTapDown: (d) {
                final cx = (d.localPosition.dx / 7).floor(), cy = (d.localPosition.dy / 7).floor();
                if (cx >= 0 && cx < cols && cy >= 0 && cy < 4 && (cx != gx || cy != gy)) _goTo((cx, cy));
              },
              child: CustomPaint(size: const Size(cols * 7.0, 4 * 7.0), painter: _MiniMap(c, gx, gy)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panel(int x, int y) {
    final a = kArtists[x ~/ 2];
    final even = x.isEven;
    if (y == 0 && even) return _artistPanel(a);
    if (y == 0) return _aboutPanel(a);
    final al = a.albums[y - 1];
    return even ? _albumPanel(al) : _tracksPanel(al);
  }

  Widget _artistPanel(Artist a) => Stack(fit: StackFit.expand, children: [
        ArtistArt(a, radius: 0),
        DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.85)]))),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(a.name, style: display(25, height: 1.1)),
            const SizedBox(height: 6),
            Text(a.tagline, style: serif(14, italic: true, color: Colors.white.o(.85))),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 6, children: [
              _hint(Icons.swap_horiz, 'artistas'),
              _hint(Icons.swap_vert, 'álbuns'),
            ]),
          ]),
        ),
        Positioned(
          right: 14,
          top: 14,
          child: GestureDetector(
            onTap: () => _goTo((gx + 1, 0)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.black.o(.45), borderRadius: BorderRadius.circular(14)),
              child: Text('Sobre', style: body(11.5, weight: FontWeight.w700)),
            ),
          ),
        ),
      ]);

  Widget _hint(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(color: Colors.white.o(.14), borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(i, size: 14), const SizedBox(width: 4), Text(t, style: body(11))]),
      );

  Widget _aboutPanel(Artist a) => Container(
        padding: const EdgeInsets.all(20),
        decoration: bgGradient([Color.lerp(a.color, Colors.black, .6)!, a.dark], from: Alignment.topLeft, to: Alignment.bottomRight),
        child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SOBRE', style: mono(11, color: a.palette[1], weight: FontWeight.w700, spacing: 2)),
          const SizedBox(height: 8),
          Text(a.name, style: display(20, height: 1.1)),
          const SizedBox(height: 14),
          for (final r in [
            ['Gênero', a.genre],
            ['Cidade', a.city],
            ['Ouvintes', '${a.listenersLabel} / mês'],
            ['Álbuns', '${a.albums.length}'],
            ['Faixas', '${a.trackCount}'],
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                SizedBox(width: 90, child: Text(r[0], style: body(12.5, color: Colors.white.o(.55)))),
                Expanded(child: Text(r[1], style: body(14, weight: FontWeight.w700))),
              ]),
            ),
          const SizedBox(height: 16),
          Text('← voltar ao artista', style: body(12, color: Colors.white.o(.6))),
        ])),
      );

  Widget _albumPanel(Album al) => Stack(fit: StackFit.expand, children: [
        AlbumArt(al, radius: 0),
        DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.88)]))),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('${al.year} · ${al.tracks.length} faixas', style: mono(11.5, color: al.palette[1], weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(al.title, style: display(24, height: 1.1)),
            Text(al.artist.name, style: body(13, color: Colors.white.o(.75))),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              _hint(Icons.swap_vert, 'outros álbuns'),
              GestureDetector(
                onTap: () => _move('right'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: al.palette[1], borderRadius: BorderRadius.circular(12)),
                  child: Text('Faixas  ›', style: body(11.5, color: Colors.black, weight: FontWeight.w700)),
                ),
              ),
            ]),
          ]),
        ),
      ]);

  Widget _tracksPanel(Album al) => Container(
        decoration: bgGradient([Color.lerp(al.color, Colors.black, .6)!, al.dark]),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(children: [
          Row(children: [
            AlbumArt(al, size: 54, radius: 10),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(14)),
                Text('${al.artist.name} · ${al.totalLabel}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.65))),
              ]),
            ),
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
                playing: playing == i && gx.isOdd && a(al) == gx ~/ 2,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                onTap: () => setState(() => playing = playing == i ? -1 : i),
              ),
            ),
          ),
        ]),
      );

  int a(Album al) => kArtists.indexOf(al.artist);
}

class _MiniMap extends CustomPainter {
  final Offset cam;
  final int gx, gy;
  _MiniMap(this.cam, this.gx, this.gy);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    for (var x = 0; x < 16; x++) {
      for (var y = 0; y < 4; y++) {
        final a = kArtists[x ~/ 2];
        final even = x.isEven;
        p.color = (y == 0 && !even ? Colors.white.o(.12) : a.color.o(y == 0 ? .95 : (even ? .55 : .3)));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * 7.0 + 1, y * 7.0 + 1, 5, 5), const Radius.circular(1.5)), p);
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cam.dx * 7 - 0.5, cam.dy * 7 - 0.5, 7, 7), const Radius.circular(2.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_MiniMap old) => true;
}

// ignore: unused_element
double _unusedMath() => math.pi;
