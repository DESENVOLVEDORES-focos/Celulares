import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 03 · Luva do Disco
/// O artista é uma luva (sleeve). Ao abri-la, os álbuns deslizam para fora, escalonados
/// como abas. O álbum escolhido sobe e a luva desce, revelando o tracklist.
class Animation03 extends StatefulWidget {
  const Animation03({super.key});

  @override
  State<Animation03> createState() => _Animation03State();
}

class _Animation03State extends State<Animation03> with TickerProviderStateMixin {
  late final AnimationController open =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController pickC =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  final PageController pc = PageController(viewportFraction: .7);
  int page = 0;
  Artist? artist;
  Album? album;
  int playing = -1;

  @override
  void dispose() {
    open.dispose();
    pickC.dispose();
    pc.dispose();
    super.dispose();
  }

  Future<void> _openSleeve() async {
    setState(() => artist = kArtists[page]);
    await open.forward(from: 0);
  }

  Future<void> _pickAlbum(Album a) async {
    setState(() {
      album = a;
      playing = -1;
    });
    await pickC.forward(from: 0);
  }

  Future<void> _back() async {
    if (album != null) {
      await pickC.reverse();
      if (mounted) setState(() => album = null);
    } else if (artist != null) {
      await open.reverse();
      if (mounted) {
        pc.jumpToPage(kArtists.indexOf(artist!));
        setState(() => artist = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final S = math.min(w * .66, h * .35);
      final y0 = h * .46;
      return Container(
        decoration: bgGradient([const Color(0xFF1B1530), const Color(0xFF0B0B10)]),
        child: Stack(
          children: [
            Positioned(
              top: 18,
              left: 18,
              right: 18,
              child: Row(
                children: [
                  if (artist != null) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _back), const SizedBox(width: 10)],
                  Expanded(
                    child: Text(
                      album != null ? album!.title : artist != null ? artist!.name : 'Escolha uma luva',
                      style: display(artist == null ? 16 : 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (artist == null) _browser(w, h, S, y0) else _opened(w, h, S, y0),
          ],
        ),
      );
    });
  }

  Widget _browser(double w, double h, double S, double y0) {
    return Stack(children: [
      Positioned(
        left: 0,
        right: 0,
        top: y0,
        height: S,
        child: PageView.builder(
          controller: pc,
          itemCount: kArtists.length,
          onPageChanged: (i) => setState(() => page = i),
          itemBuilder: (context, i) => AnimatedBuilder(
            animation: pc,
            builder: (context, _) {
              final cur = pc.hasClients && pc.position.haveDimensions ? (pc.page ?? page.toDouble()) : page.toDouble();
              final d = (i - cur).abs().clamp(0.0, 1.0);
              return Center(
                child: Transform.scale(
                  scale: 1 - .22 * d,
                  child: Opacity(
                    opacity: 1 - .5 * d,
                    child: GestureDetector(
                      onTap: i == page ? _openSleeve : () => pc.animateToPage(i, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic),
                      child: _sleeve(kArtists[i], S, 0),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: y0 + S + 18,
        child: Column(
          children: [
            Text(kArtists[page].genre, style: body(13, color: Colors.white.o(.6))),
            const SizedBox(height: 10),
            Pressable(
              onTap: _openSleeve,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(color: kArtists[page].color, borderRadius: BorderRadius.circular(30)),
                child: Text('Abrir luva', style: body(13, color: Colors.black, weight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  /// A luva: arte do artista com uma "boca" de bolso desenhada na parte de cima.
  Widget _sleeve(Artist a, double S, double lift) {
    return SizedBox(
      width: S,
      height: S,
      child: Stack(
        children: [
          Positioned.fill(child: ArtistArt(a, radius: 6, shadow: true)),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: S * .09,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                color: Colors.black.o(.35),
              ),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 12,
            child: Text(a.name, style: display(S * .075, weight: FontWeight.w800), maxLines: 2),
          ),
        ],
      ),
    );
  }

  Widget _opened(double w, double h, double S, double y0) {
    final a = artist!;
    return AnimatedBuilder(
      animation: Listenable.merge([open, pickC]),
      builder: (context, _) {
        final to = Curves.easeOutCubic.transform(open.value);
        final tp = Curves.easeInOutCubic.transform(pickC.value);
        final left = (w - S) / 2;
        final children = <Widget>[];
        // álbuns (atrás -> frente). Álbum i desliza (i+1)*lift para cima.
        final n = a.albums.length;
        for (var k = n - 1; k >= 0; k--) {
          final al = a.albums[k];
          final stagger = Curves.easeOutBack.transform(ivl(open.value, k * .12, .6 + k * .12));
          final lift = S * (.26 * (k + 1)) * stagger;
          final selected = album == al;
          final dy = selected ? lerpD(y0 - lift, 74, tp) : y0 - lift + (album != null ? (h - (y0 - lift) + 30) * tp : 0);
          final size = selected ? lerpD(S * .92, math.min(w * .4, S * .62), tp) : S * .92;
          final dx = selected ? lerpD((w - S * .92) / 2, 18, tp) : (w - S * .92) / 2;
          children.add(Positioned(
            left: dx,
            top: dy,
            width: size,
            height: size,
            child: GestureDetector(
              onTap: album == null ? () => _pickAlbum(al) : null,
              child: Stack(children: [
                Positioned.fill(child: AlbumArt(al, radius: 6, shadow: true)),
                if (!selected || tp < .5)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        gradient: LinearGradient(colors: [Colors.black.o(.7), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                      ),
                      child: Row(children: [
                        Expanded(child: Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(12))),
                        Text('${al.year}', style: mono(10, color: Colors.white.o(.8))),
                      ]),
                    ),
                  ),
              ]),
            ),
          ));
        }
        // luva (frente), cobre a metade inferior dos álbuns
        final sleeveDy = y0 + (album != null ? (h - y0 + 20) * tp : 0);
        children.add(Positioned(
          left: left,
          top: sleeveDy,
          width: S,
          height: S,
          child: IgnorePointer(
            child: Opacity(
              opacity: 1 - tp,
              child: Transform.scale(scale: 1 + .02 * math.sin(to * math.pi), child: _sleeve(a, S, 0)),
            ),
          ),
        ));
        if (album != null) children.add(_trackList(w, h, S, tp));
        return Stack(children: children);
      },
    );
  }

  Widget _trackList(double w, double h, double S, double tp) {
    final al = album!;
    final coverSz = math.min(w * .4, S * .62);
    return Positioned(
      left: 16,
      right: 16,
      top: 74,
      bottom: 12,
      child: Opacity(
        opacity: ivl(tp, .4, 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              SizedBox(width: coverSz),
              const SizedBox(width: 14),
              Expanded(
                child: SizedBox(
                  height: coverSz,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${al.year}', style: mono(12, color: al.palette[1])),
                      const SizedBox(height: 4),
                      Text('${al.tracks.length} faixas', style: body(15, weight: FontWeight.w700)),
                      Text(al.totalLabel, style: body(12, color: Colors.white.o(.6))),
                    ],
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: al.tracks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, i) => StaggerIn(
                  index: i,
                  child: TrackRow(
                    track: al.tracks[i],
                    accent: al.palette[1],
                    playing: playing == i,
                    onTap: () => setState(() => playing = playing == i ? -1 : i),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
