import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 10 · Capa vira Ambiente
/// A arte do álbum cresce em círculo a partir do toque, ganha movimento e toma conta da
/// tela como um cenário vivo; as faixas flutuam como bolhas de vidro dentro dele.
class Animation10 extends StatefulWidget {
  const Animation10({super.key});

  @override
  State<Animation10> createState() => _Animation10State();
}

class _Animation10State extends State<Animation10> with TickerProviderStateMixin {
  late final AnimationController reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController loop = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();
  final stageKey = GlobalKey();
  Artist artist = kArtists[0];
  Album? album;
  Offset origin = const Offset(100, 300);
  int playing = -1;

  @override
  void dispose() {
    reveal.dispose();
    loop.dispose();
    super.dispose();
  }

  Future<void> _openAlbum(Album a, Offset global) async {
    final box = stageKey.currentContext!.findRenderObject() as RenderBox;
    setState(() {
      album = a;
      origin = box.globalToLocal(global);
      playing = -1;
    });
    await reveal.forward(from: 0);
  }

  Future<void> _close() async {
    await reveal.reverse();
    if (mounted) setState(() => album = null);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      return Stack(
        key: stageKey,
        children: [
          Positioned.fill(child: _browser(size)),
          if (album != null)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([reveal, loop]),
                builder: (context, _) {
                  final t = Curves.easeInOutCubic.transform(reveal.value);
                  final maxR = math.sqrt(size.width * size.width + size.height * size.height);
                  return ClipPath(
                    clipper: _CircleClipper(origin, maxR * t),
                    child: _environment(size, album!, t),
                  );
                },
              ),
            ),
        ],
      );
    });
  }

  Widget _browser(Size size) {
    return Container(
      decoration: bgGradient([Color.lerp(artist.color, Colors.black, .75)!, const Color(0xFF09090D)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
            child: Text('Escolha o artista', style: body(12, color: Colors.white.o(.6), weight: FontWeight.w700)),
          ),
          SizedBox(
            height: 96,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: kArtists.length,
              itemBuilder: (context, i) {
                final a = kArtists[i];
                final sel = a == artist;
                return Pressable(
                  onTap: () => setState(() => artist = a),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Column(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: sel ? a.palette[1] : Colors.transparent, width: 2)),
                        child: ArtistArt(a, size: sel ? 56 : 50, circle: true),
                      ),
                      const SizedBox(height: 3),
                      SizedBox(
                        width: 64,
                        child: Text(a.name.split(' ').first, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10.5, color: sel ? Colors.white : Colors.white.o(.55), weight: FontWeight.w700)),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(artist.id),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(artist.name, style: display(19)),
                  Text('${artist.genre} · ${artist.city}', style: body(12.5, color: Colors.white.o(.6))),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              children: [
                for (var i = 0; i < artist.albums.length; i++)
                  StaggerIn(
                    key: ValueKey('${artist.id}-$i'),
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _albumCard(artist.albums[i]),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _albumCard(Album al) {
    return GestureDetector(
      onTapUp: (d) => _openAlbum(al, d.globalPosition),
      child: SizedBox(
        height: 128,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(fit: StackFit.expand, children: [
            AlbumArt(al, radius: 0),
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Colors.black.o(.78), Colors.transparent]))),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${al.year}', style: mono(11, color: al.palette[1], weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(al.title, maxLines: 2, style: display(16, height: 1.1)),
                const SizedBox(height: 4),
                Text('${al.tracks.length} faixas · ${al.totalLabel}', style: body(12, color: Colors.white.o(.75))),
              ]),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.o(.2), borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.blur_on, size: 14), const SizedBox(width: 4), Text('Ambiente', style: body(11, weight: FontWeight.w700))]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _environment(Size size, Album al, double t) {
    final phase = loop.value;
    final ph = phase * math.pi * 2;
    final pulse = playing >= 0 ? 1 + .025 * math.sin(ph * 24) : 1.0;
    return Container(
      color: al.dark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Transform.scale(
            scale: 1.08 * pulse,
            child: CustomPaint(painter: CoverPainter(style: al.style, palette: al.palette, seed: al.seed, phase: phase), child: const SizedBox.expand()),
          ),
          // brilhos flutuantes
          for (var k = 0; k < 3; k++)
            Positioned(
              left: size.width * (.1 + .35 * k) + math.sin(ph + k * 2) * 40,
              top: size.height * (.15 + .3 * k) + math.cos(ph * 1 + k) * 50,
              child: IgnorePointer(
                child: Container(
                  width: size.width * .7,
                  height: size.width * .7,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [al.palette[k % 2].o(.28), Colors.transparent])),
                ),
              ),
            ),
          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.o(.45), Colors.transparent, Colors.black.o(.5)], stops: const [0, .4, 1]))),
          // bolhas de faixas
          for (var j = 0; j < al.tracks.length; j++) _bubble(size, al, j, ph, t),
          Positioned(
            top: 12,
            left: 14,
            right: 14,
            child: Opacity(
              opacity: ivl(t, .6, 1),
              child: Row(children: [
                RoundBtn(icon: Icons.close, size: 38, onTap: _close, bg: Colors.black.o(.35)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(17)),
                    Text('${al.artist.name} · ${al.year}', style: body(12, color: Colors.white.o(.8))),
                  ]),
                ),
              ]),
            ),
          ),
          if (playing >= 0)
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Opacity(
                opacity: ivl(t, .7, 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: Colors.black.o(.4), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.o(.2))),
                  child: Row(children: [
                    PlayingBars(color: Colors.white, size: 18),
                    const SizedBox(width: 12),
                    Expanded(child: Text(al.tracks[playing].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, weight: FontWeight.w700))),
                    Text(al.tracks[playing].duration, style: mono(12, color: Colors.white.o(.8))),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bubble(Size size, Album al, int j, double ph, double t) {
    final n = al.tracks.length;
    final rnd = math.Random(al.seed + j * 13);
    final bx = .05 + .55 * ((j * .618) % 1.0);
    final by = .17 + .62 * (j / n);
    final d = 8 + rnd.nextDouble() * 10;
    final x = size.width * bx + math.sin(ph + j * 1.7) * d;
    final y = size.height * by + math.cos(ph * 1 + j * 2.3) * d;
    final sel = playing == j;
    final appear = Curves.easeOutBack.transform(ivl(t, .55 + j * .04, .95));
    return Positioned(
      left: x,
      top: y,
      child: Opacity(
        opacity: clamp01(appear),
        child: Transform.scale(
          scale: appear.clamp(0.0, 1.2) * (sel ? 1.08 : 1),
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => setState(() => playing = sel ? -1 : j),
            child: Container(
              constraints: BoxConstraints(maxWidth: size.width * .62),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: sel ? Colors.white.o(.9) : Colors.white.o(.16),
                border: Border.all(color: Colors.white.o(sel ? 1 : .4)),
                boxShadow: [BoxShadow(color: Colors.black.o(.25), blurRadius: 14)],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('${j + 1}', style: mono(11, weight: FontWeight.w700, color: sel ? Colors.black : Colors.white.o(.8))),
                const SizedBox(width: 8),
                Flexible(child: Text(al.tracks[j].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13, weight: FontWeight.w700, color: sel ? Colors.black : Colors.white))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleClipper extends CustomClipper<Path> {
  final Offset c;
  final double r;
  _CircleClipper(this.c, this.r);

  @override
  Path getClip(Size size) => Path()..addOval(Rect.fromCircle(center: c, radius: math.max(r, 0.01)));

  @override
  bool shouldReclip(_CircleClipper old) => old.r != r || old.c != c;
}
