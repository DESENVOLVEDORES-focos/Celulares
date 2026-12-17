import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 15 · Linha do Tempo Parallax
/// Avatares estilo "stories" escolhem o artista; a discografia vira uma linha do tempo
/// vertical com capas em paralaxe (Flow). Tocar num álbum o expande no próprio lugar.
class Animation15 extends StatefulWidget {
  const Animation15({super.key});

  @override
  State<Animation15> createState() => _Animation15State();
}

class _Animation15State extends State<Animation15> with SingleTickerProviderStateMixin {
  late final AnimationController ring = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  int sel = 0;
  int? open;
  int playing = -1;

  Artist get artist => kArtists[sel];

  @override
  void dispose() {
    ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = artist;
    final albums = [...a.albums]..sort((x, y) => x.year.compareTo(y.year));
    return Container(
      decoration: bgGradient([Color.lerp(a.color, Colors.black, .8)!, const Color(0xFF08080C)]),
      child: Column(
        children: [
          SizedBox(
            height: 104,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 4),
              itemCount: kArtists.length,
              itemBuilder: (context, i) {
                final x = kArtists[i];
                final s = i == sel;
                return Pressable(
                  onTap: () => setState(() {
                    sel = i;
                    open = null;
                    playing = -1;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(children: [
                      AnimatedBuilder(
                        animation: ring,
                        builder: (context, _) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: s ? 64 : 54,
                          height: s ? 64 : 54,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: s
                                ? SweepGradient(transform: GradientRotation(ring.value * math.pi * 2), colors: [x.palette[0], x.palette[1], Colors.white, x.palette[0]])
                                : null,
                            border: s ? null : Border.all(color: Colors.white.o(.2), width: 1.5),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF08080C)),
                            child: ArtistArt(x, circle: true),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(width: 66, child: Text(x.name.split(' ').first, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10.5, color: s ? Colors.white : Colors.white.o(.5), weight: FontWeight.w700))),
                    ]),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Row(
                key: ValueKey(a.id),
                children: [
                  Expanded(child: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(18))),
                  Text('${albums.first.year} — ${albums.last.year}', style: mono(12, color: a.palette[1], weight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned(left: 41, top: 0, bottom: 0, width: 2, child: ColoredBox(color: Colors.white.o(.12))),
                ListView.builder(
                  key: ValueKey('tl-${a.id}'),
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: albums.length,
                  itemBuilder: (context, i) => StaggerIn(
                    index: i,
                    child: _entry(context, albums[i], i),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _entry(BuildContext context, Album al, int i) {
    final isOpen = open == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 6),
              child: Row(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: isOpen ? 16 : 12,
                  height: isOpen ? 16 : 12,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: isOpen ? al.palette[1] : const Color(0xFF08080C), border: Border.all(color: al.palette[1], width: 2.5)),
                ),
                const SizedBox(width: 6),
                Text('${al.year}', style: condensed(21, color: isOpen ? al.palette[1] : Colors.white)),
              ]),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => setState(() {
                      open = isOpen ? null : i;
                      playing = -1;
                    }),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 150,
                        child: Stack(fit: StackFit.expand, children: [
                          _Parallax(child: AlbumArt(al, radius: 0)),
                          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.78)]))),
                          Positioned(
                            left: 14,
                            right: 14,
                            bottom: 12,
                            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                  Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(16)),
                                  Text('${al.tracks.length} faixas · ${al.totalLabel}', style: body(11.5, color: Colors.white.o(.75))),
                                ]),
                              ),
                              AnimatedRotation(turns: isOpen ? .5 : 0, duration: const Duration(milliseconds: 300), child: const Icon(Icons.keyboard_arrow_down)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeInOutCubic,
                    alignment: Alignment.topCenter,
                    child: isOpen
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(children: [
                              for (var k = 0; k < al.tracks.length; k++)
                                StaggerIn(
                                  index: k,
                                  dy: -8,
                                  stepMs: 45,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: TrackRow(
                                      track: al.tracks[k],
                                      accent: al.palette[1],
                                      playing: playing == k,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                      fontSize: 13,
                                      onTap: () => setState(() => playing = playing == k ? -1 : k),
                                    ),
                                  ),
                                ),
                            ]),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Imagem maior que o contêiner que se desloca conforme a posição na rolagem.
class _Parallax extends StatefulWidget {
  final Widget child;
  const _Parallax({required this.child});

  @override
  State<_Parallax> createState() => _ParallaxState();
}

class _ParallaxState extends State<_Parallax> {
  final GlobalKey bgKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    return Flow(
      delegate: _ParallaxDelegate(Scrollable.of(context), context, bgKey),
      children: [
        SizedBox(key: bgKey, height: 270, child: child),
      ],
    );
  }
}

class _ParallaxDelegate extends FlowDelegate {
  final ScrollableState scrollable;
  final BuildContext itemContext;
  final GlobalKey bgKey;
  _ParallaxDelegate(this.scrollable, this.itemContext, this.bgKey) : super(repaint: scrollable.position);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) => BoxConstraints.tightFor(width: constraints.maxWidth);

  @override
  void paintChildren(FlowPaintingContext context) {
    final sBox = scrollable.context.findRenderObject() as RenderBox;
    final iBox = itemContext.findRenderObject() as RenderBox;
    final off = iBox.localToGlobal(iBox.size.centerLeft(Offset.zero), ancestor: sBox);
    final frac = (off.dy / scrollable.position.viewportDimension).clamp(0.0, 1.0);
    final align = Alignment(0, frac * 2 - 1);
    final bgSize = (bgKey.currentContext!.findRenderObject() as RenderBox).size;
    final rect = align.inscribe(bgSize, Offset.zero & context.size);
    context.paintChild(0, transform: Matrix4.translationValues(0, rect.top, 0));
  }

  @override
  bool shouldRepaint(_ParallaxDelegate old) => scrollable != old.scrollable || itemContext != old.itemContext || bgKey != old.bgKey;
}
