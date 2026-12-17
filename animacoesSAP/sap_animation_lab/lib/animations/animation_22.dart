import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 22 · Livro de Páginas
/// Cada artista é uma página e cada álbum um capítulo. A página vira em torno da lombada
/// (perspectiva) com sombra dinâmica sobre a página de baixo.
class Animation22 extends StatefulWidget {
  const Animation22({super.key});

  @override
  State<Animation22> createState() => _Animation22State();
}

const _paper = Color(0xFFF4EBD9);
const _ink = Color(0xFF2B1D10);

class _Animation22State extends State<Animation22> with SingleTickerProviderStateMixin {
  late final AnimationController turn = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
  int ai = 0;
  Album? album;
  int playing = -1;
  Widget? under;
  Widget? turning;
  bool forward = true;

  bool get busy => turning != null;

  Future<void> _turn({required Widget fromPage, required Widget toPage, required bool fwd, required VoidCallback commit}) async {
    if (busy) return;
    setState(() {
      forward = fwd;
      if (fwd) {
        turning = fromPage;
        under = toPage;
      } else {
        turning = toPage;
        under = fromPage;
      }
    });
    await turn.forward(from: 0);
    if (!mounted) return;
    setState(() {
      commit();
      turning = null;
      under = null;
    });
  }

  void _nextArtist(int d) {
    final n = ai + d;
    if (n < 0 || n >= kArtists.length || busy) return;
    _turn(fromPage: _artistPage(ai), toPage: _artistPage(n), fwd: d > 0, commit: () => ai = n);
  }

  void _openAlbum(Album al) {
    _turn(fromPage: _artistPage(ai), toPage: _albumPage(al), fwd: true, commit: () {
      album = al;
      playing = -1;
    });
  }

  void _closeAlbum() {
    _turn(fromPage: _albumPage(album!), toPage: _artistPage(ai), fwd: false, commit: () => album = null);
  }

  @override
  void dispose() {
    turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: bgGradient([const Color(0xFF241A12), const Color(0xFF0F0A06)]),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: (d) {
                final v = d.velocity.pixelsPerSecond.dx;
                if (v < -350) {
                  if (album == null) _nextArtist(1);
                } else if (v > 350) {
                  if (album != null) {
                    _closeAlbum();
                  } else {
                    _nextArtist(-1);
                  }
                }
              },
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(6), right: Radius.circular(16)),
                child: Stack(
                  children: [
                    Positioned.fill(child: ColoredBox(color: _paper)),
                    if (!busy) Positioned.fill(child: album == null ? _artistPage(ai) : _albumPage(album!)),
                    if (busy) ...[
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: turn,
                          builder: (context, child) {
                            final open = forward ? turn.value : 1 - turn.value;
                            return Stack(fit: StackFit.expand, children: [
                              child!,
                              IgnorePointer(child: ColoredBox(color: Colors.black.o(.38 * (1 - Curves.easeOut.transform(open))))),
                            ]);
                          },
                          child: under!,
                        ),
                      ),
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: turn,
                          builder: (context, child) {
                            final open = Curves.easeInOutCubic.transform(forward ? turn.value : 1 - turn.value);
                            final ang = -open * math.pi;
                            final showBack = ang < -math.pi / 2;
                            return Transform(
                              alignment: Alignment.centerLeft,
                              transform: persp(.0011)..rotateY(ang),
                              child: showBack
                                  ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: _backOfPage())
                                  : Stack(fit: StackFit.expand, children: [
                                      child!,
                                      IgnorePointer(child: ColoredBox(color: Colors.black.o(.45 * ivl(open, .1, .5)))),
                                    ]),
                            );
                          },
                          child: turning!,
                        ),
                      ),
                    ],
                    // lombada
                    Positioned(left: 0, top: 0, bottom: 0, width: 14, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.o(.35), Colors.transparent]))))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(height: 40, child: _nav()),
        ],
      ),
    );
  }

  Widget _nav() => LayoutBuilder(builder: (context, c) => _navBar(c.maxWidth < 300));

  Widget _navBar(bool compact) {
    final a = kArtists[ai];
    if (album != null) {
      return Row(children: [
        _chip(Icons.arrow_back, compact ? 'Voltar' : 'Voltar ao artista', _closeAlbum),
        const SizedBox(width: 8),
        Expanded(child: Text(album!.title, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right, style: serif(13, italic: true, color: Colors.white.o(.6)))),
      ]);
    }
    return Row(children: [
      _chip(Icons.chevron_left, compact ? '' : 'Anterior', ai > 0 ? () => _nextArtist(-1) : null),
      const Spacer(),
      Text('${ai + 1} / ${kArtists.length}', style: mono(12, color: Colors.white.o(.6))),
      const Spacer(),
      _chip(Icons.chevron_right, compact ? '' : 'Próxima', ai < kArtists.length - 1 ? () => _nextArtist(1) : null, trailing: true, color: a.color),
    ]);
  }

  Widget _chip(IconData i, String t, VoidCallback? f, {bool trailing = false, Color? color}) => Pressable(
        onTap: f,
        child: Opacity(
          opacity: f == null ? .3 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.o(.1), borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (!trailing) Icon(i, size: 18),
              if (t.isNotEmpty) Text(t, style: body(12.5, weight: FontWeight.w700)),
              if (trailing) Icon(i, size: 18),
            ]),
          ),
        ),
      );

  Widget _backOfPage() => Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: [const Color(0xFFE9DEC6), _paper])),
        child: CustomPaint(painter: _LinesPainter()),
      );

  Widget _artistPage(int i) {
    final a = kArtists[i];
    return Container(
      color: _paper,
      padding: const EdgeInsets.fromLTRB(26, 18, 18, 14),
      child: LayoutBuilder(builder: (context, c) {
        final art = math.min(c.maxWidth * .56, c.maxHeight * .3);
        return SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('CAPÍTULO ${(i + 1).toString().padLeft(2, '0')}', style: mono(10.5, color: _ink.o(.55), weight: FontWeight.w700, spacing: 1.5)),
              const Spacer(),
              Text(a.city, style: serif(12, italic: true, color: _ink.o(.6))),
            ]),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.o(.25), blurRadius: 8, offset: const Offset(2, 4))]),
                child: ArtistArt(a, size: art, radius: 0),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${a.listenersLabel}', style: condensed(34, color: a.color)),
                  Text('ouvintes / mês', style: body(11, color: _ink.o(.6))),
                  const SizedBox(height: 4),
                  Text(a.genre, style: body(12, color: _ink, weight: FontWeight.w700)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Text(a.name, style: serif(c.maxWidth < 280 ? 22 : 27, color: _ink, height: 1.1)),
            const SizedBox(height: 4),
            Text('“${a.tagline}”', style: serif(14, italic: true, color: _ink.o(.75))),
            const SizedBox(height: 14),
            Text('ÍNDICE DE ÁLBUNS', style: mono(10.5, color: _ink.o(.55), weight: FontWeight.w700, spacing: 1.5)),
            const Divider(color: _ink, height: 12, thickness: 1),
            Column(
                children: [
                  for (final al in a.albums)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openAlbum(al),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(children: [
                          AlbumArt(al, size: 36, radius: 2),
                          const SizedBox(width: 10),
                          Flexible(child: Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: serif(15, color: _ink))),
                          const SizedBox(width: 6),
                          Expanded(child: LayoutBuilder(builder: (context, c) => Text('.' * (c.maxWidth / 4).floor(), maxLines: 1, softWrap: false, overflow: TextOverflow.clip, style: body(12, color: _ink.o(.4))))),
                          Text('${al.year}', style: mono(12, color: _ink, weight: FontWeight.w700)),
                        ]),
                      ),
                    ),
                ],
              ),
            Align(alignment: Alignment.centerRight, child: Text('${i + 1}', style: serif(13, italic: true, color: _ink.o(.5)))),
          ],
        ));
      }),
    );
  }

  Widget _albumPage(Album al) {
    return StatefulBuilder(builder: (context, setS) {
      return Container(
        color: _paper,
        padding: const EdgeInsets.fromLTRB(26, 18, 18, 14),
        child: LayoutBuilder(builder: (context, c) {
          final art = math.min(c.maxWidth * .4, c.maxHeight * .22);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${al.artist.name.toUpperCase()} · ${al.year}', style: mono(10.5, color: _ink.o(.55), weight: FontWeight.w700, spacing: 1.2)),
              const SizedBox(height: 10),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.o(.25), blurRadius: 8, offset: const Offset(2, 4))]),
                  child: AlbumArt(al, size: art, radius: 0),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(al.title, style: serif(22, color: _ink, height: 1.1)), const SizedBox(height: 4), Text('${al.tracks.length} faixas · ${al.totalLabel}', style: serif(13, italic: true, color: _ink.o(.7)))])),
              ]),
              const SizedBox(height: 14),
              Text('FAIXAS', style: mono(10.5, color: _ink.o(.55), weight: FontWeight.w700, spacing: 1.5)),
              const Divider(color: _ink, height: 12, thickness: 1),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: al.tracks.length,
                  itemBuilder: (context, i) {
                    final t = al.tracks[i];
                    final on = playing == i;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() => playing = on ? -1 : i);
                        setS(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        decoration: BoxDecoration(color: on ? al.palette[1].o(.35) : Colors.transparent, border: Border(bottom: BorderSide(color: _ink.o(.12)))),
                        child: Row(children: [
                          SizedBox(width: 26, child: on ? Icon(Icons.play_arrow, size: 16, color: _ink) : Text('${t.number}.', style: serif(13, italic: true, color: _ink.o(.6)))),
                          Expanded(child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: serif(14.5, color: _ink))),
                          Text(t.duration, style: mono(11, color: _ink.o(.6))),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      );
    });
  }
}

class _LinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _ink.o(.06)
      ..strokeWidth = 1;
    for (var y = 40.0; y < size.height; y += 22) {
      canvas.drawLine(Offset(24, y), Offset(size.width - 18, y), p);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => false;
}
