import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 06 · Túnel de Profundidade
/// Itens em hélice ao longo do eixo Z. Arrastar move a câmera; "mergulhar" faz tudo
/// passar voando pela tela e um novo túnel surge ao fundo.
class Animation06 extends StatefulWidget {
  const Animation06({super.key});

  @override
  State<Animation06> createState() => _Animation06State();
}

class _Animation06State extends State<Animation06> with TickerProviderStateMixin {
  int level = 0;
  Artist? artist;
  Album? album;
  int focus = 0;
  int playing = -1;
  int snapKey = 0;
  bool busy = false;
  int dir = 1;
  int enterDir = 1;
  final ctl = SnapController();
  late final AnimationController dive = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final AnimationController enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 950), value: 1);

  int get n => level == 0 ? kArtists.length : (level == 1 ? artist!.albums.length : album!.tracks.length);

  Color get accent {
    if (level == 0) return kArtists[focus.clamp(0, n - 1)].color;
    if (level == 1) return artist!.albums[focus.clamp(0, n - 1)].color;
    return album!.palette[1];
  }

  @override
  void dispose() {
    dive.dispose();
    enter.dispose();
    super.dispose();
  }

  Future<void> _go(int d, VoidCallback change) async {
    if (busy) return;
    busy = true;
    dir = d;
    await dive.forward(from: 0);
    if (!mounted) return;
    setState(() {
      change();
      snapKey++;
      focus = 0;
      enterDir = d;
    });
    dive.value = 0;
    await enter.forward(from: 0);
    busy = false;
  }

  void _dive() {
    if (level == 0) {
      final a = kArtists[focus];
      _go(1, () {
        artist = a;
        level = 1;
      });
    } else if (level == 1) {
      final al = artist!.albums[focus];
      _go(1, () {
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
      _go(-1, () {
        level = 1;
        album = null;
      });
    } else if (level == 1) {
      _go(-1, () {
        level = 0;
        artist = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(center: Alignment(0, -.1), radius: 1.1, colors: [Color(0xFF14143A), Color(0xFF050509)]),
        ),
        child: SnapScroll(
          key: ValueKey('tunnel$snapKey'),
          count: n,
          axis: Axis.vertical,
          pxPerItem: h * .18,
          controller: ctl,
          onIndexChanged: (i) => setState(() => focus = i),
          builder: (context, pos) => AnimatedBuilder(
            animation: Listenable.merge([dive, enter]),
            builder: (context, _) => _scene(w, h, pos),
          ),
        ),
      );
    });
  }

  Widget _scene(double w, double h, double pos) {
    final dv = Curves.easeIn.transform(dive.value);
    final en = Curves.easeOutCubic.transform(enter.value);
    final exitShift = dir > 0 ? -3.2 * dv : 5.0 * dv;
    final enterShift = (1 - en) * (enterDir > 0 ? 6.0 : -3.0);
    final cx = w / 2, cy = h * .45;
    final base = math.min(w, h * .8) * (level == 2 ? .62 : .46);
    final amp = math.min(w, h) * .5;

    final items = <_It>[];
    for (var i = 0; i < n; i++) {
      final d = (i - pos) + exitShift + enterShift;
      if (d < -1.25 || d > 9) continue;
      items.add(_It(i, d));
    }
    items.sort((a, b) => b.d.compareTo(a.d));

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(child: CustomPaint(painter: _StarPainter(pos + (dir > 0 ? dv * 3 : -dv * 2) - (1 - en) * 2, accent))),
        for (final it in items) _item(it, cx, cy, base, amp),
        // barra de profundidade
        Positioned(
          right: 8,
          top: h * .2,
          bottom: h * .3,
          width: 22,
          child: LayoutBuilder(builder: (context, c) {
            return Stack(children: [
              Positioned(left: 10, top: 0, bottom: 0, width: 2, child: ColoredBox(color: Colors.white.o(.15))),
              for (var i = 0; i < n; i++)
                Positioned(
                  left: 3,
                  top: n == 1 ? 0 : (c.maxHeight - 16) * i / (n - 1),
                  width: 16,
                  height: 16,
                  child: GestureDetector(
                    onTap: () => ctl.animateTo(i.toDouble()),
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: i == focus ? 13 : 7,
                        height: i == focus ? 13 : 7,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: i == focus ? accent : Colors.white.o(.35)),
                      ),
                    ),
                  ),
                ),
            ]);
          }),
        ),
        // topo
        Positioned(
          top: 10,
          left: 12,
          right: 40,
          child: Row(children: [
            if (level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _back), const SizedBox(width: 10)],
            Expanded(child: Crumbs(labels: ['Artistas', if (artist != null) artist!.name, if (album != null) album!.title])),
          ]),
        ),
        // base: info + botão
        Positioned(left: 16, right: 40, bottom: 14, child: _info()),
      ],
    );
  }

  Widget _info() {
    String title, sub;
    if (level == 0) {
      final a = kArtists[focus.clamp(0, n - 1)];
      title = a.name;
      sub = '${a.genre} · ${a.albums.length} álbuns';
    } else if (level == 1) {
      final a = artist!.albums[focus.clamp(0, n - 1)];
      title = a.title;
      sub = '${a.year} · ${a.tracks.length} faixas';
    } else {
      final t = album!.tracks[focus.clamp(0, n - 1)];
      title = t.title;
      sub = 'Faixa ${t.number} · ${t.duration}';
    }
    return Row(children: [
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Column(
            key: ValueKey('$level-$focus'),
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(15)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.6))),
            ],
          ),
        ),
      ),
      const SizedBox(width: 10),
      Pressable(
        onTap: _dive,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(24)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(level == 2 ? Icons.play_arrow_rounded : Icons.rocket_launch, size: 16, color: Colors.black),
            const SizedBox(width: 5),
            Text(level == 2 ? (playing == focus ? 'Pausar' : 'Tocar') : 'Mergulhar', style: body(12.5, color: Colors.black, weight: FontWeight.w700)),
          ]),
        ),
      ),
    ]);
  }

  Widget _item(_It it, double cx, double cy, double base, double amp) {
    final d = it.d;
    final dd = math.max(d, -1.25);
    final scale = 1 / (1 + .62 * dd);
    final a = it.i * 2.4;
    final k = smooth(clamp01(d.abs() / 1.1));
    final x = cx + math.cos(a) * amp * k * scale;
    final y = cy + math.sin(a) * amp * .8 * k * scale;
    final near = clamp01((d + 1.25) / .9);
    final far = clamp01(1 - (d - 4.5) / 4.5);
    final op = math.min(near, far);
    if (op <= .01) return const SizedBox.shrink();
    final isTrack = level == 2;
    final iw = isTrack ? base * 1.25 : base;
    final ih = isTrack ? base * .3 : base;
    Widget child;
    if (level == 0) {
      final ar = kArtists[it.i];
      child = _labeled(ArtistArt(ar, radius: 18, shadow: true), ar.name);
    } else if (level == 1) {
      final al = artist!.albums[it.i];
      child = _labeled(AlbumArt(al, radius: 18, shadow: true), al.title);
    } else {
      final t = album!.tracks[it.i];
      child = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [album!.palette[0], album!.palette[2]]),
          border: Border.all(color: playing == it.i ? Colors.white : Colors.white.o(.25), width: playing == it.i ? 2 : 1),
        ),
        child: Row(children: [
          if (playing == it.i) PlayingBars(color: Colors.white, size: 16) else Text('${t.number}', style: mono(14, weight: FontWeight.w700)),
          const SizedBox(width: 10),
          Expanded(child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, weight: FontWeight.w700))),
          Text(t.duration, style: mono(11, color: Colors.white.o(.8))),
        ]),
      );
    }
    return Positioned(
      left: x - iw / 2,
      top: y - ih / 2,
      width: iw,
      height: ih,
      child: Opacity(
        opacity: op,
        child: Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: () {
              if (it.d.abs() < .5) {
                _dive();
              } else {
                ctl.animateTo(it.i.toDouble());
              }
            },
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _labeled(Widget art, String label) => Stack(
        fit: StackFit.expand,
        children: [
          art,
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black.o(.55), borderRadius: BorderRadius.circular(10)),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, weight: FontWeight.w700)),
            ),
          ),
        ],
      );
}

class _It {
  final int i;
  final double d;
  _It(this.i, this.d);
}

class _StarPainter extends CustomPainter {
  final double pos;
  final Color color;
  _StarPainter(this.pos, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final c = Offset(size.width / 2, size.height * .45);
    final maxR = size.longestSide * .75;
    final p = Paint();
    for (var i = 0; i < 90; i++) {
      final ang = rnd.nextDouble() * math.pi * 2;
      final r0 = rnd.nextDouble();
      final sp = .05 + rnd.nextDouble() * .1;
      var f = (r0 + pos * sp) % 1.0;
      if (f < 0) f += 1;
      final r = f * f * maxR;
      final pt = c + Offset(math.cos(ang), math.sin(ang)) * r;
      p.color = (i % 7 == 0 ? color : Colors.white).o(.15 + .8 * f);
      canvas.drawCircle(pt, .6 + f * 1.8, p);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.pos != pos || old.color != color;
}
