import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 25 · Voo do Herói
/// Navigator aninhado + Hero. A capa viaja de uma tela para outra e, durante o voo, vira
/// um vinil girando (flightShuttleBuilder). As rotas têm transições próprias.
class Animation25 extends StatefulWidget {
  const Animation25({super.key});

  @override
  State<Animation25> createState() => _Animation25State();
}

class _Animation25State extends State<Animation25> {
  final GlobalKey<NavigatorState> nav = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: nav,
      observers: [HeroController(createRectTween: (b, e) => MaterialRectArcTween(begin: b, end: e))],
      onGenerateRoute: (settings) => _route(const _ArtistsPage(), settings),
    );
  }
}

Route<T> _route<T>(Widget page, [RouteSettings? settings]) => PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 800),
      reverseTransitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (context, a, sa, child) {
        final fade = CurvedAnimation(parent: a, curve: const Interval(.15, 1, curve: Curves.easeOut));
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child),
        );
      },
    );

/// Durante o voo a arte gira e se transforma em um disco de vinil.
Widget _vinylShuttle(BuildContext ctx, Animation<double> anim, HeroFlightDirection dir, BuildContext fromCtx, BuildContext toCtx) {
  final hero = (dir == HeroFlightDirection.push ? toCtx.widget : fromCtx.widget) as Hero;
  return AnimatedBuilder(
    animation: anim,
    builder: (context, _) {
      final t = anim.value;
      final k = math.sin(t * math.pi); // 0 -> 1 -> 0
      return Transform.rotate(
        angle: t * math.pi * 3 * (dir == HeroFlightDirection.push ? 1 : -1),
        child: Stack(fit: StackFit.expand, children: [
          ClipRRect(borderRadius: BorderRadius.circular(lerpD(0, 400, k)), child: hero.child),
          Opacity(
            opacity: clamp01(k * 1.3),
            child: CustomPaint(painter: _FlatVinylPainter()),
          ),
        ]),
      );
    },
  );
}

class _FlatVinylPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF0B0B0E));
    final g = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..color = Colors.white.o(.1);
    for (var rr = r * .45; rr < r * .97; rr += r * .05) {
      canvas.drawCircle(c, rr, g);
    }
    // área do rótulo transparente: deixa a capa aparecer no centro
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawCircle(c, r, Paint()..color = Colors.transparent);
    canvas.restore();
    canvas.drawCircle(
        c,
        r * .98,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .03
          ..color = Colors.white.o(.25));
    canvas.drawCircle(c, r * .06, Paint()..color = Colors.white.o(.8));
  }

  @override
  bool shouldRepaint(_FlatVinylPainter old) => false;
}

Widget _backBtn(BuildContext context) => Positioned(
      top: 12,
      left: 12,
      child: RoundBtn(icon: Icons.arrow_back, size: 38, bg: Colors.black.o(.4), onTap: () => Navigator.of(context).maybePop()),
    );

// ------------------------------------------------------------------ artistas
class _ArtistsPage extends StatelessWidget {
  const _ArtistsPage();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0D0D13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 2), child: Text('Artistas', style: display(23))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Text('A capa voa e vira vinil no caminho', style: body(12.5, color: Colors.white.o(.55)))),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(14),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: .88,
              children: [
                for (final a in kArtists)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(_route(_ArtistPage(artist: a))),
                    child: Column(children: [
                      Expanded(
                        child: Hero(
                          tag: 'artist-${a.id}',
                          flightShuttleBuilder: _vinylShuttle,
                          child: ArtistArt(a, radius: 22, shadow: true),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, weight: FontWeight.w700)),
                    ]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- artista
class _ArtistPage extends StatelessWidget {
  final Artist artist;
  const _ArtistPage({required this.artist});

  @override
  Widget build(BuildContext context) {
    final a = artist;
    return Container(
      decoration: bgGradient([Color.lerp(a.color, Colors.black, .7)!, const Color(0xFF0A0A0F)]),
      child: Stack(children: [
        Column(children: [
          const SizedBox(height: 56),
          LayoutBuilder(builder: (context, c) {
            final s = math.min(c.maxWidth * .5, 190.0);
            return Hero(tag: 'artist-${a.id}', flightShuttleBuilder: _vinylShuttle, child: ArtistArt(a, size: s, radius: s / 2, shadow: true));
          }),
          const SizedBox(height: 14),
          Text(a.name, style: display(20), textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text('${a.genre} · ${a.city}', style: body(12.5, color: Colors.white.o(.65))),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                for (final al in a.albums)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).push(_route(_AlbumPage(album: al))),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.o(.07), borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          SizedBox(width: 74, height: 74, child: Hero(tag: 'album-${al.id}', flightShuttleBuilder: _vinylShuttle, child: AlbumArt(al, radius: 12))),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(al.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(15, weight: FontWeight.w700)), Text('${al.year} · ${al.tracks.length} faixas', style: body(12, color: Colors.white.o(.6)))])),
                          Icon(Icons.chevron_right, color: Colors.white.o(.4)),
                        ]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ]),
        _backBtn(context),
      ]),
    );
  }
}

// ---------------------------------------------------------------------- álbum
class _AlbumPage extends StatefulWidget {
  final Album album;
  const _AlbumPage({required this.album});

  @override
  State<_AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<_AlbumPage> {
  int playing = -1;

  @override
  Widget build(BuildContext context) {
    final al = widget.album;
    return Container(
      decoration: bgGradient([Color.lerp(al.color, Colors.black, .55)!, al.dark]),
      child: Stack(children: [
        Column(children: [
          const SizedBox(height: 56),
          LayoutBuilder(builder: (context, c) {
            final s = math.min(c.maxWidth * .52, 200.0);
            return Hero(tag: 'album-${al.id}', flightShuttleBuilder: _vinylShuttle, child: AlbumArt(al, size: s, radius: 16, shadow: true));
          }),
          const SizedBox(height: 14),
          Text(al.title, style: display(19), textAlign: TextAlign.center),
          Text('${al.artist.name} · ${al.year} · ${al.totalLabel}', style: body(12.5, color: Colors.white.o(.7))),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: al.tracks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, i) => StaggerIn(
                index: i + 3,
                child: TrackRow(track: al.tracks[i], accent: al.palette[1], playing: playing == i, onTap: () => setState(() => playing = playing == i ? -1 : i)),
              ),
            ),
          ),
        ]),
        _backBtn(context),
      ]),
    );
  }
}
