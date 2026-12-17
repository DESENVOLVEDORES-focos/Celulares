import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 04 · Discos que se Reorganizam
/// Todos os discos giram o tempo todo. Cada mudança de nível reposiciona os mesmos
/// discos (AnimatedRect) e faz nascer os álbuns a partir do disco escolhido.
class Animation04 extends StatefulWidget {
  const Animation04({super.key});

  @override
  State<Animation04> createState() => _Animation04State();
}

class _Animation04State extends State<Animation04> {
  Artist? artist;
  Album? album;
  int playing = -1;
  Rect? spawnFrom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final size = Size(w, h);
      final children = <Widget>[];
      final level = artist == null ? 0 : (album == null ? 1 : 2);

      // ---- discos de artistas
      final gridRects = _artistGrid(size);
      for (var i = 0; i < kArtists.length; i++) {
        final a = kArtists[i];
        final isSel = a == artist;
        Rect r;
        double op = 1;
        if (level == 0) {
          r = gridRects[i];
        } else if (isSel) {
          final d = level == 1 ? math.min(w * .5, h * .27) : math.min(w * .22, h * .12);
          r = level == 1 ? Rect.fromCenter(center: Offset(w / 2, 90 + d / 2), width: d, height: d) : Rect.fromLTWH(w - d - 14, 62, d, d);
        } else {
          // os demais fogem para a borda inferior, pequenos
          final d = w * .1;
          final k = i < (artist != null ? kArtists.indexOf(artist!) : 0) ? i : i - 1;
          r = Rect.fromLTWH(10 + (k < 0 ? 0 : k) * (w - 20) / 7.0, h - d - 8 + (level == 2 ? 80 : 0), d, d);
          op = level == 1 ? .35 : 0;
        }
        children.add(AnimatedRect(
          key: ValueKey('artist-${a.id}'),
          rect: r,
          opacity: op,
          duration: const Duration(milliseconds: 850),
          delay: Duration(milliseconds: level == 0 ? i * 40 : (isSel ? 0 : i * 30)),
          child: GestureDetector(
            onTap: () {
              if (level == 0) {
                setState(() {
                  artist = a;
                  spawnFrom = gridRects[i];
                });
              } else if (isSel && level == 1) {
                setState(() {
                  artist = null;
                  album = null;
                });
              }
            },
            child: _disc(ArtistArt(a, radius: 0), r.width, i, level == 0 || isSel),
          ),
        ));
      }

      // ---- discos de álbuns do artista selecionado
      if (artist != null) {
        final albums = artist!.albums;
        for (var k = 0; k < albums.length; k++) {
          final al = albums[k];
          final isSel = al == album;
          Rect r;
          double op = 1;
          if (level == 1) {
            final d = math.min(w * .34, h * .17);
            final gap = (w - d * albums.length) / (albums.length + 1);
            r = Rect.fromLTWH(gap + k * (d + gap), h * .56 + (k.isEven ? 0 : 24), d, d);
          } else if (isSel) {
            final d = math.min(w * .6, h * .3);
            r = Rect.fromCenter(center: Offset(w / 2, 90 + d / 2 + 6), width: d, height: d);
          } else {
            final d = w * .13;
            r = Rect.fromLTWH(14 + k * (d + 8), 62, d, d);
            op = .8;
          }
          children.add(AnimatedRect(
            key: ValueKey('album-${al.id}'),
            rect: r,
            from: spawnFrom != null && level == 1 ? Rect.fromCenter(center: _spawnCenter(size), width: 20, height: 20) : null,
            opacity: op,
            duration: Duration(milliseconds: 800 + k * 120),
            delay: Duration(milliseconds: level == 1 ? 350 + k * 120 : 0),
            curve: Curves.easeOutBack,
            child: GestureDetector(
              onTap: () => setState(() {
                album = isSel ? null : al;
                playing = -1;
              }),
              child: _disc(AlbumArt(al, radius: 0), r.width, k + 3, true),
            ),
          ));
        }
      }

      return Container(
        decoration: bgGradient([const Color(0xFF16102B), const Color(0xFF07070B)]),
        child: Stack(
          children: [
            ...children,
            _labels(w, h, level),
            if (level == 2) _tracks(w, h),
          ],
        ),
      );
    });
  }

  Offset _spawnCenter(Size s) => Offset(s.width / 2, 90 + math.min(s.width * .5, s.height * .27) / 2);

  List<Rect> _artistGrid(Size s) {
    final cols = s.width / s.height < .8 ? 2 : 4;
    final rows = (kArtists.length / cols).ceil();
    final d = math.min(s.width / (cols + .7), (s.height - 120) / (rows + .35));
    final gx = (s.width - d * cols) / (cols + 1);
    final gapY = (((s.height - 84 - 16) - rows * d) / rows).clamp(8.0, 40.0);
    final shift = math.min(gx * .8, d * .2);
    return [
      for (var i = 0; i < kArtists.length; i++)
        Rect.fromLTWH(
          gx + (i % cols) * (d + gx) + ((i ~/ cols).isOdd ? shift / 2 : -shift / 2),
          84 + (i ~/ cols) * (d + gapY),
          d,
          d,
        ),
    ];
  }

  Widget _disc(Widget label, double size, int seed, bool spin) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.contain,
            child: Vinyl(size: 160, spinning: true, rps: .12 + (seed % 4) * .05, label: label),
          ),
        ),
      ],
    );
  }

  Widget _labels(double w, double h, int level) {
    String title, sub;
    if (level == 0) {
      title = 'Escolha um disco';
      sub = 'Toque num artista';
    } else if (level == 1) {
      title = artist!.name;
      sub = 'Toque no disco grande para voltar · ou escolha um álbum';
    } else {
      title = album!.title;
      sub = '${artist!.name} · ${album!.year}';
    }
    return Positioned(
      left: 16,
      right: level == 2 ? math.min(w * .22, h * .12) + 28 : 16.0,
      top: 14,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: Column(
          key: ValueKey(title),
          crossAxisAlignment: level == 1 ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(level == 0 ? 20 : 16)),
            const SizedBox(height: 3),
            Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.6))),
          ],
        ),
      ),
    );
  }

  Widget _tracks(double w, double h) {
    final al = album!;
    final double top = (90 + math.min(w * .6, h * .3) + 24).toDouble();
    return Positioned(
      left: 16,
      right: 16,
      top: top,
      bottom: 10,
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: al.tracks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 5),
        itemBuilder: (context, i) => StaggerIn(
          key: ValueKey('${al.id}-$i'),
          index: i,
          child: TrackRow(
            track: al.tracks[i],
            accent: al.palette[1],
            playing: playing == i,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            onTap: () => setState(() => playing = playing == i ? -1 : i),
          ),
        ),
      ),
    );
  }
}
