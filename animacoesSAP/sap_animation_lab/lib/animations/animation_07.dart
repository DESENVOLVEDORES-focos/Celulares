import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 07 · Espiral do Vinil
/// Os itens percorrem o sulco em espiral de um disco. A agulha (topo) marca o item em
/// foco. Ao entrar, o disco gira e os sulcos se reorganizam com o próximo nível.
class Animation07 extends StatefulWidget {
  const Animation07({super.key});

  @override
  State<Animation07> createState() => _Animation07State();
}

class _Animation07State extends State<Animation07> with SingleTickerProviderStateMixin {
  int level = 0;
  Artist? artist;
  Album? album;
  int focus = 0;
  int playing = -1;
  int snapKey = 0;
  bool busy = false;
  final ctl = SnapController();
  late final AnimationController fx = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  int get n => level == 0 ? kArtists.length : (level == 1 ? artist!.albums.length : album!.tracks.length);

  Color get accent {
    if (level == 0) return kArtists[focus.clamp(0, n - 1)].color;
    if (level == 1) return artist!.albums[focus.clamp(0, n - 1)].color;
    return album!.palette[1];
  }

  @override
  void dispose() {
    fx.dispose();
    super.dispose();
  }

  Future<void> _swap(VoidCallback change) async {
    if (busy) return;
    busy = true;
    await fx.forward();
    if (!mounted) return;
    setState(() {
      change();
      snapKey++;
      focus = 0;
    });
    await fx.reverse();
    busy = false;
  }

  void _enter() {
    if (level == 0) {
      final a = kArtists[focus];
      _swap(() {
        artist = a;
        level = 1;
      });
    } else if (level == 1) {
      final al = artist!.albums[focus];
      _swap(() {
        album = al;
        level = 2;
        playing = -1;
      });
    } else {
      setState(() => playing = playing == focus ? -1 : focus);
    }
  }

  void _back() {
    if (level == 2) {
      _swap(() {
        level = 1;
        album = null;
      });
    } else if (level == 1) {
      _swap(() {
        level = 0;
        artist = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      const top = 54.0, infoH = 112.0;
      final avail = h - top - infoH;
      final rmax = math.min(w * .47, avail / 2);
      final cx = w / 2, cy = top + avail / 2;
      return Container(
        decoration: bgGradient([Color.lerp(accent, Colors.black, .8)!, const Color(0xFF07070A)]),
        child: Stack(
          children: [
            Positioned.fill(
              top: top,
              bottom: infoH,
              child: SnapScroll(
                key: ValueKey('sp$snapKey'),
                count: n,
                pxPerItem: rmax * .5,
                controller: ctl,
                onIndexChanged: (i) => setState(() => focus = i),
                builder: (context, pos) => AnimatedBuilder(
                  animation: fx,
                  builder: (context, _) => _record(w, rmax, cx, cy - top, pos),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Row(children: [
                if (level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _back), const SizedBox(width: 10)],
                Expanded(child: Crumbs(labels: ['Artistas', if (artist != null) artist!.name, if (album != null) album!.title])),
              ]),
            ),
            Positioned(left: 16, right: 16, bottom: 12, height: infoH - 12, child: _info()),
          ],
        ),
      );
    });
  }

  Offset _p(double u, double cx, double cy, double r0, double kappa, double rot) {
    final ang = -math.pi / 2 + u * .8 + rot;
    final r = r0 - u * kappa;
    return Offset(cx + math.cos(ang) * r, cy + math.sin(ang) * r);
  }

  Widget _record(double w, double rmax, double cx, double cy, double pos) {
    final t = Curves.easeInOut.transform(fx.value);
    final r0 = rmax * .76;
    final kappa = r0 * .105;
    final rot = t * 1.1;
    final nodeBase = rmax * .3;
    final hub = rmax * .2;
    final nodes = <Widget>[];
    final order = List<int>.generate(n, (i) => i)..sort((a, b) => (b - pos).abs().compareTo((a - pos).abs()));
    for (final i in order) {
      final u = i - pos;
      if (u < -1.1) continue;
      final c = _p(u, cx, cy, r0, kappa, rot);
      final r = r0 - u * kappa;
      var op = clamp01(1 + (u + .45) / .65) * clamp01((r - hub * 1.25) / (rmax * .12)) * (1 - t);
      op = math.min(op, 1.0);
      if (op <= .01) continue;
      final sz = nodeBase * (1 - u.abs().clamp(0.0, 4.0) * .07) * (u.abs() < .5 ? 1 + (.5 - u.abs()) * .5 : 1);
      Widget node;
      if (level == 0) {
        node = ArtistArt(kArtists[i], circle: true, shadow: true);
      } else if (level == 1) {
        node = AlbumArt(artist!.albums[i], circle: true, shadow: true);
      } else {
        final al = album!;
        node = Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [al.palette[0], al.palette[2]]),
            border: Border.all(color: Colors.white.o(.7), width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black.o(.4), blurRadius: 10)],
          ),
          child: playing == i ? PlayingBars(color: Colors.white, size: sz * .4) : Text('${i + 1}', style: display(sz * .34)),
        );
      }
      nodes.add(Positioned(
        left: c.dx - sz / 2,
        top: c.dy - sz / 2,
        width: sz,
        height: sz,
        child: Opacity(
          opacity: op,
          child: GestureDetector(
            onTap: () => u.abs() < .5 ? _enter() : ctl.animateTo(i.toDouble()),
            child: node,
          ),
        ),
      ));
    }
    return Transform.scale(
      scale: 1 + .08 * t,
      origin: Offset(cx - w / 2, 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _GroovePainter(Offset(cx, cy), rmax, r0, kappa, pos, rot, accent, n)),
          ),
          ...nodes,
          // cubo central (rótulo do disco)
          Positioned(
            left: cx - hub,
            top: cy - hub,
            width: hub * 2,
            height: hub * 2,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.o(.5), width: 2)),
                child: ClipOval(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: SizedBox.expand(
                      key: ValueKey('$level-$focus-$snapKey'),
                      child: level == 0
                          ? ArtistArt(kArtists[focus.clamp(0, n - 1)], radius: 0)
                          : (level == 1 ? AlbumArt(artist!.albums[focus.clamp(0, n - 1)], radius: 0) : AlbumArt(album!, radius: 0)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // agulha
          Positioned(
            left: cx - 7,
            top: cy - r0 - nodeBase * .75,
            child: IgnorePointer(child: Icon(Icons.arrow_drop_down, size: 28, color: accent)),
          ),
        ],
      ),
    );
  }

  Widget _info() {
    String title, sub;
    if (level == 0) {
      final a = kArtists[focus.clamp(0, n - 1)];
      title = a.name;
      sub = '${a.genre} · ${a.city}';
    } else if (level == 1) {
      final a = artist!.albums[focus.clamp(0, n - 1)];
      title = a.title;
      sub = '${a.year} · ${a.tracks.length} faixas · ${a.totalLabel}';
    } else {
      final t = album!.tracks[focus.clamp(0, n - 1)];
      title = t.title;
      sub = 'Faixa ${t.number} de ${n} · ${t.duration}';
    }
    return Row(children: [
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Column(
            key: ValueKey('$level-$focus'),
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(16, height: 1.15)),
              const SizedBox(height: 3),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: Colors.white.o(.6))),
            ],
          ),
        ),
      ),
      const SizedBox(width: 10),
      Pressable(
        onTap: _enter,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
          child: Icon(level == 2 ? (playing == focus ? Icons.pause : Icons.play_arrow_rounded) : Icons.arrow_forward, color: Colors.black),
        ),
      ),
    ]);
  }
}

class _GroovePainter extends CustomPainter {
  final Offset c;
  final double rmax, r0, kappa, pos, rot;
  final Color accent;
  final int n;
  _GroovePainter(this.c, this.rmax, this.r0, this.kappa, this.pos, this.rot, this.accent, this.n);

  @override
  void paint(Canvas canvas, Size size) {
    // disco
    canvas.drawCircle(
      c,
      rmax,
      Paint()..shader = RadialGradient(colors: [const Color(0xFF26262C), const Color(0xFF0B0B0E)]).createShader(Rect.fromCircle(center: c, radius: rmax)),
    );
    final g = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..color = Colors.white.o(.06);
    for (var r = rmax * .24; r < rmax * .98; r += rmax * .035) {
      canvas.drawCircle(c, r, g);
    }
    canvas.drawCircle(c, rmax, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = accent.o(.5));
    // reflexo que acompanha a rotação
    canvas.drawCircle(
      c,
      rmax,
      Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          transform: GradientRotation(pos * .8 + rot),
          colors: [Colors.transparent, Colors.white.o(.1), Colors.transparent, Colors.transparent, Colors.white.o(.08), Colors.transparent],
          stops: const [0, .08, .2, .5, .58, .7],
        ).createShader(Rect.fromCircle(center: c, radius: rmax)),
    );
    // sulco em espiral
    final path = Path();
    var first = true;
    for (var u = -1.4; u <= n + 1.2; u += .06) {
      final ang = -math.pi / 2 + (u - pos) * .8 + rot;
      final r = r0 - (u - pos) * kappa;
      if (r < rmax * .2 || r > rmax * .97) {
        first = true;
        continue;
      }
      final pt = Offset(c.dx + math.cos(ang) * r, c.dy + math.sin(ang) * r);
      if (first) {
        path.moveTo(pt.dx, pt.dy);
        first = false;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = accent.o(.55));
    // marca do foco
    final fc = Offset(c.dx + math.cos(-math.pi / 2 + rot) * r0, c.dy + math.sin(-math.pi / 2 + rot) * r0);
    canvas.drawCircle(
        fc,
        rmax * .22,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = accent.o(.9));
  }

  @override
  bool shouldRepaint(_GroovePainter old) => true;
}
