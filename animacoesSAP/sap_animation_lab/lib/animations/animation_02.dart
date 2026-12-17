import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 02 · Floração de Artistas
/// Bolhas flutuantes -> uma bolha se expande até preencher a tela -> álbuns brotam
/// como pétalas -> as faixas florescem ao redor da capa escolhida.
class Animation02 extends StatefulWidget {
  const Animation02({super.key});

  @override
  State<Animation02> createState() => _Animation02State();
}

class _Animation02State extends State<Animation02> with TickerProviderStateMixin {
  late final AnimationController idle =
      AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  late final AnimationController a =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 950)); // artista expandido
  late final AnimationController b =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 850)); // álbum expandido
  Artist? artist;
  Album? album;
  Offset origin = Offset.zero; // centro da bolha tocada
  double originR = 40;
  int pick = -1;

  // posições normalizadas (x, y, raio relativo) das 8 bolhas
  static const _layout = [
    [.28, .16, .17],
    [.74, .2, .13],
    [.5, .36, .19],
    [.2, .5, .12],
    [.8, .53, .17],
    [.4, .68, .13],
    [.72, .82, .14],
    [.22, .84, .15],
  ];

  @override
  void dispose() {
    idle.dispose();
    a.dispose();
    b.dispose();
    super.dispose();
  }

  Offset _bubblePos(int i, Size s, double t) {
    final l = _layout[i];
    final ph = i * 1.3;
    return Offset(
      s.width * l[0] + math.sin(t * math.pi * 2 + ph) * 8,
      s.height * l[1] + math.cos(t * math.pi * 2 * 1 + ph * 1.7) * 10,
    );
  }

  double _bubbleR(int i, Size s) => math.min(s.width, s.height) * _layout[i][2] * 1.05;

  Future<void> _openArtist(int i, Size s) async {
    if (artist != null) return;
    origin = _bubblePos(i, s, idle.value);
    originR = _bubbleR(i, s);
    setState(() => artist = kArtists[i]);
    await a.forward(from: 0);
  }

  Future<void> _openAlbum(Album al) async {
    if (album != null) return;
    setState(() {
      album = al;
      pick = -1;
    });
    await b.forward(from: 0);
  }

  Future<void> _back() async {
    if (album != null) {
      await b.reverse();
      if (mounted) setState(() => album = null);
    } else if (artist != null) {
      await a.reverse();
      if (mounted) setState(() => artist = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final s = Size(box.maxWidth, box.maxHeight);
      return AnimatedBuilder(
        animation: Listenable.merge([idle, a, b]),
        builder: (context, _) {
          final ta = Curves.easeInOutCubic.transform(a.value);
          final tb = Curves.easeInOutCubic.transform(b.value);
          final maxR = math.sqrt(s.width * s.width + s.height * s.height);
          final r = lerpD(originR, maxR, ta);
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(child: Container(color: const Color(0xFF0B0B10))),
              // bolhas
              for (var i = 0; i < kArtists.length; i++) _bubble(i, s, ta),
              if (artist != null) ...[
                // círculo expansivo
                Positioned(
                  left: origin.dx - r,
                  top: origin.dy - r,
                  width: r * 2,
                  height: r * 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [Color.lerp(artist!.color, artist!.dark, .55)!, artist!.dark]),
                    ),
                  ),
                ),
                if (ta > .55) ..._petals(s, ivl(ta, .55, 1), tb),
                if (ta > .6) _header(s, ivl(ta, .6, 1)),
              ],
            ],
          );
        },
      );
    });
  }

  Widget _bubble(int i, Size s, double ta) {
    final art = kArtists[i];
    final p = _bubblePos(i, s, idle.value);
    final r = _bubbleR(i, s);
    final selected = artist == art;
    final fade = selected ? 1.0 : 1 - ta;
    final scale = selected ? 1.0 : 1 - .3 * ta;
    return Positioned(
      left: p.dx - r,
      top: p.dy - r,
      width: r * 2,
      height: r * 2,
      child: IgnorePointer(
        ignoring: artist != null,
        child: Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: GestureDetector(
              onTap: () => _openArtist(i, s),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: ArtistArt(art, circle: true, shadow: true)),
                  Positioned(
                    bottom: r * .1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: Colors.black.o(.55), borderRadius: BorderRadius.circular(10)),
                      child: Text(art.name.split(' ').first, style: body(math.max(9, r * .17), weight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(Size s, double t) {
    final ar = artist!;
    return Positioned(
      left: 14,
      right: 14,
      top: 12,
      child: Opacity(
        opacity: t,
        child: Row(
          children: [
            RoundBtn(icon: Icons.arrow_back, size: 38, onTap: _back, bg: Colors.black.o(.3)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(album?.title ?? ar.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(15)),
                  Text(album == null ? ar.tagline : '${ar.name} · ${album!.year}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.7))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _petals(Size s, double t, double tb) {
    final ar = artist!;
    final cx = s.width / 2, cy = s.height * .52;
    final base = math.min(s.width, s.height);
    final out = <Widget>[];
    final n = ar.albums.length;
    for (var i = 0; i < n; i++) {
      final al = ar.albums[i];
      final ang = -math.pi / 2 + i * math.pi * 2 / n;
      final pt = Curves.elasticOut.transform(ivl(t, i * .12, .7 + i * .1));
      final rad = base * .3;
      final selected = album == al;
      // posição: pétala (raio) -> centro quando selecionado
      final px = lerpD(cx, cx + math.cos(ang) * rad * pt, selected ? 1 - tb : 1);
      final py = lerpD(cy, cy + math.sin(ang) * rad * pt, selected ? 1 - tb : 1);
      final sz = lerpD(base * .3, base * .38, selected ? tb : 0) * pt.clamp(0.0, 1.2);
      final fade = album == null || selected ? 1.0 : 1 - tb;
      out.add(Positioned(
        left: px - sz / 2,
        top: py - sz / 2,
        width: sz,
        height: sz,
        child: IgnorePointer(
          ignoring: album != null,
          child: Opacity(
            opacity: fade.clamp(0.0, 1.0),
            child: GestureDetector(
              onTap: () => _openAlbum(al),
              child: Transform.rotate(
                angle: (1 - pt) * 1.6 * (i.isEven ? 1 : -1),
                child: Stack(children: [
                  Positioned.fill(child: AlbumArt(al, circle: true, shadow: true)),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        margin: EdgeInsets.only(bottom: sz * .08),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: Colors.black.o(.6), borderRadius: BorderRadius.circular(10)),
                        child: Text(al.title, style: body(9.5, weight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ));
    }
    if (album != null) out.addAll(_trackPetals(s, tb, cx, cy, base));
    return out;
  }

  List<Widget> _trackPetals(Size s, double tb, double cx, double cy, double base) {
    final al = album!;
    final n = al.tracks.length;
    final rad = base * .43;
    final out = <Widget>[];
    for (var i = 0; i < n; i++) {
      final ang = -math.pi / 2 + i * math.pi * 2 / n;
      final tt = Curves.elasticOut.transform(ivl(tb, .35 + i * .05, .95));
      final r = lerpD(0, rad, tt);
      final sz = base * .095;
      final sel = pick == i;
      out.add(Positioned(
        left: cx + math.cos(ang) * r - sz / 2,
        top: cy + math.sin(ang) * r - sz / 2,
        width: sz,
        height: sz,
        child: Opacity(
          opacity: clamp01(tt),
          child: GestureDetector(
            onTap: () => setState(() => pick = pick == i ? -1 : i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              transform: Matrix4.diagonal3Values(sel ? 1.35 : 1, sel ? 1.35 : 1, 1),
              transformAlignment: Alignment.center,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: sel ? al.palette[1] : Colors.white.o(.18),
                border: Border.all(color: Colors.white.o(.8), width: 1.2),
              ),
              child: Text('${i + 1}', style: body(sz * .4, weight: FontWeight.w700, color: sel ? Colors.black : Colors.white)),
            ),
          ),
        ),
      ));
    }
    out.add(Positioned(
      left: 20,
      right: 20,
      bottom: 18,
      child: Opacity(
        opacity: clamp01(ivl(tb, .6, 1)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(color: Colors.black.o(.35), borderRadius: BorderRadius.circular(16)),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Row(
              key: ValueKey(pick),
              children: [
                if (pick >= 0) PlayingBars(color: al.palette[1], size: 16) else Icon(Icons.touch_app, size: 16, color: Colors.white.o(.6)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    pick >= 0 ? al.tracks[pick].title : 'Toque num ponto para escolher a faixa',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(13.5, weight: FontWeight.w700),
                  ),
                ),
                if (pick >= 0) Text(al.tracks[pick].duration, style: mono(12, color: Colors.white.o(.7))),
              ],
            ),
          ),
        ),
      ),
    ));
    return out;
  }
}
