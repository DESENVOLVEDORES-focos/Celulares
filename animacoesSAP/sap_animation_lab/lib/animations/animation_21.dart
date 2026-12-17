import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 21 · Bolhas Físicas
/// Pequena simulação de física (gravidade, colisão entre corpos e paredes). Estoure uma
/// bolha e seus filhos explodem dela. Qualquer bolha pode ser arremessada com o dedo.
class Animation21 extends StatefulWidget {
  const Animation21({super.key});

  @override
  State<Animation21> createState() => _Animation21State();
}

class _Body {
  double x, y, vx = 0, vy = 0, r;
  double dying = 0; // 0 = vivo; >0 = animação de estouro
  double born = 0;
  final int idx;
  _Body(this.x, this.y, this.r, this.idx);
}

class _Animation21State extends State<Animation21> with SingleTickerProviderStateMixin {
  late final Ticker ticker;
  Duration last = Duration.zero;
  double t = 0;
  final rnd = math.Random(5);
  List<_Body> bodies = [];
  Artist? artist;
  Album? album;
  int level = 0;
  int selected = -1;
  bool gravity = true;
  _Body? dragged;
  Size size = Size.zero;
  bool started = false;

  static const topPad = 52.0, bottomPad = 64.0;

  @override
  void initState() {
    super.initState();
    ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  double _radius(int level, int i, double m) {
    if (level == 0) return m * (.095 + .018 * (kArtists[i].listeners / 3600));
    if (level == 1) return m * .17;
    return m * .1;
  }

  int get _count => level == 0 ? kArtists.length : (level == 1 ? artist!.albums.length : album!.tracks.length);

  void _spawn(Offset from, {bool rain = false}) {
    final m = math.min(size.width, size.height);
    final n = _count;
    final list = <_Body>[];
    for (var i = 0; i < n; i++) {
      final r = _radius(level, i, m);
      final b = _Body(rain ? r + rnd.nextDouble() * (size.width - 2 * r) : from.dx + (rnd.nextDouble() - .5) * 10, rain ? topPad - r - i * 40 : from.dy + (rnd.nextDouble() - .5) * 10, r, i);
      final a = rnd.nextDouble() * math.pi * 2;
      final sp = rain ? 0.0 : 260 + rnd.nextDouble() * 280;
      b.vx = math.cos(a) * sp;
      b.vy = math.sin(a) * sp - (rain ? 0 : 120);
      b.born = t;
      list.add(b);
    }
    bodies = [...bodies.where((b) => b.dying > 0), ...list];
  }

  void _tick(Duration e) {
    final dt = ((e - last).inMicroseconds / 1e6).clamp(0.0, 1 / 30);
    last = e;
    t += dt;
    if (size == Size.zero) return;
    if (!started) {
      started = true;
      level = 0;
      _spawn(Offset.zero, rain: true);
    }
    final floor = size.height - bottomPad;
    const g = 900.0;
    for (final b in bodies) {
      if (b.dying > 0) {
        b.dying += dt;
        continue;
      }
      if (b == dragged) continue;
      if (gravity) b.vy += g * dt;
      final drag = gravity ? .15 : .03;
      b.vx *= 1 - drag * dt;
      b.vy *= 1 - drag * dt;
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      if (b.x - b.r < 0) {
        b.x = b.r;
        b.vx = b.vx.abs() * .85;
      } else if (b.x + b.r > size.width) {
        b.x = size.width - b.r;
        b.vx = -b.vx.abs() * .85;
      }
      if (b.y - b.r < topPad) {
        b.y = topPad + b.r;
        b.vy = b.vy.abs() * .85;
      } else if (b.y + b.r > floor) {
        b.y = floor - b.r;
        b.vy = -b.vy.abs() * (gravity ? .72 : .9);
        b.vx *= gravity ? .985 : 1;
        if (gravity && b.vy.abs() < 25) b.vy = 0;
      }
    }
    // colisões
    final live = bodies.where((b) => b.dying == 0).toList();
    for (var i = 0; i < live.length; i++) {
      for (var j = i + 1; j < live.length; j++) {
        final a = live[i], b = live[j];
        final dx = b.x - a.x, dy = b.y - a.y;
        final d = math.sqrt(dx * dx + dy * dy);
        final minD = a.r + b.r;
        if (d >= minD || d < .001) continue;
        final nx = dx / d, ny = dy / d;
        final ma = a.r * a.r, mb = b.r * b.r;
        final ov = minD - d;
        final aMov = a != dragged, bMov = b != dragged;
        if (aMov && bMov) {
          a.x -= nx * ov * mb / (ma + mb);
          a.y -= ny * ov * mb / (ma + mb);
          b.x += nx * ov * ma / (ma + mb);
          b.y += ny * ov * ma / (ma + mb);
        } else if (aMov) {
          a.x -= nx * ov;
          a.y -= ny * ov;
        } else if (bMov) {
          b.x += nx * ov;
          b.y += ny * ov;
        }
        final vn = (a.vx - b.vx) * nx + (a.vy - b.vy) * ny;
        if (vn > 0) {
          final j2 = -(1 + .82) * vn / (1 / ma + 1 / mb);
          a.vx += j2 * nx / ma;
          a.vy += j2 * ny / ma;
          b.vx -= j2 * nx / mb;
          b.vy -= j2 * ny / mb;
        }
      }
    }
    bodies.removeWhere((b) => b.dying > .35);
    setState(() {});
  }

  void _pop(_Body b) {
    if (b.dying > 0) return;
    if (level == 2) {
      setState(() => selected = selected == b.idx ? -1 : b.idx);
      return;
    }
    final c = Offset(b.x, b.y);
    setState(() {
      for (final o in bodies) {
        o.dying = o.dying == 0 ? 1e-6 : o.dying;
      }
      if (level == 0) {
        artist = kArtists[b.idx];
        level = 1;
      } else {
        album = artist!.albums[b.idx];
        level = 2;
        selected = -1;
      }
      _spawn(c);
    });
  }

  void _back() {
    if (level == 0) return;
    setState(() {
      for (final o in bodies) {
        o.dying = o.dying == 0 ? 1e-6 : o.dying;
      }
      if (level == 2) {
        level = 1;
        album = null;
      } else {
        level = 0;
        artist = null;
      }
      selected = -1;
      _spawn(Offset(size.width / 2, size.height / 2), rain: true);
    });
  }

  void _shake() {
    for (final b in bodies) {
      b.vx += (rnd.nextDouble() - .5) * 900;
      b.vy -= 500 + rnd.nextDouble() * 600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      size = Size(box.maxWidth, box.maxHeight);
      final floor = size.height - bottomPad;
      return Container(
        decoration: bgGradient([const Color(0xFF0C1B2E), const Color(0xFF05070D)]),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(left: 0, right: 0, top: floor, height: 2, child: ColoredBox(color: Colors.white.o(.2))),
            for (final b in bodies) _bubble(b),
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Row(children: [
                if (level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _back), const SizedBox(width: 10)],
                Expanded(child: Crumbs(labels: ['Artistas', if (artist != null) artist!.name, if (album != null) album!.title])),
              ]),
            ),
            Positioned(left: 14, right: 14, bottom: 10, height: 46, child: _bar()),
          ],
        ),
      );
    });
  }

  Widget _bar() {
    String msg;
    if (level == 2 && selected >= 0) {
      msg = '${selected + 1}. ${album!.tracks[selected].title}';
    } else if (level == 0) {
      msg = 'Arremesse ou toque numa bolha';
    } else if (level == 1) {
      msg = 'Toque no álbum para estourá-lo';
    } else {
      msg = 'Toque numa faixa para destacá-la';
    }
    return Row(children: [
      RoundBtn(icon: gravity ? Icons.south : Icons.blur_on, size: 40, onTap: () => setState(() => gravity = !gravity), bg: gravity ? Colors.white.o(.85) : null, color: gravity ? Colors.black : Colors.white),
      const SizedBox(width: 8),
      RoundBtn(icon: Icons.vibration, size: 40, onTap: _shake),
      const SizedBox(width: 12),
      Expanded(child: Text(msg, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(12.5, color: Colors.white.o(.7), weight: FontWeight.w500))),
    ]);
  }

  Widget _bubble(_Body b) {
    final age = t - b.born;
    final appear = Curves.easeOutBack.transform(clamp01(age / .45));
    final pop = b.dying > 0 ? clamp01(b.dying / .35) : 0.0;
    final sc = b.dying > 0 ? (1 + .35 * pop) : appear;
    final op = b.dying > 0 ? 1 - pop : 1.0;
    Widget art;
    String? label;
    if (level == 0 || (b.dying > 0 && album == null && artist == null)) {
      final a = kArtists[b.idx.clamp(0, kArtists.length - 1)];
      art = ArtistArt(a, circle: true, shadow: true);
      label = a.name.split(' ').first;
    } else if (level == 1 || album == null) {
      final al = (artist ?? kArtists[0]).albums[b.idx.clamp(0, (artist ?? kArtists[0]).albums.length - 1)];
      art = AlbumArt(al, circle: true, shadow: true);
      label = al.title;
    } else {
      final al = album!;
      final i = b.idx.clamp(0, al.tracks.length - 1);
      final on = selected == i;
      art = Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(center: const Alignment(-.4, -.4), colors: [Color.lerp(al.palette[1], Colors.white, on ? .8 : .35)!, al.palette[0], al.palette[2]]),
          border: Border.all(color: on ? Colors.white : Colors.white.o(.3), width: on ? 3 : 1),
          boxShadow: [BoxShadow(color: Colors.black.o(.4), blurRadius: 12)],
        ),
        child: on ? PlayingBars(color: Colors.black, size: b.r * .7) : Text('${i + 1}', style: display(b.r * .7, color: Colors.white)),
      );
    }
    return Positioned(
      left: b.x - b.r,
      top: b.y - b.r,
      width: b.r * 2,
      height: b.r * 2,
      child: Opacity(
        opacity: clamp01(op),
        child: Transform.scale(
          scale: sc,
          child: GestureDetector(
            onTap: () => _pop(b),
            onPanStart: (_) {
              dragged = b;
              b.vx = 0;
              b.vy = 0;
            },
            onPanUpdate: (d) {
              b.x += d.delta.dx;
              b.y += d.delta.dy;
            },
            onPanEnd: (d) {
              b.vx = d.velocity.pixelsPerSecond.dx.clamp(-1800.0, 1800.0);
              b.vy = d.velocity.pixelsPerSecond.dy.clamp(-1800.0, 1800.0);
              dragged = null;
            },
            onPanCancel: () => dragged = null,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: art),
              if (label != null && b.r > 26)
                Positioned(
                  bottom: b.r * .14,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: b.r * 1.7),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(color: Colors.black.o(.55), borderRadius: BorderRadius.circular(8)),
                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(math.max(8.5, b.r * .2), weight: FontWeight.w700)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
