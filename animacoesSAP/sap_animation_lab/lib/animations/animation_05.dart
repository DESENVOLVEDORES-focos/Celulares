import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 05 · Container que Expande
/// "Container transform": a camada nasce exatamente do retângulo do cartão tocado
/// (medido com GlobalKey), cresce até a tela inteira e, ao fechar, volta ao lugar.
class Animation05 extends StatefulWidget {
  const Animation05({super.key});

  @override
  State<Animation05> createState() => _Animation05State();
}

class _Layer {
  final Rect origin;
  final AnimationController c;
  final Widget thumb;
  final Widget Function(_Layer l) page;
  final double radius;
  _Layer(this.origin, this.c, this.thumb, this.page, this.radius);
}

class _Animation05State extends State<Animation05> with TickerProviderStateMixin {
  final stageKey = GlobalKey();
  final keys = <String, GlobalKey>{};
  final layers = <_Layer>[];

  GlobalKey _k(String id) => keys.putIfAbsent(id, () => GlobalKey());

  @override
  void dispose() {
    for (final l in layers) {
      l.c.dispose();
    }
    super.dispose();
  }

  void _open(String id, Widget thumb, Widget Function(_Layer l) page, {double radius = 20}) {
    final card = _k(id).currentContext?.findRenderObject() as RenderBox?;
    final stage = stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (card == null || stage == null || !card.hasSize) return;
    final tl = stage.globalToLocal(card.localToGlobal(Offset.zero));
    final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 680));
    final l = _Layer(tl & card.size, c, thumb, page, radius);
    setState(() => layers.add(l));
    c.forward();
  }

  Future<void> _close(_Layer l) async {
    await l.c.reverse();
    if (!mounted) return;
    setState(() => layers.remove(l));
    WidgetsBinding.instance.addPostFrameCallback((_) => l.c.dispose());
  }

  Widget _artistCard(Artist a) => Stack(
        fit: StackFit.expand,
        children: [
          ArtistArt(a, radius: 0),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.75)]),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(a.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(12.5, height: 1.15)),
              Text(a.genre, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10.5, color: Colors.white.o(.7))),
            ]),
          ),
        ],
      );

  Widget _albumCard(Album a) => Stack(
        fit: StackFit.expand,
        children: [
          AlbumArt(a, radius: 0),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.75)]),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 8,
            child: Text('${a.title}\n${a.year}', maxLines: 3, overflow: TextOverflow.ellipsis, style: body(12, weight: FontWeight.w700, height: 1.2)),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      return Stack(
        key: stageKey,
        children: [
          Positioned.fill(
            child: Container(
              color: const Color(0xFF0E0E14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                    child: Text('Artistas', style: display(22)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text('Toque num cartão e veja ele crescer', style: body(12.5, color: Colors.white.o(.55))),
                  ),
                  Expanded(
                    child: GridView.count(
                      padding: const EdgeInsets.all(14),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: .86,
                      children: [
                        for (final a in kArtists)
                          GestureDetector(
                            key: ValueKey(a.id),
                            onTap: () => _open('artist-${a.id}', _artistCard(a), (l) => _ArtistPage(artist: a, onClose: () => _close(l), cardKey: _k, onAlbum: (al) => _openAlbum(al))),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: SizedBox.expand(key: _k('artist-${a.id}'), child: _artistCard(a)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final l in layers) _layerWidget(l, size),
        ],
      );
    });
  }

  void _openAlbum(Album al) {
    _open('album-${al.id}', _albumCard(al), (l) => _AlbumPage(album: al, onClose: () => _close(l)), radius: 18);
  }

  Widget _layerWidget(_Layer l, Size size) {
    return AnimatedBuilder(
      key: ObjectKey(l),
      animation: l.c,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(l.c.value);
        final r = Rect.lerp(l.origin, Offset.zero & size, t)!;
        return Positioned.fromRect(
          rect: r,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(lerpD(l.radius, 0, t)),
              boxShadow: [BoxShadow(color: Colors.black.o(.5 * t), blurRadius: 30)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(lerpD(l.radius, 0, t)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(opacity: 1 - ivl(t, 0, .4), child: l.thumb),
                  Opacity(
                    opacity: ivl(t, .3, .75),
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: size.width,
                      maxWidth: size.width,
                      minHeight: size.height,
                      maxHeight: size.height,
                      child: l.page(l),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ArtistPage extends StatelessWidget {
  final Artist artist;
  final VoidCallback onClose;
  final GlobalKey Function(String) cardKey;
  final void Function(Album) onAlbum;
  const _ArtistPage({required this.artist, required this.onClose, required this.cardKey, required this.onAlbum});

  @override
  Widget build(BuildContext context) {
    final a = artist;
    return Container(
      color: a.dark,
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ArtistArt(a, radius: 0),
                DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, a.dark])),
                ),
                Positioned(top: 12, left: 12, child: RoundBtn(icon: Icons.close, size: 38, onTap: onClose, bg: Colors.black.o(.4))),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 8,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(a.name, style: display(21, height: 1.1)),
                    const SizedBox(height: 3),
                    Text('${a.genre} · ${a.city} · ${a.listenersLabel} ouvintes', style: body(12, color: Colors.white.o(.75))),
                  ]),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 2),
            child: Align(alignment: Alignment.centerLeft, child: Text('Álbuns', style: display(14))),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(14),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final al in a.albums)
                  GestureDetector(
                    onTap: () => onAlbum(al),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox.expand(
                        key: cardKey('album-${al.id}'),
                        child: Stack(fit: StackFit.expand, children: [
                          AlbumArt(al, radius: 0),
                          DecoratedBox(
                            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.75)])),
                          ),
                          Positioned(
                            left: 10,
                            right: 10,
                            bottom: 8,
                            child: Text('${al.title}\n${al.year}', maxLines: 3, overflow: TextOverflow.ellipsis, style: body(12, weight: FontWeight.w700, height: 1.2)),
                          ),
                        ]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlbumPage extends StatefulWidget {
  final Album album;
  final VoidCallback onClose;
  const _AlbumPage({required this.album, required this.onClose});

  @override
  State<_AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<_AlbumPage> {
  int playing = -1;

  @override
  Widget build(BuildContext context) {
    final al = widget.album;
    return LayoutBuilder(builder: (context, box) {
      final cover = math.min(box.maxWidth * .5, box.maxHeight * .3);
      return Container(
        decoration: bgGradient([Color.lerp(al.color, Colors.black, .55)!, al.dark]),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          children: [
            Row(children: [
              RoundBtn(icon: Icons.close, size: 38, onTap: widget.onClose, bg: Colors.black.o(.35)),
              const Spacer(),
              Text(al.artist.name, style: body(12, color: Colors.white.o(.7))),
            ]),
            const SizedBox(height: 10),
            AlbumArt(al, size: cover, radius: 14, shadow: true),
            const SizedBox(height: 12),
            Text(al.title, style: display(19), textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text('${al.year} · ${al.tracks.length} faixas · ${al.totalLabel}', style: body(12, color: Colors.white.o(.7))),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: al.tracks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, i) => StaggerIn(
                  index: i + 4,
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
      );
    });
  }
}
