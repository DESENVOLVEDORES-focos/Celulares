import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 01 · Roda 3D de Capas
/// Anel em perspectiva (Matrix4) controlado por SnapScroll. Ao escolher, a roda
/// gira, se dissolve e uma nova roda surge com o próximo nível.
class Animation01 extends StatefulWidget {
  const Animation01({super.key});

  @override
  State<Animation01> createState() => _Animation01State();
}

class _Animation01State extends State<Animation01> with SingleTickerProviderStateMixin {
  int level = 0;
  Artist? artist;
  Album? album;
  int focus = 0;
  int playing = -1;
  int snapKey = 0;
  bool busy = false;
  final ctl = SnapController();
  late final AnimationController fx =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 460));

  @override
  void dispose() {
    fx.dispose();
    super.dispose();
  }

  int get count => level == 0 ? kArtists.length : (artist?.albums.length ?? 1);

  Color get accent {
    if (level == 0) return kArtists[focus.clamp(0, kArtists.length - 1)].color;
    if (level == 1) return artist!.albums[focus.clamp(0, artist!.albums.length - 1)].color;
    return album!.color;
  }

  Future<void> _swap(VoidCallback change) async {
    if (busy) return;
    busy = true;
    await fx.forward();
    if (!mounted) return;
    setState(() {
      change();
      snapKey++;
      focus = 0;
    });
    await fx.reverse();
    busy = false;
  }

  void _open(int i) {
    if (level == 0) {
      _swap(() {
        artist = kArtists[i];
        level = 1;
      });
    } else if (level == 1) {
      _swap(() {
        album = artist!.albums[i];
        level = 2;
        playing = -1;
      });
    }
  }

  void _back() {
    if (level == 1) {
      _swap(() {
        level = 0;
        artist = null;
      });
    } else if (level == 2) {
      _swap(() {
        level = 1;
        album = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 700),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -.2),
                  radius: 1.1,
                  colors: [Color.lerp(accent, Colors.black, .55)!, const Color(0xFF08080C)],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: fx,
              builder: (context, _) => level == 2 ? _tracks(w, h) : _ring(w, h),
            ),
          ),
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: Row(
              children: [
                if (level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: _back), const SizedBox(width: 10)],
                Expanded(
                  child: Crumbs(
                    labels: ['Artistas', if (artist != null) artist!.name, if (album != null) album!.title],
                    onTap: (i) => i == 0 && level > 0 ? _swap(() {
                          level = 0;
                          artist = null;
                          album = null;
                        }) : _back(),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _ring(double w, double h) {
    final n = count;
    final top = 56.0;
    final infoH = 150.0;
    final avail = h - top - infoH;
    final size = math.min(w * .5, avail * .66);
    final cy = top + avail / 2;
    final radius = w * .36;
    final t = Curves.easeIn.transform(fx.value);
    return Stack(
      children: [
        Positioned.fill(
          top: top,
          bottom: infoH,
          child: SnapScroll(
            key: ValueKey('ring$snapKey'),
            count: n,
            loop: true,
            pxPerItem: w * .2,
            controller: ctl,
            onIndexChanged: (i) => setState(() => focus = i),
            builder: (context, pos) {
              final entries = <_E>[];
              for (var i = 0; i < n; i++) {
                final d = ringDelta(i, pos + t * 1.6, n);
                final th = d * math.pi * 2 / n;
                entries.add(_E(i, ringDelta(i, pos, n), th, math.cos(th)));
              }
              entries.sort((a, b) => a.z.compareTo(b.z));
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final e in entries) _item(e, w, cy - top, size, radius, t),
                ],
              );
            },
          ),
        ),
        Positioned(left: 0, right: 0, bottom: 0, height: infoH, child: _info()),
      ],
    );
  }

  Widget _item(_E e, double w, double cy, double size, double radius, double t) {
    final k = (e.z + 1) / 2;
    final s = (.52 + .48 * k) * (1 + .5 * t);
    final x = math.sin(e.th) * radius * (1 + .4 * t);
    final y = (1 - e.z) * size * .08;
    final sz = size * s;
    final op = clamp01((.3 + .7 * k) * (1 - t));
    final m = persp(.0009)..rotateY(-e.th * .55);
    final child = level == 0
        ? ArtistArt(kArtists[e.i], radius: 18, shadow: true)
        : AlbumArt(artist!.albums[e.i], radius: 18, shadow: true);
    return Positioned(
      left: w / 2 + x - sz / 2,
      top: cy + y - sz / 2,
      width: sz,
      height: sz,
      child: GestureDetector(
        onTap: () {
          if (e.d.abs() < .5) {
            _open(e.i);
          } else {
            ctl.animateTo((ctl.value + e.d).roundToDouble());
          }
        },
        child: Opacity(
          opacity: op,
          child: Transform(
            alignment: Alignment.center,
            transform: m,
            child: Stack(
              fit: StackFit.expand,
              children: [
                child,
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: Colors.black.o((1 - k) * .55),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _info() {
    final String title, sub;
    if (level == 0) {
      final a = kArtists[focus.clamp(0, kArtists.length - 1)];
      title = a.name;
      sub = '${a.genre} · ${a.city}';
    } else {
      final a = artist!.albums[focus.clamp(0, artist!.albums.length - 1)];
      title = a.title;
      sub = '${a.year} · ${a.tracks.length} faixas · ${a.totalLabel}';
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Column(
            key: ValueKey('$level-$focus'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(19)),
              const SizedBox(height: 4),
              Text(sub, style: body(12.5, color: Colors.white.o(.65))),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Pressable(
          onTap: () => _open(focus),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(30)),
            child: Text(level == 0 ? 'Abrir álbuns' : 'Ver faixas',
                style: body(13, color: ThemeData.estimateBrightnessForColor(accent) == Brightness.dark ? Colors.white : Colors.black, weight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _tracks(double w, double h) {
    final a = album!;
    final t = fx.value;
    final cover = math.min(w * .42, h * .24);
    return Opacity(
      opacity: 1 - t,
      child: Transform.scale(
        scale: 1 + .12 * t,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 58, 16, 12),
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey('cover$snapKey'),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (context, v, child) => Transform(
                  alignment: Alignment.center,
                  transform: persp()..rotateY((1 - v) * 1.4)..rotateZ((1 - v) * -.3),
                  child: Transform.scale(scale: v.clamp(.0, 1.3), child: child),
                ),
                child: AlbumArt(a, size: cover, radius: 18, shadow: true),
              ),
              const SizedBox(height: 12),
              Text(a.title, style: display(18), textAlign: TextAlign.center),
              Text('${a.artist.name} · ${a.year} · ${a.totalLabel}', style: body(12, color: Colors.white.o(.65))),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: a.tracks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, i) => StaggerIn(
                    key: ValueKey('t$snapKey-$i'),
                    index: i,
                    dx: 40,
                    dy: 0,
                    child: TrackRow(
                      track: a.tracks[i],
                      accent: a.color,
                      playing: playing == i,
                      onTap: () => setState(() => playing = playing == i ? -1 : i),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _E {
  final int i;
  final double d;
  final double th;
  final double z;
  _E(this.i, this.d, this.th, this.z);
}
