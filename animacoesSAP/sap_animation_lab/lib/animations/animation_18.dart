import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 18 · Pilha de Folhas
/// Cada nível é uma folha que sobe e empurra a anterior para trás (escala, cantos e
/// escurecimento). As folhas acompanham o dedo ao serem arrastadas para baixo.
class Animation18 extends StatefulWidget {
  const Animation18({super.key});

  @override
  State<Animation18> createState() => _Animation18State();
}

class _Animation18State extends State<Animation18> with TickerProviderStateMixin {
  late final AnimationController s1 = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final AnimationController s2 = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  Artist? artist;
  Album? album;
  int playing = -1;

  @override
  void dispose() {
    s1.dispose();
    s2.dispose();
    super.dispose();
  }

  void _openArtist(Artist a) {
    setState(() => artist = a);
    s1.animateTo(1, curve: Curves.easeOutCubic);
  }

  void _openAlbum(Album a) {
    setState(() {
      album = a;
      playing = -1;
    });
    s2.animateTo(1, curve: Curves.easeOutCubic);
  }

  Future<void> _close2() async {
    await s2.animateTo(0, curve: Curves.easeInCubic, duration: const Duration(milliseconds: 380));
    if (mounted) setState(() => album = null);
  }

  Future<void> _close1() async {
    await s1.animateTo(0, curve: Curves.easeInCubic, duration: const Duration(milliseconds: 420));
    if (mounted) setState(() => artist = null);
  }

  void _dragEnd(AnimationController c, double vy, VoidCallback close) {
    if (vy > 700 || (c.value < .6 && vy > -300)) {
      close();
    } else {
      c.animateTo(1, curve: Curves.easeOutCubic, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final top1 = 44.0, top2 = 92.0;
      return Container(
        color: Colors.black,
        child: AnimatedBuilder(
          animation: Listenable.merge([s1, s2]),
          builder: (context, _) {
            final e1 = s1.value, e2 = s2.value;
            return Stack(
              children: [
                // base
                Positioned.fill(
                  child: Transform.scale(
                    scale: 1 - .09 * e1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26 * e1),
                      child: Stack(fit: StackFit.expand, children: [
                        _base(),
                        IgnorePointer(child: ColoredBox(color: Colors.black.o(.55 * e1))),
                      ]),
                    ),
                  ),
                ),
                if (artist != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: lerpD(h, top1, e1),
                    height: h - top1,
                    child: Transform.scale(
                      scale: 1 - .05 * e2,
                      alignment: Alignment.topCenter,
                      child: _sheet(
                        artist!.dark,
                        e2,
                        _artistSheet(artist!, h - top1),
                        (d) => s1.value -= d / (h - top1),
                        (v) => _dragEnd(s1, v, _close1),
                      ),
                    ),
                  ),
                if (album != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: lerpD(h, top2, e2),
                    height: h - top2,
                    child: _sheet(
                      album!.dark,
                      0,
                      _albumSheet(album!, w, h - top2),
                      (d) => s2.value -= d / (h - top2),
                      (v) => _dragEnd(s2, v, _close2),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    });
  }

  Widget _sheet(Color c, double dim, Widget child, void Function(double) onDrag, void Function(double) onEnd) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(c, Colors.white, .08)!, c]),
        boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 24, offset: const Offset(0, -6))],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: Stack(children: [
          Column(children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (d) => onDrag(d.delta.dy),
              onVerticalDragEnd: (d) => onEnd(d.velocity.pixelsPerSecond.dy),
              child: SizedBox(
                height: 28,
                width: double.infinity,
                child: Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: Colors.white.o(.4), borderRadius: BorderRadius.circular(3)))),
              ),
            ),
            Expanded(child: child),
          ]),
          IgnorePointer(child: ColoredBox(color: Colors.black.o(.5 * dim), child: const SizedBox.expand())),
        ]),
      ),
    );
  }

  Widget _base() => Container(
        color: const Color(0xFF111118),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 2), child: Text('Artistas', style: display(24))),
            Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: Text('Cada toque empilha uma nova folha', style: body(12.5, color: Colors.white.o(.55)))),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                itemCount: kArtists.length,
                itemBuilder: (context, i) {
                  final a = kArtists[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Pressable(
                      onTap: () => _openArtist(a),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.o(.06), borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          ArtistArt(a, size: 54, circle: true),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(15, weight: FontWeight.w700)), Text('${a.genre} · ${a.listenersLabel} ouvintes', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.55)))])),
                          Icon(Icons.chevron_right, color: Colors.white.o(.4)),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  Widget _artistSheet(Artist a, double h) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(children: [
              ArtistArt(a, size: 72, radius: 18, shadow: true),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(18, height: 1.1)), const SizedBox(height: 3), Text(a.tagline, maxLines: 2, overflow: TextOverflow.ellipsis, style: serif(13, italic: true, color: Colors.white.o(.75)))])),
            ]),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 6), child: Text('ÁLBUNS', style: mono(11, color: a.palette[1], weight: FontWeight.w700, spacing: 2))),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              itemCount: a.albums.length,
              itemBuilder: (context, i) {
                final al = a.albums[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Pressable(
                    onTap: () => _openAlbum(al),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.o(.08), borderRadius: BorderRadius.circular(18)),
                      child: Row(children: [
                        AlbumArt(al, size: 70, radius: 12),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(15, weight: FontWeight.w700)), const SizedBox(height: 2), Text('${al.year} · ${al.tracks.length} faixas · ${al.totalLabel}', style: body(11.5, color: Colors.white.o(.6)))])),
                        Icon(Icons.chevron_right, color: Colors.white.o(.4)),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );

  Widget _albumSheet(Album al, double w, double h) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Row(children: [
              AlbumArt(al, size: 96, radius: 14, shadow: true),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(al.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(18, height: 1.1)), const SizedBox(height: 4), Text(al.artist.name, style: body(13, color: Colors.white.o(.75))), Text('${al.year} · ${al.totalLabel}', style: body(12, color: Colors.white.o(.55)))])),
            ]),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              itemCount: al.tracks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, i) => TrackRow(track: al.tracks[i], accent: al.palette[1], playing: playing == i, onTap: () => setState(() => playing = playing == i ? -1 : i)),
            ),
          ),
        ],
      );
}
