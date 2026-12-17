import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 16 · Sistema Solar Musical
/// Zoom semântico num universo contínuo: artistas são estrelas, álbuns são planetas em
/// órbita e faixas são luas. A câmera acompanha o corpo escolhido, com suavização.
class Animation16 extends StatefulWidget {
  const Animation16({super.key});

  @override
  State<Animation16> createState() => _Animation16State();
}

class _Animation16State extends State<Animation16> with SingleTickerProviderStateMixin {
  late final Ticker ticker;
  Duration last = Duration.zero;
  double t = 0;
  int level = 0;
  Artist? artist;
  Album? album;
  double frozen = 0; // ângulo congelado do álbum escolhido
  int moon = -1;
  Offset cam = Offset.zero;
  double zoom = .3;
  bool init = false;
  Size size = Size.zero;

  static const rx = 300.0, ry = 470.0;
  static const aSize = 150.0, alSize = 78.0, moonSize = 34.0;

  @override
  void initState() {
    super.initState();
    ticker = createTicker((e) {
      final dt = ((e - last).inMicroseconds / 1e6).clamp(0.0, .05);
      last = e;
      t += dt;
      if (size != Size.zero) {
        final tz = _targetZoom();
        final tc = _targetCam();
        if (!init) {
          zoom = tz;
          cam = tc;
          init = true;
        }
        final k = 1 - math.exp(-dt * 3.4);
        cam = Offset.lerp(cam, tc, k)!;
        zoom = zoom * math.pow(tz / zoom, k).toDouble();
      }
      setState(() {});
    })..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  Offset _artistPos(int i) {
    final a = -math.pi / 2 + i * math.pi * 2 / kArtists.length;
    return Offset(math.cos(a) * rx, math.sin(a) * ry);
  }

  static const orbX = [74.0, 118.0, 162.0];
  double _albumAngle(int artistIdx, int k) => artistIdx * 1.3 + k * 2.1 + t * (.55 - k * .12);

  Offset _albumPos(int ai, int k, {double? angle}) {
    final a = angle ?? _albumAngle(ai, k);
    return _artistPos(ai) + Offset(math.cos(a) * orbX[k], math.sin(a) * orbX[k] * 1.55);
  }

  Offset _moonPos(Offset center, int j, int n) {
    final inner = j < 4;
    final cnt = inner ? math.min(4, n) : n - 4;
    final idx = inner ? j : j - 4;
    final r = inner ? 66.0 : 108.0;
    final a = idx * math.pi * 2 / math.max(1, cnt) + t * (inner ? .5 : -.35) + (inner ? 0 : .6);
    return center + Offset(math.cos(a) * r, math.sin(a) * r * 1.5);
  }

  int get _ai => artist == null ? 0 : kArtists.indexOf(artist!);

  double _targetZoom() {
    final w = size.width, h = size.height;
    switch (level) {
      case 0:
        return math.min(w * .9 / (2 * rx + aSize + 40), h * .78 / (2 * ry + aSize + 40));
      case 1:
        return math.min(w * .9 / (2 * orbX[2] + alSize + 30), h * .72 / (2 * orbX[2] * 1.55 + alSize + 30));
      default:
        return math.min(w * .88 / (2 * 108 + moonSize + 20), h * .7 / (2 * 108 * 1.5 + moonSize + 20));
    }
  }

  Offset _targetCam() {
    switch (level) {
      case 0:
        return Offset.zero;
      case 1:
        return _artistPos(_ai);
      default:
        return _albumPos(_ai, artist!.albums.indexOf(album!), angle: frozen);
    }
  }

  void _back() {
    setState(() {
      if (level == 2) {
        level = 1;
        album = null;
        moon = -1;
      } else if (level == 1) {
        level = 0;
        artist = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      size = Size(box.maxWidth, box.maxHeight);
      final center = Offset(size.width / 2, size.height * .47);
      Offset scr(Offset world) => center + (world - cam) * zoom;
      final bodies = <Widget>[];

      // artistas
      for (var i = 0; i < kArtists.length; i++) {
        final a = kArtists[i];
        final p = scr(_artistPos(i));
        final sel = a == artist;
        final op = level == 0 ? 1.0 : (sel ? 1.0 : .0);
        if (op <= .01) continue;
        final s = aSize * zoom;
        bodies.add(_body(p, s, op, GestureDetector(onTap: level == 0 ? () => setState(() {
              artist = a;
              level = 1;
            }) : null, child: ArtistArt(a, circle: true, shadow: true)),
            glow: a.color, label: level == 0 ? a.name : null));
      }

      // álbuns do artista escolhido
      if (artist != null) {
        final ai = _ai;
        for (var k = 0; k < artist!.albums.length; k++) {
          final al = artist!.albums[k];
          final isSel = al == album;
          final wp = _albumPos(ai, k, angle: isSel ? frozen : null);
          final op = level == 1 ? 1.0 : (isSel ? 1.0 : .0);
          if (op <= .01) continue;
          bodies.add(_body(scr(wp), alSize * zoom, op,
              GestureDetector(
                onTap: level == 1
                    ? () => setState(() {
                          album = al;
                          frozen = _albumAngle(ai, k);
                          level = 2;
                          moon = -1;
                        })
                    : null,
                child: AlbumArt(al, circle: true, shadow: true),
              ),
              label: level == 1 ? al.title : null));
        }
        // órbitas
        // (desenhadas pelo painter abaixo)
      }

      // luas (faixas)
      if (level == 2 && album != null) {
        final al = album!;
        final cpos = _albumPos(_ai, artist!.albums.indexOf(al), angle: frozen);
        for (var j = 0; j < al.tracks.length; j++) {
          final mp = scr(_moonPos(cpos, j, al.tracks.length));
          final sel = moon == j;
          final s = moonSize * zoom * (sel ? 1.25 : 1);
          bodies.add(_body(mp, s, 1,
              GestureDetector(
                onTap: () => setState(() => moon = moon == j ? -1 : j),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(center: const Alignment(-.4, -.4), colors: [Color.lerp(al.palette[1], Colors.white, .5)!, al.palette[1], al.palette[2]]),
                    border: Border.all(color: sel ? Colors.white : Colors.white.o(.3), width: sel ? 2 : 1),
                  ),
                  child: moon == j ? PlayingBars(color: Colors.black, size: s * .45) : Text('${j + 1}', style: display(s * .36, color: Colors.black)),
                ),
              ),
              glow: sel ? al.palette[1] : null));
        }
      }

      return Container(
        color: const Color(0xFF04040A),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: level > 0 ? _back : null,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(child: CustomPaint(painter: _SpacePainter(cam, zoom, t, center, level, artist == null ? null : scr(_artistPos(_ai)), artist?.color, zoom, orbX, level == 2 && album != null ? scr(_albumPos(_ai, artist!.albums.indexOf(album!), angle: frozen)) : null))),
              ...bodies,
              Positioned(
                top: 10,
                left: 12,
                right: 12,
                child: Row(children: [
                  if (level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _back), const SizedBox(width: 10)],
                  Expanded(child: Crumbs(labels: ['Universo', if (artist != null) artist!.name, if (album != null) album!.title])),
                ]),
              ),
              Positioned(left: 16, right: 16, bottom: 14, child: _caption()),
            ],
          ),
        ),
      );
    });
  }

  Widget _caption() {
    String a, b;
    if (level == 0) {
      a = 'Escolha uma estrela';
      b = 'Toque num artista para voar até ele';
    } else if (level == 1) {
      a = artist!.name;
      b = 'Toque num planeta (álbum) · toque no vazio para voltar';
    } else if (moon >= 0) {
      a = album!.tracks[moon].title;
      b = 'Faixa ${moon + 1} · ${album!.tracks[moon].duration}';
    } else {
      a = album!.title;
      b = 'Toque numa lua (faixa) · ${album!.tracks.length} faixas';
    }
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: Colors.black.o(.45), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.o(.12))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(14)),
          const SizedBox(height: 2),
          Text(b, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.65))),
        ]),
      ),
    );
  }

  Widget _body(Offset p, double s, double op, Widget child, {Color? glow, String? label}) {
    if (p.dx < -s * 2 || p.dx > size.width + s * 2 || p.dy < -s * 2 || p.dy > size.height + s * 2) return const SizedBox.shrink();
    final gs = s * 2.1;
    return Positioned(
      left: p.dx - gs / 2,
      top: p.dy - gs / 2,
      width: gs,
      height: gs,
      child: Opacity(
        opacity: clamp01(op),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (glow != null)
              Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [glow.o(.38), glow.o(0)], stops: const [.45, 1]))))),
            SizedBox(width: s, height: s, child: child),
            if (label != null)
              Positioned(
                bottom: -2,
                child: IgnorePointer(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: math.max(90, s * 1.6)),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black.o(.55), borderRadius: BorderRadius.circular(8)),
                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10, weight: FontWeight.w700)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpacePainter extends CustomPainter {
  final Offset cam;
  final double zoom, t;
  final Offset center;
  final int level;
  final Offset? starPos;
  final Color? starColor;
  final double z2;
  final List<double> orbX;
  final Offset? albumPos;
  _SpacePainter(this.cam, this.zoom, this.t, this.center, this.level, this.starPos, this.starColor, this.z2, this.orbX, this.albumPos);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(11);
    final p = Paint();
    for (var i = 0; i < 90; i++) {
      final depth = .05 + rnd.nextDouble() * .25;
      var x = (rnd.nextDouble() * size.width - cam.dx * zoom * depth) % size.width;
      var y = (rnd.nextDouble() * size.height - cam.dy * zoom * depth) % size.height;
      if (x < 0) x += size.width;
      if (y < 0) y += size.height;
      p.color = Colors.white.o(.2 + .6 * (.5 + .5 * math.sin(t * 1.5 + i)) * depth * 3);
      canvas.drawCircle(Offset(x, y), .5 + depth * 3, p);
    }
    if (starPos != null && level >= 1) {
      final op = level == 1 ? 1.0 : .25;
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = (starColor ?? Colors.white).o(.4 * op);
      for (final r in orbX) {
        canvas.drawOval(Rect.fromCenter(center: starPos!, width: r * 2 * zoom, height: r * 2 * 1.55 * zoom), line);
      }
    }
    if (albumPos != null && level == 2) {
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.o(.22);
      canvas.drawOval(Rect.fromCenter(center: albumPos!, width: 132 * zoom, height: 198 * zoom), line);
      canvas.drawOval(Rect.fromCenter(center: albumPos!, width: 216 * zoom, height: 324 * zoom), line);
    }
  }

  @override
  bool shouldRepaint(_SpacePainter old) => true;
}
