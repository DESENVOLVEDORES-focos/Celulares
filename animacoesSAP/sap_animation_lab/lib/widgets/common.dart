import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/music_data.dart';

// ---------------------------------------------------------------------------
// Utilidades gerais
// ---------------------------------------------------------------------------

extension ColorX on Color {
  /// Mesma cor com opacidade [v] (0..1). Compatível com qualquer versão do Flutter.
  Color o(double v) => withAlpha((v.clamp(0.0, 1.0) * 255).round());
}

double lerpD(double a, double b, double t) => a + (b - a) * t;
double clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

/// Mapeia [t] do intervalo [a,b] para 0..1 (com clamp).
double ivl(double t, double a, double b) => clamp01((t - a) / (b - a));
double smooth(double t) => t * t * (3 - 2 * t);

/// Matriz com perspectiva (para efeitos 3D).
Matrix4 persp([double p = 0.0012]) => Matrix4.identity()..setEntry(3, 2, p);
Matrix4 tr3(double x, double y, [double z = 0]) => Matrix4.translationValues(x, y, z);

// ---------------------------------------------------------------------------
// Tipografia
// ---------------------------------------------------------------------------

TextStyle body(double size,
        {Color color = Colors.white, FontWeight weight = FontWeight.w400, double? height, double? spacing}) =>
    TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing,
        decoration: TextDecoration.none);

TextStyle display(double size,
        {Color color = Colors.white, FontWeight weight = FontWeight.w700, double? height, double? spacing}) =>
    TextStyle(
        fontFamily: 'Unbounded',
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing,
        decoration: TextDecoration.none);

TextStyle condensed(double size, {Color color = Colors.white, double? height, double? spacing}) => TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: spacing,
    decoration: TextDecoration.none);

TextStyle serif(double size,
        {Color color = Colors.white, bool italic = false, double? height, double? spacing}) =>
    TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontSize: size,
        color: color,
        fontWeight: italic ? FontWeight.w400 : FontWeight.w700,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        height: height,
        letterSpacing: spacing,
        decoration: TextDecoration.none);

TextStyle mono(double size,
        {Color color = Colors.white, FontWeight weight = FontWeight.w400, double? height, double? spacing}) =>
    TextStyle(
        fontFamily: 'SpaceMono',
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing,
        decoration: TextDecoration.none);

// ---------------------------------------------------------------------------
// Widgets básicos
// ---------------------------------------------------------------------------

/// Toque com leve "afundar" (escala).
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  const Pressable({super.key, required this.child, this.onTap, this.onLongPress, this.scale = .96});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Entrada escalonada (fade + deslize) para itens de lista.
class StaggerIn extends StatelessWidget {
  final int index;
  final Widget child;
  final double dy;
  final double dx;
  final int stepMs;
  const StaggerIn({super.key, required this.index, required this.child, this.dy = 22, this.dx = 0, this.stepMs = 70});

  @override
  Widget build(BuildContext context) {
    final i = index.clamp(0, 14);
    final total = 420 + i * stepMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(i * stepMs / total, 1.0, curve: Curves.easeOutCubic),
      builder: (context, v, ch) => Opacity(
        opacity: clamp01(v),
        child: Transform.translate(offset: Offset(dx * (1 - v), dy * (1 - v)), child: ch),
      ),
      child: child,
    );
  }
}

/// Indicador de "tocando" (barras de equalizador).
class PlayingBars extends StatefulWidget {
  final Color color;
  final double size;
  const PlayingBars({super.key, required this.color, this.size = 16});

  @override
  State<PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<PlayingBars> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: widget.size * .24,
                height: widget.size * (.3 + .7 * (.5 + .5 * math.sin(_c.value * math.pi * 2 + i * 1.9)).abs()),
                decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(2)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Linha padrão de faixa.
class TrackRow extends StatelessWidget {
  final Track track;
  final Color accent;
  final bool playing;
  final VoidCallback? onTap;
  final Color textColor;
  final EdgeInsets padding;
  final double? fontSize;
  const TrackRow({
    super.key,
    required this.track,
    required this.accent,
    this.playing = false,
    this.onTap,
    this.textColor = Colors.white,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final fs = fontSize ?? 14;
    return Pressable(
      onTap: onTap,
      scale: .98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: padding,
        decoration: BoxDecoration(
          color: playing ? accent.o(.2) : textColor.o(.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: playing ? accent.o(.8) : Colors.transparent),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: playing
                  ? PlayingBars(color: accent, size: 14)
                  : Text('${track.number}'.padLeft(2, '0'), style: mono(fs - 2, color: textColor.o(.5))),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(fs, color: textColor, weight: playing ? FontWeight.w700 : FontWeight.w500)),
            ),
            const SizedBox(width: 8),
            Text(track.duration, style: mono(fs - 3, color: textColor.o(.55))),
          ],
        ),
      ),
    );
  }
}

class RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color? bg;
  const RoundBtn({super.key, required this.icon, this.onTap, this.size = 40, this.color = Colors.white, this.bg});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? .35 : 1,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: bg ?? Colors.white.o(.14)),
          child: Icon(icon, size: size * .5, color: color),
        ),
      ),
    );
  }
}

/// Trilha de navegação: Artistas > Álbuns > Músicas.
class Crumbs extends StatelessWidget {
  final List<String> labels;
  final Color color;
  final ValueChanged<int>? onTap;
  final double size;
  const Crumbs({super.key, required this.labels, this.color = Colors.white, this.onTap, this.size = 12});

  @override
  Widget build(BuildContext context) {
    final last = labels.length - 1;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) Icon(Icons.chevron_right, size: size + 2, color: color.o(.45)),
            GestureDetector(
              onTap: i < last ? () => onTap?.call(i) : null,
              child: Text(
                labels[i],
                style: body(size,
                    color: i == last ? color : color.o(.6), weight: i == last ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rolagem com snap (carrosséis, túneis, espirais...)
// ---------------------------------------------------------------------------

class SnapController {
  _SnapScrollState? _s;
  double get value => _s?._ac.value ?? 0;
  int get index => _s?.index ?? 0;
  void animateTo(double target,
          {Duration duration = const Duration(milliseconds: 600), Curve curve = Curves.easeInOutCubic}) =>
      _s?._animate(target, duration, curve);
  void jumpTo(double v) => _s?._ac.value = v;
}

/// Entrega ao [builder] uma posição fracionária (0..count-1) que responde a arrasto,
/// fling, roda do mouse e termina sempre alinhada a um item (snap).
class SnapScroll extends StatefulWidget {
  final int count;
  final Widget Function(BuildContext context, double pos) builder;
  final Axis axis;
  final double pxPerItem;
  final bool loop;
  final bool reverse;
  final SnapController? controller;
  final ValueChanged<int>? onIndexChanged;
  final double initial;

  const SnapScroll({
    super.key,
    required this.count,
    required this.builder,
    this.axis = Axis.horizontal,
    this.pxPerItem = 120,
    this.loop = false,
    this.reverse = false,
    this.controller,
    this.onIndexChanged,
    this.initial = 0,
  });

  @override
  State<SnapScroll> createState() => _SnapScrollState();
}

class _SnapScrollState extends State<SnapScroll> with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController.unbounded(vsync: this, value: widget.initial);
  int _last = -1;

  int get index {
    final n = widget.count;
    final r = _ac.value.round();
    return widget.loop ? ((r % n) + n) % n : r.clamp(0, n - 1);
  }

  @override
  void initState() {
    super.initState();
    widget.controller?._s = this;
    _last = index;
    _ac.addListener(() {
      final i = index;
      if (i != _last) {
        _last = i;
        widget.onIndexChanged?.call(i);
      }
    });
  }

  @override
  void didUpdateWidget(SnapScroll old) {
    super.didUpdateWidget(old);
    widget.controller?._s = this;
    if (!widget.loop && _ac.value > widget.count - 1) {
      _ac.value = (widget.count - 1).toDouble();
    }
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  void _animate(double target, Duration d, Curve c) {
    var t = target;
    if (!widget.loop) t = t.clamp(0, widget.count - 1).toDouble();
    _ac.animateTo(t, duration: d, curve: c);
  }

  void _update(double delta) {
    _ac.stop();
    var v = _ac.value - delta / widget.pxPerItem * (widget.reverse ? -1 : 1);
    if (!widget.loop) v = v.clamp(-.35, widget.count - 1 + .35).toDouble();
    _ac.value = v;
  }

  void _end(double vel) {
    final dir = widget.reverse ? -1 : 1;
    final t = (_ac.value - dir * vel / widget.pxPerItem * .16).roundToDouble();
    _animate(t, const Duration(milliseconds: 560), Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.axis == Axis.horizontal;
    return Listener(
      onPointerSignal: (e) {
        if (e is PointerScrollEvent) {
          final d = h
              ? (e.scrollDelta.dx.abs() > e.scrollDelta.dy.abs() ? e.scrollDelta.dx : e.scrollDelta.dy)
              : e.scrollDelta.dy;
          if (d.abs() < 1) return;
          _animate(_ac.value.round() + (d > 0 ? 1 : -1) * (widget.reverse ? -1 : 1), const Duration(milliseconds: 420),
              Curves.easeOutCubic);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: h ? (d) => _update(d.delta.dx) : null,
        onHorizontalDragEnd: h ? (d) => _end(d.velocity.pixelsPerSecond.dx) : null,
        onVerticalDragUpdate: h ? null : (d) => _update(d.delta.dy),
        onVerticalDragEnd: h ? null : (d) => _end(d.velocity.pixelsPerSecond.dy),
        child: AnimatedBuilder(animation: _ac, builder: (c, _) => widget.builder(c, _ac.value)),
      ),
    );
  }
}

/// Distância circular assinada de [i] até [pos] em um anel de [n] itens, em (-n/2, n/2].
double ringDelta(int i, double pos, int n) {
  var d = (i - pos) % n;
  if (d > n / 2) d -= n;
  if (d < -n / 2) d += n;
  return d;
}

// ---------------------------------------------------------------------------
// Retângulo animado (para reorganizar elementos em um Stack)
// ---------------------------------------------------------------------------

class AnimatedRect extends StatefulWidget {
  final Rect rect;
  final Rect? from;
  final double opacity;
  final Duration duration;
  final Duration delay;
  final Curve curve;
  final Widget child;
  const AnimatedRect({
    super.key,
    required this.rect,
    required this.child,
    this.from,
    this.opacity = 1,
    this.duration = const Duration(milliseconds: 700),
    this.delay = Duration.zero,
    this.curve = Curves.easeInOutCubic,
  });

  @override
  State<AnimatedRect> createState() => _AnimatedRectState();
}

class _AnimatedRectState extends State<AnimatedRect> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  late Rect _a;
  late Rect _b;
  late double _oa;
  late double _ob;
  Curve _curve = Curves.linear;

  Duration get _total => widget.duration + widget.delay;

  @override
  void initState() {
    super.initState();
    _b = widget.rect;
    _ob = widget.opacity;
    if (widget.from != null) {
      _a = widget.from!;
      _oa = 0;
      _run();
    } else {
      _a = _b;
      _oa = _ob;
      _c.value = 1;
    }
  }

  void _run() {
    _c.duration = _total;
    final b = _total.inMilliseconds == 0 ? 0.0 : widget.delay.inMilliseconds / _total.inMilliseconds;
    _curve = Interval(b.clamp(0.0, .99), 1, curve: widget.curve);
    _c.forward(from: 0);
  }

  @override
  void didUpdateWidget(AnimatedRect old) {
    super.didUpdateWidget(old);
    if (old.rect != widget.rect || old.opacity != widget.opacity) {
      final t = _curve.transform(_c.value);
      _a = Rect.lerp(_a, _b, t)!;
      _oa = lerpD(_oa, _ob, t);
      _b = widget.rect;
      _ob = widget.opacity;
      _run();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _curve.transform(_c.value);
        final r = Rect.lerp(_a, _b, t)!;
        final op = clamp01(lerpD(_oa, _ob, t));
        return Positioned.fromRect(
          rect: r,
          child: IgnorePointer(ignoring: op < .05, child: Opacity(opacity: op, child: child)),
        );
      },
      child: widget.child,
    );
  }
}

/// Fundo com gradiente da paleta (para as experiências).
BoxDecoration bgGradient(List<Color> c, {AlignmentGeometry from = Alignment.topCenter, AlignmentGeometry to = Alignment.bottomCenter}) =>
    BoxDecoration(gradient: LinearGradient(begin: from, end: to, colors: c));
