import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';
import 'animation_registry.dart';

/// Shell do laboratório: galeria + visualizador.
/// A navegação do laboratório é feita por estado próprio (sem Navigator),
/// por isso é totalmente independente das navegações demonstradas nas experiências.
class LabHome extends StatefulWidget {
  const LabHome({super.key});

  @override
  State<LabHome> createState() => _LabHomeState();
}

class _LabHomeState extends State<LabHome> {
  int? _cur;
  int _second = 1;
  bool _compare = false;
  bool _framed = true;
  bool _info = false;
  int _r1 = 0, _r2 = 0;
  String _filter = 'Todas';
  final FocusNode _focus = FocusNode();
  final ScrollController _strip = ScrollController();

  int get _n => kExperiences.length;

  @override
  void dispose() {
    _focus.dispose();
    _strip.dispose();
    super.dispose();
  }

  void _openExp(int i, {bool compare = false}) {
    setState(() {
      _cur = i;
      _r1++;
      if (compare) {
        _compare = true;
        _second = (i + 1) % _n;
        _r2++;
      }
    });
    _reveal(i);
  }

  void _select(int i) {
    setState(() {
      _cur = (i + _n) % _n;
      _r1++;
    });
    _reveal(_cur!);
  }

  void _select2(int i) => setState(() {
        _second = (i + _n) % _n;
        _r2++;
      });

  void _restart() => setState(() {
        _r1++;
        if (_compare) _r2++;
      });

  void _reveal(int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_strip.hasClients) return;
      final target = (i * 46.0 - _strip.position.viewportDimension / 2 + 23).clamp(0.0, _strip.position.maxScrollExtent);
      _strip.animateTo(target, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent || _cur == null) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
      _select(_cur! + 1);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _select(_cur! - 1);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.keyR) {
      _restart();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      setState(() => _cur = null);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B10),
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: Tween(begin: .98, end: 1.0).animate(a), child: child),
          ),
          child: _cur == null
              ? KeyedSubtree(key: const ValueKey('gallery'), child: _gallery())
              : KeyedSubtree(key: const ValueKey('viewer'), child: _viewer()),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Galeria
  // -------------------------------------------------------------------------

  Widget _gallery() {
    final cats = ['Todas', ...{for (final e in kExperiences) e.category}];
    final list = [for (final e in kExperiences) if (_filter == 'Todas' || e.category == _filter) e];
    final tracks = kAlbums.fold<int>(0, (a, b) => a + b.tracks.length);
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
              child: LayoutBuilder(builder: (context, c) {
                final narrow = c.maxWidth < 560;
                final vinyl = Vinyl(size: narrow ? 72 : 104, rps: .22, label: AlbumArt(kAlbums[4], radius: 0));
                final title = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SONDAUDIOPLAY  ·  LABORATÓRIO', style: mono(11, color: const Color(0xFFFF4D6D), weight: FontWeight.w700, spacing: 1.5)),
                    const SizedBox(height: 6),
                    Text('SAP Animation Lab', style: display(narrow ? 24 : 34, height: 1.05)),
                    const SizedBox(height: 8),
                    Text(
                      '${kExperiences.length} experiências reais de animação e navegação para '
                      'Artistas › Álbuns › Músicas. Escolha uma, interaja, reinicie e compare.',
                      style: body(14, color: Colors.white.o(.65), height: 1.4),
                    ),
                  ],
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: 16),
                    vinyl,
                  ],
                );
              }),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _stat(Icons.auto_awesome_motion, '${kExperiences.length} experiências'),
                  _stat(Icons.person, '${kArtists.length} artistas'),
                  _stat(Icons.album, '${kAlbums.length} álbuns'),
                  _stat(Icons.music_note, '$tracks faixas'),
                  _action(Icons.play_arrow_rounded, 'Começar pela 01', () => _openExp(0)),
                  _action(Icons.vertical_split, 'Comparar 01 × 02', () => _openExp(0, compare: true)),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  for (final c in cats)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Pressable(
                        onTap: () => setState(() => _filter = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _filter == c ? Colors.white : Colors.white.o(.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(c, style: body(13, color: _filter == c ? Colors.black : Colors.white, weight: FontWeight.w700)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 250,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: .98,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _card(list[i]),
                childCount: list.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white.o(.06), borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(i, size: 15, color: Colors.white.o(.7)),
          const SizedBox(width: 6),
          Text(t, style: body(12, color: Colors.white.o(.8), weight: FontWeight.w500)),
        ]),
      );

  Widget _action(IconData i, String t, VoidCallback onTap) => Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFF4D6D), Color(0xFFFF9E64)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 17, color: Colors.black),
            const SizedBox(width: 6),
            Text(t, style: body(12, color: Colors.black, weight: FontWeight.w700)),
          ]),
        ),
      );

  Widget _card(LabExperience e) {
    final art = kAlbums[(e.number * 5) % kAlbums.length];
    final idx = e.number - 1;
    return Pressable(
      onTap: () => _openExp(idx),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [e.accent.o(.95), Color.lerp(e.accent, Colors.black, .78)!],
                ),
              ),
            ),
            Positioned(
              right: -24,
              top: -22,
              child: Transform.rotate(
                angle: .35 * ((e.number % 3) - 1) + .15,
                child: AlbumArt(art, size: 118, radius: e.number.isEven ? 59 : 16, shadow: true),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.o(.72)],
                  stops: const [.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 8,
              child: Text(e.code, style: condensed(52, height: 1)),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(children: [
                    Icon(e.icon, size: 13, color: Colors.white.o(.85)),
                    const SizedBox(width: 5),
                    Text(e.category.toUpperCase(), style: mono(9.5, color: Colors.white.o(.8), weight: FontWeight.w700, spacing: 1)),
                  ]),
                  const SizedBox(height: 5),
                  Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: display(13.5, height: 1.15)),
                  const SizedBox(height: 4),
                  Text(e.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(11, color: Colors.white.o(.72), height: 1.25)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Visualizador
  // -------------------------------------------------------------------------

  Widget _viewer() {
    final e = kExperiences[_cur!];
    return SafeArea(
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 980;
        return Column(
          children: [
            _topBar(e, wide),
            if (!wide && _info)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: c.maxHeight * .34),
                child: SingleChildScrollView(child: _infoPanel(e)),
              ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide) SizedBox(width: 330, child: SingleChildScrollView(child: _infoPanel(e))),
                  Expanded(child: _stages(e)),
                ],
              ),
            ),
            _stripBar(),
          ],
        );
      }),
    );
  }

  Widget _tb(IconData icon, String tip, VoidCallback onTap, {bool active = false, Color? accent}) => Tooltip(
        message: tip,
        child: RoundBtn(
          icon: icon,
          size: 40,
          onTap: onTap,
          bg: active ? (accent ?? Colors.white) : null,
          color: active ? Colors.black : Colors.white,
        ),
      );

  Widget _topBar(LabExperience e, bool wide) {
    final buttons = <Widget>[
      _tb(Icons.chevron_left, 'Anterior (←)', () => _select(_cur! - 1)),
      _tb(Icons.chevron_right, 'Próxima (→)', () => _select(_cur! + 1)),
      _tb(Icons.replay, 'Reiniciar (R)', _restart),
      _tb(Icons.vertical_split, 'Comparar duas experiências', () => setState(() {
            _compare = !_compare;
            if (_compare) {
              _second = (_cur! + 1) % _n;
              _r2++;
            }
          }), active: _compare, accent: e.accent),
      _tb(Icons.smartphone, 'Moldura de celular', () => setState(() => _framed = !_framed), active: _framed, accent: e.accent),
      if (!wide) _tb(Icons.info_outline, 'Informações', () => setState(() => _info = !_info), active: _info, accent: e.accent),
    ];
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('EXPERIÊNCIA ${e.code} / ${kExperiences.length}', style: mono(10, color: e.accent, weight: FontWeight.w700, spacing: 1.2)),
        const SizedBox(height: 2),
        Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(wide ? 18 : 14)),
      ],
    );
    final back = _tb(Icons.grid_view_rounded, 'Voltar à galeria (Esc)', () => setState(() => _cur = null));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: wide
          ? Row(children: [
              back,
              const SizedBox(width: 12),
              Expanded(child: titleBlock),
              for (final b in buttons) Padding(padding: const EdgeInsets.only(left: 8), child: b),
            ])
          : Column(children: [
              Row(children: [back, const SizedBox(width: 10), Expanded(child: titleBlock)]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: buttons),
            ]),
    );
  }

  Widget _infoPanel(LabExperience e) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: e.accent.o(.2), borderRadius: BorderRadius.circular(10), border: Border.all(color: e.accent.o(.7))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(e.icon, size: 13, color: e.accent),
                const SizedBox(width: 5),
                Text(e.category, style: body(11, color: e.accent, weight: FontWeight.w700)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Text(e.subtitle, style: serif(19, italic: true, height: 1.25)),
          const SizedBox(height: 10),
          Text(e.description, style: body(13, color: Colors.white.o(.75), height: 1.45)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.o(.06), borderRadius: BorderRadius.circular(14)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.touch_app, size: 16, color: e.accent),
              const SizedBox(width: 8),
              Expanded(child: Text(e.how, style: body(12.5, color: Colors.white.o(.85), height: 1.4))),
            ]),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final t in e.tags)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.o(.18))),
                child: Text(t, style: mono(10, color: Colors.white.o(.7))),
              ),
          ]),
          const SizedBox(height: 12),
          Text('Atalhos: ← → trocam • R reinicia • Esc volta à galeria • toque longo num número abre ao lado',
              style: body(11, color: Colors.white.o(.4), height: 1.4)),
        ],
      ),
    );
  }

  Widget _stages(LabExperience e) {
    if (!_compare) {
      return Padding(padding: const EdgeInsets.all(8), child: _pane(e, _r1));
    }
    final e2 = kExperiences[_second];
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          Expanded(child: Column(children: [_paneHeader(e, false), Expanded(child: _pane(e, _r1))])),
          const SizedBox(width: 8),
          Expanded(child: Column(children: [_paneHeader(e2, true), Expanded(child: _pane(e2, _r2))])),
        ],
      ),
    );
  }

  Widget _paneHeader(LabExperience e, bool secondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        if (secondary)
          GestureDetector(onTap: () => _select2(_second - 1), child: Icon(Icons.chevron_left, size: 22, color: e.accent)),
        Expanded(
          child: Text('${e.code} · ${e.title}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(11.5, color: e.accent, weight: FontWeight.w700)),
        ),
        if (secondary) ...[
          GestureDetector(onTap: () => _select2(_second + 1), child: Icon(Icons.chevron_right, size: 22, color: e.accent)),
          GestureDetector(onTap: () => setState(() => _r2++), child: Icon(Icons.replay, size: 17, color: e.accent)),
        ],
      ]),
    );
  }

  Widget _pane(LabExperience e, int restart) {
    return LayoutBuilder(builder: (context, c) {
      final host = ClipRect(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(a), child: child),
          ),
          child: KeyedSubtree(
            key: ValueKey('${e.number}-$restart'),
            child: ColoredBox(
              color: const Color(0xFF0B0B10),
              child: Material(
                type: MaterialType.transparency,
                child: DefaultTextStyle(style: body(14), child: Builder(builder: e.builder)),
              ),
            ),
          ),
        ),
      );
      final canFrame = _framed && c.maxWidth >= 230 && c.maxHeight >= 380 && (c.maxWidth >= 420 || _compare);
      if (!canFrame) {
        return ClipRRect(borderRadius: BorderRadius.circular(18), child: host);
      }
      var h = c.maxHeight - 4;
      var w = h * .56;
      if (w > c.maxWidth - 4) {
        w = c.maxWidth - 4;
        h = w / .56;
      }
      return Center(
        child: Container(
          width: w,
          height: h,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(38),
            border: Border.all(color: Colors.white.o(.16), width: 1.5),
            boxShadow: [BoxShadow(color: e.accent.o(.22), blurRadius: 50, spreadRadius: 2)],
          ),
          child: ClipRRect(borderRadius: BorderRadius.circular(31), child: host),
        ),
      );
    });
  }

  Widget _stripBar() {
    return SizedBox(
      height: 54,
      child: ListView.builder(
        controller: _strip,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        itemCount: _n,
        itemBuilder: (context, i) {
          final e = kExperiences[i];
          final sel = i == _cur;
          final sel2 = _compare && i == _second;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Tooltip(
              message: '${e.code} · ${e.title}',
              child: Pressable(
                onTap: () => _select(i),
                onLongPress: () => setState(() {
                  _compare = true;
                  _second = i;
                  _r2++;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel ? e.accent : Colors.white.o(.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel2 ? e.accent : Colors.transparent, width: 2),
                  ),
                  child: Text(e.code, style: mono(12, color: sel ? Colors.black : Colors.white.o(.8), weight: FontWeight.w700)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
