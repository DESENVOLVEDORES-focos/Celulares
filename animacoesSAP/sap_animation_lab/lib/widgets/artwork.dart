import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import 'common.dart';

/// Pinta capas de álbum proceduralmente (sem imagens externas).
/// [phase] (0..1, em loop) anima suavemente alguns estilos.
class CoverPainter extends CustomPainter {
  final CoverStyle style;
  final List<Color> palette;
  final int seed;
  final double phase;

  const CoverPainter({
    required this.style,
    required this.palette,
    this.seed = 1,
    this.phase = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w <= 0 || h <= 0) return;
    final rect = Offset.zero & size;
    final c0 = palette[0], c1 = palette[1], c2 = palette[2];
    final rnd = math.Random(seed);
    final p = Paint()..isAntiAlias = true;
    final ph = phase * math.pi * 2;
    canvas.save();
    canvas.clipRect(rect);

    switch (style) {
      case CoverStyle.sunset:
        p.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c2, Color.lerp(c2, c0, .55)!, c0, c1],
          stops: const [0, .42, .72, 1],
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        _sun(canvas, Offset(w * .5, h * (.52 + .015 * math.sin(ph))), w * .27, c1, c0);
        p.color = c2.o(.92);
        canvas.drawRect(Rect.fromLTWH(0, h * .82, w, h * .18), p);
        p.color = c1.o(.35);
        for (var i = 0; i < 4; i++) {
          canvas.drawRect(
              Rect.fromLTWH(w * (.1 + i * .05), h * (.86 + i * .03), w * (.8 - i * .1), h * .006), p);
        }
        break;

      case CoverStyle.grid:
        p.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c2, Color.lerp(c2, c0, .4)!],
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        for (var i = 0; i < 24; i++) {
          p.color = Colors.white.o(.25 + .5 * rnd.nextDouble());
          canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * .5), w * .004 + 1, p);
        }
        final hz = h * .58;
        _sun(canvas, Offset(w * .5, hz - w * .16), w * .22, c1, c0);
        p.color = c2;
        canvas.drawRect(Rect.fromLTWH(0, hz, w, h - hz), p);
        final lp = Paint()
          ..color = c0.o(.9)
          ..strokeWidth = math.max(1, w * .005)
          ..style = PaintingStyle.stroke;
        for (var i = -9; i <= 9; i++) {
          canvas.drawLine(Offset(w * .5 + i * w * .012, hz), Offset(w * .5 + i * w * .16, h), lp);
        }
        for (var j = 0; j < 9; j++) {
          final t = (j + phase) / 9;
          final y = hz + (h - hz) * t * t;
          canvas.drawLine(Offset(0, y), Offset(w, y), lp);
        }
        canvas.drawLine(Offset(0, hz), Offset(w, hz), lp..color = c1);
        break;

      case CoverStyle.rings:
        p.color = c2;
        canvas.drawRect(rect, p);
        final ctr = Offset(w * (.5 + (rnd.nextDouble() - .5) * .25), h * (.5 + (rnd.nextDouble() - .5) * .25));
        final sp = w * .075;
        final sp2 = sp * 2;
        for (var i = 14; i >= 0; i--) {
          final r = sp * i + phase * sp2;
          if (r > w * 1.1) continue;
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = sp * .55
            ..color = (i.isEven ? c0 : c1).o((1 - r / (w * 1.2)).clamp(.12, 1));
          canvas.drawCircle(ctr, r, p);
        }
        p
          ..style = PaintingStyle.fill
          ..color = c1;
        canvas.drawCircle(ctr, sp * .45, p);
        break;

      case CoverStyle.waves:
        p.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c2, c0],
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        p.color = c1.o(.95);
        canvas.drawCircle(Offset(w * .72, h * .27), w * .12, p);
        for (var k = 0; k < 6; k++) {
          final y0 = h * (.38 + k * .105);
          final amp = h * (.03 + .008 * k);
          final path = Path()..moveTo(0, h);
          for (var i = 0; i <= 40; i++) {
            final x = w * i / 40;
            final y = y0 + math.sin(x / w * (1.6 + k * .35) * math.pi * 2 + ph * (k.isEven ? 1 : -1) + k) * amp;
            path.lineTo(x, y);
          }
          path.lineTo(w, h);
          path.close();
          p.color = Color.lerp(c0, c1, k / 5)!.o(.5 + .08 * k);
          canvas.drawPath(path, p);
        }
        break;

      case CoverStyle.mosaic:
        final cols = [c0, c1, c2, Color.lerp(c1, Colors.white, .75)!];
        final sx = w / 3, sy = h / 3;
        for (var i = 0; i < 3; i++) {
          for (var j = 0; j < 3; j++) {
            final r = Rect.fromLTWH(i * sx, j * sy, sx + .5, sy + .5);
            final bg = cols[rnd.nextInt(4)];
            var fg = cols[rnd.nextInt(4)];
            if (fg == bg) fg = cols[(cols.indexOf(bg) + 1) % 4];
            p.color = bg;
            canvas.drawRect(r, p);
            p.color = fg;
            switch (rnd.nextInt(5)) {
              case 0:
                canvas.drawCircle(r.center, math.min(sx, sy) * .38, p);
                break;
              case 1:
                canvas.drawArc(Rect.fromLTWH(r.left - sx, r.top - sy, sx * 2, sy * 2), 0, math.pi / 2, true, p);
                break;
              case 2:
                canvas.drawArc(Rect.fromLTWH(r.left, r.top - sy / 2, sx, sy), math.pi, math.pi, true, p);
                break;
              case 3:
                canvas.drawPath(
                    Path()
                      ..moveTo(r.left, r.bottom)
                      ..lineTo(r.right, r.bottom)
                      ..lineTo(r.right, r.top)
                      ..close(),
                    p);
                break;
              default:
                canvas.drawRect(r.deflate(math.min(sx, sy) * .28), p);
            }
          }
        }
        break;

      case CoverStyle.mountains:
        p.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(c2, c0, .35)!, c1],
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        p.color = Color.lerp(c1, Colors.white, .65)!;
        canvas.drawCircle(Offset(w * (.68 + .02 * math.sin(ph)), h * .3), w * .12, p);
        for (var l = 0; l < 4; l++) {
          final r2 = math.Random(seed + l * 17);
          final base = h * (.52 + l * .12);
          final path = Path()..moveTo(0, h);
          path.lineTo(0, base);
          for (var i = 1; i <= 6; i++) {
            path.lineTo(w * i / 6 - w / 12, base - r2.nextDouble() * h * .24);
            path.lineTo(w * i / 6, base - r2.nextDouble() * h * .06);
          }
          path.lineTo(w, h);
          path.close();
          p.color = Color.lerp(c0, c2, (l + 1) / 4.5)!;
          canvas.drawPath(path, p);
        }
        break;

      case CoverStyle.stripes:
        p.color = c2;
        canvas.drawRect(rect, p);
        canvas.save();
        canvas.translate(w / 2, h / 2);
        canvas.rotate(-.55);
        final sw = w * .11;
        for (var i = -14; i <= 14; i++) {
          final x = i * sw * 2 + phase * sw * 2;
          p.color = c0;
          canvas.drawRect(Rect.fromLTWH(x, -h, sw, h * 2), p);
          p.color = c1.o(.9);
          canvas.drawRect(Rect.fromLTWH(x + sw, -h, sw * .22, h * 2), p);
        }
        canvas.restore();
        p.color = c2;
        canvas.drawCircle(Offset(w * .5, h * .5), w * .245, p);
        p.color = c1;
        canvas.drawCircle(Offset(w * .5, h * .5), w * .21, p);
        p.color = c0.o(.9);
        canvas.drawCircle(Offset(w * .5, h * .5), w * .09, p);
        break;

      case CoverStyle.orbit:
        p.shader = RadialGradient(
          center: Alignment.center,
          radius: .9,
          colors: [Color.lerp(c2, c0, .28)!, c2],
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        for (var i = 0; i < 28; i++) {
          p.color = Colors.white.o(.2 + .6 * rnd.nextDouble());
          canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h), w * .004 + .6, p);
        }
        final ctr = Offset(w / 2, h / 2);
        canvas.save();
        canvas.translate(ctr.dx, ctr.dy);
        canvas.rotate(-.5 + (seed % 5) * .1);
        final lp = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, w * .007)
          ..color = c1.o(.85);
        for (var k = 0; k < 3; k++) {
          final rx = w * (.27 + k * .1), ry = w * (.09 + k * .03);
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2), lp);
        }
        p.shader = RadialGradient(
          center: const Alignment(-.4, -.4),
          colors: [Color.lerp(c0, Colors.white, .45)!, c0, Color.lerp(c0, c2, .7)!],
          stops: const [0, .5, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: w * .17));
        canvas.drawCircle(Offset.zero, w * .17, p);
        p.shader = null;
        for (var k = 0; k < 3; k++) {
          final rx = w * (.27 + k * .1), ry = w * (.09 + k * .03);
          final a = ph * (k.isEven ? 1 : -1) + k * 2.1;
          p.color = c1;
          canvas.drawCircle(Offset(math.cos(a) * rx, math.sin(a) * ry), w * (.022 + k * .004), p);
        }
        canvas.restore();
        break;

      case CoverStyle.bloom:
        p.shader = RadialGradient(
          colors: [Color.lerp(c2, c0, .22)!, c2],
          radius: .85,
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        const n = 12;
        for (var i = 0; i < n; i++) {
          canvas.save();
          canvas.translate(w / 2, h / 2);
          canvas.rotate(i * math.pi * 2 / n + ph * 2 / n);
          p.color = (i.isEven ? c0 : c1).o(.82);
          canvas.drawOval(Rect.fromCenter(center: Offset(0, -w * .21), width: w * .17, height: w * .36), p);
          canvas.restore();
        }
        p.color = c2;
        canvas.drawCircle(Offset(w / 2, h / 2), w * .1, p);
        p
          ..color = c1
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .012;
        canvas.drawCircle(Offset(w / 2, h / 2), w * .1, p);
        break;

      case CoverStyle.halftone:
        p.color = c2;
        canvas.drawRect(rect, p);
        const cols = 14;
        final s = w / cols;
        final rows = (h / s).ceil();
        final fx = w * .72, fy = h * .3;
        final diag = math.sqrt(w * w + h * h);
        p.color = c0;
        for (var i = 0; i < cols; i++) {
          for (var j = 0; j < rows; j++) {
            final cx = (i + .5) * s, cy = (j + .5) * s;
            final d = math.sqrt((cx - fx) * (cx - fx) + (cy - fy) * (cy - fy)) / diag;
            final k = (1.05 - d * 1.55 + .12 * math.sin(ph + i * .5 + j * .3)).clamp(0.0, 1.0);
            canvas.drawCircle(Offset(cx, cy), s * .52 * k, p);
          }
        }
        p.color = c1.o(.92);
        canvas.drawCircle(Offset(w * .3, h * .68), w * .21, p);
        p
          ..color = c2
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .02;
        canvas.drawCircle(Offset(w * .3, h * .68), w * .14, p);
        break;

      case CoverStyle.diamonds:
        p.color = c2;
        canvas.drawRect(rect, p);
        const n = 4;
        final s = w / n;
        for (var i = 0; i < n; i++) {
          for (var j = 0; j < n; j++) {
            canvas.save();
            canvas.translate((i + .5) * s, (j + .5) * (h / n));
            canvas.rotate(math.pi / 4);
            final k = .72 + .22 * math.sin(ph + i + j);
            p
              ..style = PaintingStyle.fill
              ..color = ((i + j).isEven ? c0 : c1).o(.92);
            canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: s * .62 * k, height: s * .62 * k), p);
            canvas.restore();
          }
        }
        canvas.save();
        canvas.translate(w / 2, h / 2);
        canvas.rotate(math.pi / 4);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .014
          ..color = Colors.white.o(.85);
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: w * .5, height: w * .5), p);
        canvas.restore();
        break;

      case CoverStyle.aurora:
        p.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c2, Color.lerp(c2, c0, .3)!],
        ).createShader(rect);
        canvas.drawRect(rect, p);
        p.shader = null;
        for (var i = 0; i < 32; i++) {
          p.color = Colors.white.o(.2 + .6 * rnd.nextDouble());
          canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * .6), w * .004 + .5, p);
        }
        for (var k = 0; k < 4; k++) {
          final path = Path();
          for (var i = 0; i <= 12; i++) {
            final x = w * i / 12;
            final y = h * (.28 + k * .11) + math.sin(i * .7 + ph + k * 1.3) * h * .08;
            i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
          }
          final bp = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * .13
            ..strokeCap = StrokeCap.round
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .05)
            ..color = Color.lerp(c0, c1, k / 3)!.o(.5);
          canvas.drawPath(path, bp);
        }
        final hills = Path()
          ..moveTo(0, h)
          ..lineTo(0, h * .88)
          ..quadraticBezierTo(w * .3, h * .76, w * .55, h * .88)
          ..quadraticBezierTo(w * .8, h * .96, w, h * .84)
          ..lineTo(w, h)
          ..close();
        p.color = c2;
        canvas.drawPath(hills, p);
        break;
    }
    canvas.restore();
  }

  void _sun(Canvas canvas, Offset c, double r, Color a, Color b) {
    canvas.saveLayer(Rect.fromCircle(center: c, radius: r + 2), Paint());
    final p = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [a, b],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, p);
    final clear = Paint()..blendMode = BlendMode.clear;
    for (var i = 0; i < 6; i++) {
      final y = c.dy + r * (.08 + i * .16);
      canvas.drawRect(Rect.fromLTWH(c.dx - r, y, r * 2, r * .028 * (i + 1)), clear);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CoverPainter old) =>
      old.phase != phase || old.style != style || old.seed != seed || old.palette != palette;
}

/// Retrato abstrato do artista: padrão + silhueta com acessório.
class ArtistPainter extends CustomPainter {
  final Artist artist;
  final double phase;
  const ArtistPainter(this.artist, {this.phase = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w <= 0 || h <= 0) return;
    final pal = artist.palette;
    final c0 = pal[0], c1 = pal[1], c2 = pal[2];
    CoverPainter(style: artist.style, palette: pal, seed: artist.seed, phase: phase).paint(canvas, size);
    final rect = Offset.zero & size;
    final shade = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, c2.o(.55)],
        stops: const [.4, 1],
      ).createShader(rect);
    canvas.drawRect(rect, shade);

    final seed = artist.seed;
    final cx = w * .5 + ((seed % 3) - 1) * w * .025;
    final headR = math.min(w, h * .8) * .15;
    final headC = Offset(cx, h * .45);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, w * .01)
      ..color = c1.o(.85);
    final fill = Paint()..color = c2.o(.96);

    final body = Path()
      ..moveTo(w * .1, h + 2)
      ..quadraticBezierTo(w * .1, h * .72, cx, h * .69)
      ..quadraticBezierTo(w * .9, h * .72, w * .9, h + 2)
      ..close();
    canvas.drawPath(body, fill);
    canvas.drawPath(body, rim);
    canvas.drawCircle(headC, headR, fill);
    canvas.drawCircle(headC, headR, rim);

    final acc = Paint()..color = c0;
    switch (seed % 3) {
      case 0:
        canvas.drawArc(Rect.fromCircle(center: headC, radius: headR * 1.14), math.pi, math.pi, true, acc);
        break;
      case 1:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: headC.translate(0, -headR * .62), width: headR * 3, height: headR * .24),
                Radius.circular(headR * .1)),
            acc);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: headC.translate(0, -headR * 1.05), width: headR * 1.6, height: headR * .9),
                Radius.circular(headR * .3)),
            acc);
        break;
      default:
        final hp = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = headR * .2
          ..color = c1;
        canvas.drawArc(Rect.fromCircle(center: headC, radius: headR * 1.22), math.pi, math.pi, false, hp);
        for (final s in [-1, 1]) {
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromCenter(center: headC.translate(s * headR * 1.22, headR * .1), width: headR * .5, height: headR * .85),
                  Radius.circular(headR * .2)),
              acc);
        }
    }
  }

  @override
  bool shouldRepaint(ArtistPainter old) => old.phase != phase || old.artist != artist;
}

class Artwork extends StatelessWidget {
  final CustomPainter painter;
  final double? size;
  final double radius;
  final bool circle;
  final bool shadow;
  const Artwork({
    super.key,
    required this.painter,
    this.size,
    this.radius = 0,
    this.circle = false,
    this.shadow = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget art = RepaintBoundary(child: CustomPaint(painter: painter, child: const SizedBox.expand()));
    if (circle) {
      art = ClipOval(child: art);
    } else if (radius > 0) {
      art = ClipRRect(borderRadius: BorderRadius.circular(radius), child: art);
    }
    if (shadow) {
      art = DecoratedBox(
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
          boxShadow: [BoxShadow(color: Colors.black.o(.45), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: art,
      );
    }
    if (size != null) art = SizedBox(width: size, height: size, child: art);
    return art;
  }
}

/// Capa do álbum. Sem [size], preenche o espaço disponível.
class AlbumArt extends StatelessWidget {
  final Album album;
  final double? size;
  final double radius;
  final bool circle;
  final bool shadow;
  final double phase;
  const AlbumArt(
    this.album, {
    super.key,
    this.size,
    this.radius = 10,
    this.circle = false,
    this.shadow = false,
    this.phase = 0,
  });

  @override
  Widget build(BuildContext context) => Artwork(
        painter: CoverPainter(style: album.style, palette: album.palette, seed: album.seed, phase: phase),
        size: size,
        radius: radius,
        circle: circle,
        shadow: shadow,
      );
}

/// Retrato do artista. Sem [size], preenche o espaço disponível.
class ArtistArt extends StatelessWidget {
  final Artist artist;
  final double? size;
  final double radius;
  final bool circle;
  final bool shadow;
  final double phase;
  const ArtistArt(
    this.artist, {
    super.key,
    this.size,
    this.radius = 10,
    this.circle = false,
    this.shadow = false,
    this.phase = 0,
  });

  @override
  Widget build(BuildContext context) => Artwork(
        painter: ArtistPainter(artist, phase: phase),
        size: size,
        radius: radius,
        circle: circle,
        shadow: shadow,
      );
}

/// Disco de vinil com rótulo customizável. Pode girar sozinho.
class Vinyl extends StatefulWidget {
  final Widget label;
  final double size;
  final bool spinning;
  final double rps; // rotações por segundo
  final double angle;
  final Color? tint;
  const Vinyl({
    super.key,
    required this.label,
    required this.size,
    this.spinning = true,
    this.rps = .3,
    this.angle = 0,
    this.tint,
  });

  @override
  State<Vinyl> createState() => _VinylState();
}

class _VinylState extends State<Vinyl> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: (1000 / widget.rps).round()));
    if (widget.spinning) _c.repeat();
  }

  @override
  void didUpdateWidget(Vinyl old) {
    super.didUpdateWidget(old);
    if (widget.rps != old.rps) {
      _c.duration = Duration(milliseconds: (1000 / widget.rps).round());
    }
    if (widget.spinning && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.spinning && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final labelD = s * .4;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Transform.rotate(angle: _c.value * math.pi * 2 + widget.angle, child: child),
        child: SizedBox(
          width: s,
          height: s,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: Size(s, s), painter: _VinylPainter(widget.tint)),
              ClipOval(child: SizedBox(width: labelD, height: labelD, child: widget.label)),
              Container(
                width: s * .05,
                height: s * .05,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF0B0B10)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VinylPainter extends CustomPainter {
  final Color? tint;
  const _VinylPainter(this.tint);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(colors: [const Color(0xFF26262C), const Color(0xFF0C0C0F)], stops: const [.3, 1])
            .createShader(rect),
    );
    final g = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6
      ..color = Colors.white.o(.07);
    for (var rr = r * .46; rr < r * .97; rr += r * .028) {
      canvas.drawCircle(c, rr, g);
    }
    canvas.drawCircle(
        c,
        r * .98,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .02
          ..color = (tint ?? Colors.white).o(.18));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: [Colors.transparent, Colors.white.o(.13), Colors.transparent, Colors.transparent, Colors.white.o(.1), Colors.transparent],
          stops: const [0, .1, .22, .5, .62, .74],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_VinylPainter old) => old.tint != tint;
}
