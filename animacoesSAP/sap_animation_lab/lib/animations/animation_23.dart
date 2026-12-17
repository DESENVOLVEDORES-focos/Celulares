import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 23 · Cofre de Combinação
/// Três tambores simultâneos (artista · álbum · faixa) formam a combinação. Girar um
/// tambor faz os seguintes girarem sozinhos; ao confirmar, a porta do cofre se abre.
class Animation23 extends StatefulWidget {
  const Animation23({super.key});

  @override
  State<Animation23> createState() => _Animation23State();
}

const _steel1 = Color(0xFF8E9AA6);
const _steel2 = Color(0xFF3A444E);
const _gold = Color(0xFFE2B04A);

class _Animation23State extends State<Animation23> with SingleTickerProviderStateMixin {
  late final AnimationController door = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  final artistCtl = FixedExtentScrollController();
  FixedExtentScrollController albumCtl = FixedExtentScrollController();
  FixedExtentScrollController trackCtl = FixedExtentScrollController();
  int ai = 0, bi = 0, ti = 0;
  int albumKey = 0, trackKey = 0;

  Artist get artist => kArtists[ai];
  Album get album => artist.albums[bi];
  bool get opened => door.value > .02 && door.status != AnimationStatus.dismissed;

  @override
  void dispose() {
    door.dispose();
    artistCtl.dispose();
    albumCtl.dispose();
    trackCtl.dispose();
    super.dispose();
  }

  DateTime _albumSpinUntil = DateTime(2000);
  bool get _albumsAuto => DateTime.now().isBefore(_albumSpinUntil);

  void _spin(FixedExtentScrollController c, int n, int ms) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !c.hasClients) return;
      try {
        await c.animateToItem(n * 2, duration: Duration(milliseconds: ms), curve: Curves.easeOutCubic);
      } catch (_) {}
    });
  }

  void _respinAlbums() {
    final old = albumCtl;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    albumCtl = FixedExtentScrollController();
    albumKey++;
    bi = 0;
    _albumSpinUntil = DateTime.now().add(const Duration(milliseconds: 1200));
    _spin(albumCtl, artist.albums.length, 800);
    _respinTracks();
  }

  void _respinTracks() {
    final old = trackCtl;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    trackCtl = FixedExtentScrollController();
    trackKey++;
    ti = 0;
    _spin(trackCtl, album.tracks.length, 1000);
  }

  void _toggleDoor() {
    if (door.value > .5 || door.status == AnimationStatus.forward) {
      door.reverse();
    } else {
      door.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final doorArea = h * .4;
      final r = math.min(w * .42, doorArea / 2 - 6);
      return Container(
        decoration: bgGradient([const Color(0xFF1B2128), const Color(0xFF0B0E12)]),
        child: Column(
          children: [
            SizedBox(
              height: doorArea,
              child: Center(child: _vault(r)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Expanded(flex: 10, child: _head('ARTISTA')),
                Expanded(flex: 9, child: _head('ÁLBUM')),
                Expanded(flex: 11, child: _head('FAIXA')),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                child: Stack(
                  children: [
                    Row(children: [
                      Expanded(flex: 10, child: _wheel(artistCtl, [for (final a in kArtists) a.name], ai, (i) {
                        final k = i % kArtists.length;
                        if (k == ai) return;
                        setState(() => ai = k);
                        _respinAlbums();
                      }, key: 'a')),
                      Expanded(flex: 9, child: _wheel(albumCtl, [for (final a in artist.albums) a.title], bi, (i) {
                        final k = i % artist.albums.length;
                        if (_albumsAuto || k == bi) return;
                        setState(() => bi = k);
                        _respinTracks();
                      }, key: 'b$albumKey')),
                      Expanded(flex: 11, child: _wheel(trackCtl, [for (final t in album.tracks) t.title], ti, (i) {
                        final k = i % album.tracks.length;
                        if (k != ti) setState(() => ti = k);
                      }, key: 't$trackKey')),
                    ]),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.symmetric(horizontal: BorderSide(color: _gold.o(.9), width: 2)),
                              color: _gold.o(.07),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF12161B), Colors.transparent, Colors.transparent, const Color(0xFF0B0E12)], stops: const [0, .3, .7, 1]),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Pressable(
                onTap: _toggleDoor,
                child: AnimatedBuilder(
                  animation: door,
                  builder: (context, _) {
                    final open = door.value > .5;
                    return Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(colors: open ? [const Color(0xFF4A5560), const Color(0xFF2B333B)] : [const Color(0xFFF1CB78), const Color(0xFFB98A2A)]),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(open ? Icons.lock : Icons.lock_open, size: 18, color: open ? Colors.white : const Color(0xFF2A1D06)),
                        const SizedBox(width: 8),
                        Flexible(child: Text(open ? 'FECHAR COFRE' : 'ABRIR COM ESTA COMBINAÇÃO', maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(12, color: open ? Colors.white : const Color(0xFF2A1D06), weight: FontWeight.w700, spacing: .8))),
                      ]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _head(String t) => Center(child: Text(t, style: mono(10, color: _gold, weight: FontWeight.w700, spacing: 2)));

  Widget _wheel(FixedExtentScrollController ctl, List<String> items, int selected, ValueChanged<int> onChanged, {required String key}) {
    return ListWheelScrollView.useDelegate(
      key: ValueKey(key),
      controller: ctl,
      itemExtent: 46,
      perspective: .004,
      diameterRatio: 1.6,
      squeeze: 1.05,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildLoopingListDelegate(children: [
        for (var i = 0; i < items.length; i++)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(items[i], textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(12.5, color: i == selected ? Colors.white : Colors.white.o(.5), weight: i == selected ? FontWeight.w700 : FontWeight.w500, height: 1.15)),
            ),
          ),
      ]),
    );
  }

  Widget _vault(double r) {
    final al = album;
    final tk = al.tracks[ti.clamp(0, al.tracks.length - 1)];
    return AnimatedBuilder(
      animation: door,
      builder: (context, _) {
        final v = door.value;
        final spin = Curves.easeInOut.transform(ivl(v, 0, .45));
        final slide = Curves.easeInOutCubic.transform(ivl(v, .4, 1));
        final size = Size(r * 2, r * 2);
        Widget face() => CustomPaint(size: size, painter: _VaultPainter(spin * math.pi * 6));
        return SizedBox(
          width: r * 2 + 8,
          height: r * 2 + 8,
          child: Stack(alignment: Alignment.center, children: [
            // interior
            Container(
              width: r * 2 - 14,
              height: r * 2 - 14,
              decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF050608), border: Border.all(color: Colors.black, width: 3)),
              child: ClipOval(
                child: Stack(fit: StackFit.expand, children: [
                  Opacity(opacity: .85, child: AlbumArt(al, radius: 0)),
                  DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(colors: [Colors.transparent, Colors.black.o(.65)], stops: const [.45, 1]))),
                  Align(
                    alignment: const Alignment(0, .55),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [PlayingBars(color: Colors.white, size: 14), const SizedBox(width: 8), Flexible(child: Text(tk.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, weight: FontWeight.w700)))]),
                        Text('${artist.name} · ${al.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10.5, color: Colors.white.o(.75))),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
            // metades da porta
            Transform.translate(
              offset: Offset(-slide * r * 1.15, 0),
              child: SizedBox(width: r * 2, height: r * 2, child: ClipRect(clipper: _HalfClipper(true), child: face())),
            ),
            Transform.translate(
              offset: Offset(slide * r * 1.15, 0),
              child: SizedBox(width: r * 2, height: r * 2, child: ClipRect(clipper: _HalfClipper(false), child: face())),
            ),
          ]),
        );
      },
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  final bool left;
  _HalfClipper(this.left);

  @override
  Rect getClip(Size size) => left ? Rect.fromLTWH(0, 0, size.width / 2, size.height) : Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height);

  @override
  bool shouldReclip(_HalfClipper old) => old.left != left;
}

class _VaultPainter extends CustomPainter {
  final double angle;
  _VaultPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r, Paint()..shader = const SweepGradient(colors: [_steel1, _steel2, _steel1, _steel2, _steel1]).createShader(rect));
    canvas.drawCircle(c, r * .93, Paint()..shader = RadialGradient(colors: [const Color(0xFF6B7783), _steel2]).createShader(rect));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black.o(.4)
      ..strokeWidth = 2;
    canvas.drawCircle(c, r * .8, ring);
    canvas.drawCircle(c, r * .55, ring);
    // parafusos
    final bolt = Paint()..color = const Color(0xFFB9C3CC);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * .87, r * .035, bolt);
    }
    // fenda central
    canvas.drawRect(Rect.fromCenter(center: c, width: 3, height: r * 2), Paint()..color = Colors.black.o(.55));
    // volante giratório
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final spoke = Paint()
      ..color = _gold
      ..strokeWidth = r * .07
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi * 2 / 3;
      canvas.drawLine(Offset.zero, Offset(math.cos(a), math.sin(a)) * r * .46, spoke);
      canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * r * .5, r * .07, Paint()..color = _gold);
    }
    canvas.drawCircle(Offset.zero, r * .13, Paint()..color = const Color(0xFFF4D488));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VaultPainter old) => old.angle != angle;
}
