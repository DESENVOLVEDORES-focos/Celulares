import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 13 · Cubo de Telas
/// Um cubo de verdade: quatro faces (artistas, álbuns, músicas e player). O cubo gira
/// seguindo o dedo; ao soltar ele encaixa na face mais próxima.
class Animation13 extends StatefulWidget {
  const Animation13({super.key});

  @override
  State<Animation13> createState() => _Animation13State();
}

class _Animation13State extends State<Animation13> with TickerProviderStateMixin {
  late final AnimationController rot =
      AnimationController(vsync: this, lowerBound: 0, upperBound: 3, duration: const Duration(milliseconds: 700));
  late final AnimationController prog = AnimationController(vsync: this, duration: const Duration(seconds: 40));
  int reach = 0;
  Artist? artist;
  Album? album;
  int track = 0;
  bool playing = true;

  @override
  void initState() {
    super.initState();
    prog.addStatusListener((s) {
      if (s == AnimationStatus.completed && album != null) {
        setState(() => track = (track + 1) % album!.tracks.length);
        prog.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    rot.dispose();
    prog.dispose();
    super.dispose();
  }

  void _goTo(int face) {
    rot.animateTo(face.toDouble(), duration: const Duration(milliseconds: 750), curve: Curves.easeInOutCubic);
  }

  void _pickArtist(Artist a) {
    setState(() {
      artist = a;
      album = null;
      reach = 1;
    });
    prog.stop();
    _goTo(1);
  }

  void _pickAlbum(Album a) {
    setState(() {
      album = a;
      reach = 2;
    });
    prog.stop();
    _goTo(2);
  }

  void _pickTrack(int i) {
    setState(() {
      track = i;
      reach = 3;
      playing = true;
    });
    prog.forward(from: 0);
    _goTo(3);
  }

  void _togglePlay() {
    setState(() => playing = !playing);
    if (playing) {
      prog.forward();
    } else {
      prog.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Container(
        color: const Color(0xFF06060A),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: (d) {
            rot.stop();
            rot.value = (rot.value - d.delta.dx / w * 1.1).clamp(0.0, reach.toDouble());
          },
          onHorizontalDragEnd: (d) {
            final v = d.velocity.pixelsPerSecond.dx / w;
            final target = (rot.value - v * .25).round().clamp(0, reach);
            _goTo(target);
          },
          child: AnimatedBuilder(
            animation: rot,
            builder: (context, _) {
              final v = rot.value;
              final faces = <(int, double)>[];
              for (var k = 0; k <= reach; k++) {
                final dd = (k - v).abs();
                if (dd < 1.0) faces.add((k, dd));
              }
              faces.sort((a, b) => b.$2.compareTo(a.$2));
              return Stack(
                children: [
                  for (final f in faces) _face(f.$1, v, f.$2, w, h),
                  Positioned(
                    top: 10,
                    left: 12,
                    right: 12,
                    child: Row(children: [
                      if (v > .05) ...[RoundBtn(icon: Icons.arrow_back, size: 36, onTap: () => _goTo((v - .01).floor().clamp(0, 3))), const SizedBox(width: 10)],
                      Expanded(
                        child: Crumbs(
                          labels: [
                            'Artistas',
                            if (reach >= 1 && artist != null) artist!.name,
                            if (reach >= 2 && album != null) album!.title,
                            if (reach >= 3 && album != null) 'Tocando',
                          ].take(math.max(1, v.round() + 1)).toList(),
                        ),
                      ),
                      Row(children: [for (var k = 0; k < 4; k++) _dot(k, v)]),
                    ]),
                  ),
                ],
              );
            },
          ),
        ),
      );
    });
  }

  Widget _dot(int k, double v) => Container(
        width: 7,
        height: 7,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(shape: BoxShape.circle, color: (k - v).abs() < .5 ? Colors.white : Colors.white.o(k <= reach ? .35 : .12)),
      );

  Widget _face(int k, double v, double dd, double w, double h) {
    var m = persp(.0007);
    m = m.multiplied(tr3(0, 0, -w / 2));
    m = m.multiplied(Matrix4.rotationY(-v * math.pi / 2));
    m = m.multiplied(Matrix4.rotationY(k * math.pi / 2));
    m = m.multiplied(tr3(0, 0, w / 2));
    return Positioned.fill(
      child: Transform(
        alignment: Alignment.center,
        transform: m,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(border: Border.all(color: Colors.white.o(.1)), borderRadius: BorderRadius.circular(2)),
              child: _content(k, w, h),
            ),
            IgnorePointer(child: ColoredBox(color: Colors.black.o(clamp01(dd) * .55))),
          ],
        ),
      ),
    );
  }

  Widget _content(int k, double w, double h) {
    switch (k) {
      case 0:
        return _artists();
      case 1:
        return _albums(artist!);
      case 2:
        return _tracks(album!);
      default:
        return _player(album!, w, h);
    }
  }

  Widget _artists() => Container(
        color: const Color(0xFF0E0E15),
        padding: const EdgeInsets.fromLTRB(12, 54, 12, 12),
        child: Column(children: [
          for (var r = 0; r < 4; r++)
            Expanded(
              child: Row(children: [
                for (var c = 0; c < 2; c++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: GestureDetector(
                        onTap: () => _pickArtist(kArtists[r * 2 + c]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(fit: StackFit.expand, children: [
                            ArtistArt(kArtists[r * 2 + c], radius: 0),
                            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.o(.8)]))),
                            Positioned(left: 8, right: 8, bottom: 6, child: Text(kArtists[r * 2 + c].name, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(10.5, height: 1.15))),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
        ]),
      );

  Widget _albums(Artist a) => Container(
        decoration: bgGradient([Color.lerp(a.color, Colors.black, .7)!, const Color(0xFF0B0B10)]),
        padding: const EdgeInsets.fromLTRB(14, 56, 14, 14),
        child: Column(children: [
          Row(children: [
            ArtistArt(a, size: 52, circle: true),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(15)), Text(a.tagline, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: Colors.white.o(.6)))])),
          ]),
          const SizedBox(height: 12),
          for (final al in a.albums)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: GestureDetector(
                  onTap: () => _pickAlbum(al),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white.o(.07), borderRadius: BorderRadius.circular(18)),
                    padding: const EdgeInsets.all(8),
                    child: Row(children: [
                      AspectRatio(aspectRatio: 1, child: AlbumArt(al, radius: 12)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(al.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(14, height: 1.15)),
                          const SizedBox(height: 4),
                          Text('${al.year} · ${al.tracks.length} faixas', style: body(11.5, color: Colors.white.o(.65))),
                        ]),
                      ),
                      Icon(Icons.chevron_right, color: Colors.white.o(.5)),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      );

  Widget _tracks(Album al) => Container(
        decoration: bgGradient([Color.lerp(al.color, Colors.black, .6)!, al.dark]),
        padding: const EdgeInsets.fromLTRB(14, 56, 14, 12),
        child: Column(children: [
          Row(children: [
            AlbumArt(al, size: 70, radius: 12, shadow: true),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(al.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(15, height: 1.15)), Text('${al.artist.name} · ${al.totalLabel}', style: body(11.5, color: Colors.white.o(.7)))])),
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: al.tracks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, i) => TrackRow(track: al.tracks[i], accent: al.palette[1], onTap: () => _pickTrack(i)),
            ),
          ),
        ]),
      );

  Widget _player(Album al, double w, double h) {
    final t = al.tracks[track.clamp(0, al.tracks.length - 1)];
    final s = math.min(w * .62, h * .32);
    return Container(
      decoration: bgGradient([Color.lerp(al.color, Colors.black, .5)!, al.dark]),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      child: Column(children: [
        const Spacer(),
        Vinyl(size: s, spinning: playing, rps: .35, label: AlbumArt(al, radius: 0)),
        const Spacer(),
        Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(18)),
        const SizedBox(height: 4),
        Text('${al.artist.name} · ${al.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, color: Colors.white.o(.7))),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: prog,
          builder: (context, _) => Column(children: [
            ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: prog.value, minHeight: 5, backgroundColor: Colors.white.o(.18), valueColor: AlwaysStoppedAnimation(al.palette[1]))),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${(prog.value * t.seconds ~/ 60)}:${((prog.value * t.seconds) % 60).floor().toString().padLeft(2, '0')}', style: mono(11, color: Colors.white.o(.7))),
              Text(t.duration, style: mono(11, color: Colors.white.o(.7))),
            ]),
          ]),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          RoundBtn(icon: Icons.skip_previous, size: 46, onTap: () => _pickTrack((track - 1 + al.tracks.length) % al.tracks.length)),
          const SizedBox(width: 16),
          RoundBtn(icon: playing ? Icons.pause : Icons.play_arrow, size: 64, bg: al.palette[1], color: Colors.black, onTap: _togglePlay),
          const SizedBox(width: 16),
          RoundBtn(icon: Icons.skip_next, size: 46, onTap: () => _pickTrack((track + 1) % al.tracks.length)),
        ]),
      ]),
    );
  }
}
