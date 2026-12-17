import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 11 · Acordeão de Faixas
/// Artistas são bandas empilhadas. A banda tocada se expande e revela seus álbuns; o álbum
/// tocado se expande dentro da banda e revela o tracklist. As demais se comprimem.
class Animation11 extends StatefulWidget {
  const Animation11({super.key});

  @override
  State<Animation11> createState() => _Animation11State();
}

class _Animation11State extends State<Animation11> {
  int? sel;
  int? alb;
  int playing = -1;
  static const dur = Duration(milliseconds: 700);
  static const curve = Curves.easeInOutCubic;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight, w = box.maxWidth;
      const header = 56.0;
      final area = h - header - 10;
      final thin = ((h - header - 10) / kArtists.length * .62).clamp(24.0, 34.0);
      final n = kArtists.length;
      final even = area / n;
      final selH = area - (n - 1) * thin;
      return Container(
        color: const Color(0xFF0C0C11),
        child: Column(
          children: [
            SizedBox(
              height: header,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(children: [
                  if (sel != null) ...[
                    RoundBtn(
                      icon: Icons.arrow_back,
                      size: 36,
                      onTap: () => setState(() {
                        if (alb != null) {
                          alb = null;
                        } else {
                          sel = null;
                        }
                        playing = -1;
                      }),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Crumbs(
                      labels: ['Artistas', if (sel != null) kArtists[sel!].name, if (alb != null) kArtists[sel!].albums[alb!].title],
                      size: 13,
                      onTap: (i) => setState(() {
                        if (i == 0) sel = null;
                        alb = null;
                      }),
                    ),
                  ),
                ]),
              ),
            ),
            for (var i = 0; i < n; i++)
              AnimatedContainer(
                duration: dur,
                curve: curve,
                height: sel == null ? even : (sel == i ? selH : thin),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: _band(i, sel == i, w - 20, selH),
              ),
          ],
        ),
      );
    });
  }

  Widget _band(int i, bool open, double bw, double selH) {
    final a = kArtists[i];
    return GestureDetector(
      onTap: open ? null : () => setState(() {
            sel = i;
            alb = null;
            playing = -1;
          }),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ArtistArt(a, radius: 0),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.black.o(open ? .75 : .6), Colors.black.o(open ? .55 : .1)],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              top: 0,
              height: 31,
              child: Row(children: [
                Expanded(child: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(open ? 14 : 12.5))),
                if (sel == null) Text('${a.albums.length} álbuns', style: body(11, color: Colors.white.o(.7))),
                Icon(open ? Icons.expand_less : Icons.expand_more, size: 20, color: Colors.white.o(.8)),
              ]),
            ),
            if (open)
              Positioned(
                left: 0,
                right: 0,
                top: 31,
                bottom: 0,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: selH - 34,
                  maxHeight: selH - 34,
                  minWidth: bw,
                  maxWidth: bw,
                  child: _albums(a, selH - 34, bw),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _albums(Artist a, double ch, double bw) {
    const compact = 54.0, gap = 6.0;
    final n = a.albums.length;
    final normal = ((ch - 10 - gap * (n - 1)) / n).clamp(52.0, 150.0);
    final selected = math.max(130.0, ch - 10 - compact * (n - 1) - gap * (n - 1));
    return SingleChildScrollView(
      child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
      child: Column(
        children: [
          for (var k = 0; k < n; k++)
            AnimatedContainer(
              duration: dur,
              curve: curve,
              height: alb == null ? normal : (alb == k ? selected : compact),
              margin: EdgeInsets.only(bottom: k == n - 1 ? 0 : gap),
              child: _albumRow(a.albums[k], k, alb == k, selected, bw - 20),
            ),
        ],
      ),
    ));
  }

  Widget _albumRow(Album al, int k, bool open, double fullH, double rw) {
    return GestureDetector(
      onTap: open ? null : () => setState(() {
            alb = k;
            playing = -1;
          }),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(color: Colors.black.o(.38), border: Border.all(color: Colors.white.o(.12)), borderRadius: BorderRadius.circular(14)),
          child: Stack(children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 54,
              child: LayoutBuilder(builder: (context, c) {
                // enquanto a linha é grande, o título fica alinhado ao topo
                return Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(children: [
                    AlbumArt(al, size: 42, radius: 8),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, weight: FontWeight.w700)),
                        Text('${al.year} · ${al.tracks.length} faixas · ${al.totalLabel}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11, color: Colors.white.o(.65))),
                      ]),
                    ),
                    Icon(open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.white.o(.7)),
                  ]),
                );
              }),
            ),
            if (open)
              Positioned(
                left: 0,
                right: 0,
                top: 54,
                bottom: 0,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: fullH - 54,
                  maxHeight: fullH - 54,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                    itemCount: al.tracks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, i) => StaggerIn(
                      index: i + 3,
                      dy: 0,
                      dx: 30,
                      child: TrackRow(
                        track: al.tracks[i],
                        accent: al.palette[1],
                        playing: playing == i,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        fontSize: 13,
                        onTap: () => setState(() => playing = playing == i ? -1 : i),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
