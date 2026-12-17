import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 24 · Persianas Giratórias
/// A tela é fatiada em lâminas que giram em cascata: uma face mostra o nível atual e a
/// outra o próximo. Ao avançar as lâminas giram na horizontal; ao voltar, na vertical.
class Animation24 extends StatefulWidget {
  const Animation24({super.key});

  @override
  State<Animation24> createState() => _Animation24State();
}

class _St {
  final int level;
  final Artist? artist;
  final Album? album;
  const _St(this.level, this.artist, this.album);
}

class _Animation24State extends State<Animation24> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  _St from = const _St(0, null, null);
  _St to = const _St(0, null, null);
  bool forward = true;
  int playing = -1;
  bool anim = false;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _go(_St next, bool fwd) async {
    if (anim) return;
    setState(() {
      from = to;
      to = next;
      forward = fwd;
      anim = true;
      playing = -1;
    });
    await c.forward(from: 0);
    if (mounted) setState(() => anim = false);
  }

  void _back() {
    if (to.level == 2) {
      _go(_St(1, to.artist, null), false);
    } else if (to.level == 1) {
      _go(const _St(0, null, null), false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Container(
        color: const Color(0xFF0B0D12),
        child: anim ? _slats(w, h) : _content(to),
      );
    });
  }

  Widget _slats(double w, double h) {
    final vertical = !forward; // voltar = lâminas verticais
    final n = vertical ? 6 : 8;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        return IgnorePointer(
          child: Stack(
            children: [
              for (var i = 0; i < n; i++) _slat(i, n, w, h, vertical),
            ],
          ),
        );
      },
    );
  }

  Widget _slat(int i, int n, double w, double h, bool vertical) {
    final order = forward ? i : n - 1 - i;
    final delay = order / n * .45;
    final p = Curves.easeInOutCubic.transform(ivl(c.value, delay, delay + .55));
    final ang = p * math.pi;
    final back = ang > math.pi / 2;
    final st = back ? to : from;
    final align = vertical ? Alignment(-1 + 2 * i / (n - 1), 0) : Alignment(0, -1 + 2 * i / (n - 1));
    final piece = ClipRect(
      child: OverflowBox(
        alignment: align,
        minWidth: w,
        maxWidth: w,
        minHeight: h,
        maxHeight: h,
        child: SizedBox(width: w, height: h, child: _content(st)),
      ),
    );
    final shade = math.sin(ang).abs() * .55;
    Widget face = Stack(fit: StackFit.expand, children: [piece, ColoredBox(color: Colors.black.o(shade))]);
    if (back) {
      face = Transform(alignment: Alignment.center, transform: vertical ? Matrix4.rotationY(math.pi) : Matrix4.rotationX(math.pi), child: face);
    }
    final m = persp(.0009);
    if (vertical) {
      m.rotateY(ang);
    } else {
      m.rotateX(ang);
    }
    return Positioned(
      left: vertical ? w / n * i : 0,
      top: vertical ? 0 : h / n * i,
      width: vertical ? w / n + .6 : w,
      height: vertical ? h : h / n + .6,
      child: Transform(alignment: Alignment.center, transform: m, child: face),
    );
  }

  // ---------------------------------------------------------------- conteúdo
  Widget _content(_St st) {
    if (st.level == 0) return _artists();
    if (st.level == 1) return _albums(st.artist!);
    return _tracks(st.album!);
  }

  Widget _top(String title, String sub, {bool back = false}) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
        child: Row(children: [
          if (back) ...[RoundBtn(icon: Icons.arrow_back, size: 38, onTap: _back), const SizedBox(width: 10)],
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(18)), Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: Colors.white.o(.6)))])),
        ]),
      );

  Widget _artists() => Column(
        children: [
          _top('Artistas', 'As lâminas giram na horizontal ao avançar'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(children: [
                for (final a in kArtists)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: GestureDetector(
                        onTap: () => _go(_St(1, a, null), true),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(fit: StackFit.expand, children: [
                            ArtistArt(a, radius: 0),
                            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Colors.black.o(.8), Colors.black.o(.1)]))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(children: [
                                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(13)), Text(a.genre, maxLines: 1, style: body(10.5, color: Colors.white.o(.7)))])),
                                const Icon(Icons.chevron_right, size: 20),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ],
      );

  Widget _albums(Artist a) => Container(
        decoration: bgGradient([Color.lerp(a.color, Colors.black, .72)!, const Color(0xFF0B0D12)]),
        child: Column(children: [
          _top(a.name, a.tagline, back: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(children: [
                for (final al in a.albums)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: GestureDetector(
                        onTap: () => _go(_St(2, a, al), true),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(fit: StackFit.expand, children: [
                            AlbumArt(al, radius: 0),
                            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.85)]))),
                            Positioned(left: 16, right: 16, bottom: 12, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(17))), Text('${al.year}', style: mono(12, color: al.palette[1], weight: FontWeight.w700))])),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      );

  Widget _tracks(Album al) => Container(
        decoration: bgGradient([Color.lerp(al.color, Colors.black, .65)!, al.dark]),
        child: Column(children: [
          _top(al.title, '${al.artist.name} · ${al.year}', back: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              AlbumArt(al, size: 64, radius: 12, shadow: true),
              const SizedBox(width: 12),
              Text('${al.tracks.length} faixas · ${al.totalLabel}', style: body(13, color: Colors.white.o(.75))),
            ]),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(children: [
                for (var i = 0; i < al.tracks.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: SizedBox.expand(
                        child: TrackRow(
                          track: al.tracks[i],
                          accent: al.palette[1],
                          playing: playing == i,
                          onTap: () => setState(() => playing = playing == i ? -1 : i),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      );
}
