import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/music_data.dart';
import '../widgets/artwork.dart';
import '../widgets/common.dart';

/// 17 · Sintonizador Retrô
/// Rádio analógico: arraste o ponteiro pelo dial para sintonizar artistas (chiado entre as
/// estações), gire o botão rotativo para escolher o álbum e aperte as teclas de memória.
class Animation17 extends StatefulWidget {
  const Animation17({super.key});

  @override
  State<Animation17> createState() => _Animation17State();
}

const _amber = Color(0xFFFFB627);
const _brass = Color(0xFFD9A441);
const _wood1 = Color(0xFF3A2314);
const _wood2 = Color(0xFF1E100A);

class _Animation17State extends State<Animation17> with TickerProviderStateMixin {
  late final AnimationController tick = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  late final AnimationController fa = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  int level = 0;
  double freq = 90.0;
  Artist? artist;
  Album? album;
  int albumIdx = 0;
  int preset = -1;

  static const stations = [89.7, 91.9, 94.3, 96.1, 98.5, 101.3, 103.9, 106.7];
  static const fMin = 88.0, fMax = 108.0;

  @override
  void dispose() {
    tick.dispose();
    fa.dispose();
    super.dispose();
  }

  int? get locked {
    for (var i = 0; i < stations.length; i++) {
      if ((stations[i] - freq).abs() < .22) return i;
    }
    return null;
  }

  double get noise {
    var d = 99.0;
    for (final s in stations) {
      d = math.min(d, (s - freq).abs());
    }
    return clamp01((d - .1) / .9);
  }

  void _tuneTo(double f) {
    final from = freq;
    final to = f.clamp(fMin, fMax);
    fa.duration = const Duration(milliseconds: 650);
    void l() => setState(() => freq = lerpD(from, to, Curves.easeInOutCubic.transform(fa.value)));
    fa.addListener(l);
    fa.forward(from: 0).whenComplete(() => fa.removeListener(l));
  }

  void _step(int dir) {
    final cur = locked;
    var idx = cur ?? (dir > 0 ? stations.indexWhere((s) => s > freq) : stations.lastIndexWhere((s) => s < freq));
    if (cur != null) idx = (cur + dir).clamp(0, stations.length - 1);
    if (idx < 0) idx = dir > 0 ? stations.length - 1 : 0;
    _tuneTo(stations[idx]);
  }

  void _enter() {
    if (level == 0 && locked != null) {
      setState(() {
        artist = kArtists[locked!];
        albumIdx = 0;
        level = 1;
      });
    } else if (level == 1) {
      setState(() {
        album = artist!.albums[albumIdx];
        preset = -1;
        level = 2;
      });
    }
  }

  void _back() => setState(() {
        if (level == 2) {
          level = 1;
          album = null;
        } else if (level == 1) {
          level = 0;
          artist = null;
        }
      });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_wood1, _wood2])),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        children: [
          Row(children: [
            if (level > 0) ...[RoundBtn(icon: Icons.arrow_back, size: 34, onTap: _back, bg: _brass.o(.25), color: _brass), const SizedBox(width: 10)],
            Flexible(child: Text('SAP · HI-FI 200', maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(11.5, color: _brass, weight: FontWeight.w700, spacing: 2))),
            const Spacer(),
            _led(level == 2 && preset >= 0 ? const Color(0xFFFF3B30) : (locked != null || level > 0 ? const Color(0xFF3CFF7A) : const Color(0xFF3A3A3A))),
            const SizedBox(width: 6),
            Text(level == 0 ? 'FM' : (level == 1 ? 'ÁLBUM' : 'MEMÓRIA'), style: mono(10.5, color: _brass.o(.8))),
          ]),
          const SizedBox(height: 10),
          _display(),
          const SizedBox(height: 14),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, a) => SlideTransition(
                position: Tween(begin: const Offset(0, .3), end: Offset.zero).animate(a),
                child: FadeTransition(opacity: a, child: child),
              ),
              child: KeyedSubtree(
                key: ValueKey(level),
                child: level == 0 ? _dialPanel() : (level == 1 ? _knobPanel() : _presetsPanel()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _led(Color c) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c, boxShadow: [BoxShadow(color: c.o(.8), blurRadius: 8)]),
      );

  // ----------------------------------------------------------------- display
  Widget _display() {
    return Container(
      height: 118,
      decoration: BoxDecoration(
        color: const Color(0xFF140C06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _brass.o(.6), width: 2),
        boxShadow: [BoxShadow(color: _amber.o(.12), blurRadius: 24)],
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: tick,
        builder: (context, _) {
          final lk = locked;
          Widget content;
          if (level == 0) {
            content = Row(children: [
              Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('MHz', style: mono(10, color: _amber.o(.6))),
                Text(freq.toStringAsFixed(1), style: mono(40, color: _amber, weight: FontWeight.w700)),
              ]),
              const SizedBox(width: 16),
              Expanded(
                child: lk != null
                    ? Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(kArtists[lk].name.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: mono(13, color: _amber, weight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(kArtists[lk].genre, maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(10.5, color: _amber.o(.7))),
                        const SizedBox(height: 6),
                        Text(tick.value < .5 ? '● SINTONIZADO' : '○ SINTONIZADO', maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(10, color: const Color(0xFF3CFF7A))),
                      ])
                    : Text('— SEM SINAL —', style: mono(12, color: _amber.o(.5))),
              ),
            ]);
          } else if (level == 1) {
            final al = artist!.albums[albumIdx];
            content = Row(children: [
              AlbumArt(al, size: 82, radius: 8),
              const SizedBox(width: 14),
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(al.title.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: mono(13, color: _amber, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(artist!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(10.5, color: _amber.o(.7))),
                  Text('${al.year} · ${al.tracks.length} FAIXAS', style: mono(10.5, color: _amber.o(.7))),
                ]),
              ),
            ]);
          } else {
            final t = preset >= 0 ? album!.tracks[preset] : null;
            final txt = t == null ? 'ESCOLHA UMA TECLA DE MEMÓRIA  ' : '${t.title.toUpperCase()}  ·  ${album!.artist.name.toUpperCase()}  ·  ';
            content = Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRect(
                child: SizedBox(
                  height: 28,
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    maxWidth: double.infinity,
                    child: Transform.translate(
                      offset: Offset(-((tick.value * 2) % 1) * txt.length * 17.0, 0),
                      child: Text(txt * 4, maxLines: 1, softWrap: false, style: mono(22, color: _amber, weight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _vu(t != null),
            ]);
          }
          return Stack(fit: StackFit.expand, children: [
            Padding(padding: const EdgeInsets.all(14), child: content),
            if (level == 0 && lk == null)
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _NoisePainter((tick.value * 60).floor(), noise)))),
          ]);
        },
      ),
    );
  }

  Widget _vu(bool on) {
    return SizedBox(
      height: 34,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < 24; i++)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 1),
              height: on ? 6 + 28 * (.5 + .5 * math.sin(tick.value * math.pi * 8 + i * .9 + math.cos(i * 1.7) * 2)).abs() * (1 - i / 40) : 4,
              decoration: BoxDecoration(color: i > 18 ? const Color(0xFFFF4D3D) : _amber.o(on ? 1 : .3), borderRadius: BorderRadius.circular(1)),
            ),
          ),
      ]),
    );
  }

  // -------------------------------------------------------------------- dial
  Widget _dialPanel() {
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 190),
              child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0DFB0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _brass, width: 3),
            boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: LayoutBuilder(builder: (context, c) {
            double f2x(double f) => 16 + (f - fMin) / (fMax - fMin) * (c.maxWidth - 32);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _tuneTo(fMin + (d.localPosition.dx - 16) / (c.maxWidth - 32) * (fMax - fMin)),
              onHorizontalDragUpdate: (d) {
                fa.stop();
                setState(() => freq = (freq + d.delta.dx / (c.maxWidth - 32) * (fMax - fMin)).clamp(fMin, fMax));
              },
              child: CustomPaint(
                painter: _DialPainter(freq, stations, [for (final a in kArtists) a.color], locked),
                child: Stack(children: [
                  Positioned(
                    left: f2x(freq) - 22,
                    bottom: 6,
                    child: Container(
                      width: 44,
                      height: 22,
                      decoration: BoxDecoration(color: const Color(0xFFE5383B), borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(color: Colors.black.o(.4), blurRadius: 4)]),
                      alignment: Alignment.center,
                      child: Icon(Icons.unfold_more, size: 16, color: Colors.white.o(.9)),
                    ),
                  ),
                ]),
              ),
            );
          }),
        ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          _brassBtn(Icons.skip_previous, () => _step(-1)),
          const SizedBox(width: 10),
          Expanded(
            child: Pressable(
              onTap: locked != null ? _enter : null,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: locked != null ? 1 : .4,
                child: Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF2C867), Color(0xFFB07C1F)]),
                    boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: Text(locked != null ? 'ABRIR ESTAÇÃO  ▸' : 'ARRASTE O PONTEIRO', style: mono(12.5, color: const Color(0xFF2A1708), weight: FontWeight.w700, spacing: 1)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _brassBtn(Icons.skip_next, () => _step(1)),
        ]),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _brassBtn(IconData i, VoidCallback f) => Pressable(
        onTap: f,
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF2C867), Color(0xFF8A5E14)]),
            boxShadow: [BoxShadow(color: Colors.black.o(.5), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Icon(i, color: const Color(0xFF2A1708)),
        ),
      );

  // -------------------------------------------------------------------- knob
  Widget _knobPanel() {
    final albums = artist!.albums;
    return LayoutBuilder(builder: (context, c) {
      final d = math.min(c.maxWidth * .74, c.maxHeight - 70);
      return Column(children: [
        Expanded(
          child: Center(
            child: _Knob(
              size: d,
              count: albums.length,
              index: albumIdx,
              labels: [for (final a in albums) '${a.year}'],
              onChanged: (i) => setState(() => albumIdx = i),
            ),
          ),
        ),
        Pressable(
          onTap: _enter,
          child: Container(
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF2C867), Color(0xFFB07C1F)]),
            ),
            child: Text('ABRIR ÁLBUM  ▸', style: mono(12.5, color: const Color(0xFF2A1708), weight: FontWeight.w700, spacing: 1)),
          ),
        ),
        const SizedBox(height: 4),
      ]);
    });
  }

  // ----------------------------------------------------------------- presets
  Widget _presetsPanel() {
    final al = album!;
    final n = al.tracks.length;
    return LayoutBuilder(builder: (context, c) {
      final rows = (n / 2).ceil();
      final bh = ((c.maxHeight - (rows - 1) * 10) / rows).clamp(44.0, 74.0);
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            for (var r = 0; r < rows; r++)
              Padding(
                padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : 10),
                child: Row(children: [
                  for (var k = 0; k < 2; k++) ...[
                    if (k == 1) const SizedBox(width: 10),
                    Expanded(child: r * 2 + k < n ? _presetKey(al, r * 2 + k, bh) : SizedBox(height: bh)),
                  ],
                ]),
              ),
          ],
        ),
      );
    });
  }

  Widget _presetKey(Album al, int i, double h) {
    final on = preset == i;
    final t = al.tracks[i];
    return GestureDetector(
      onTap: () => setState(() => preset = on ? -1 : i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: h,
        transform: Matrix4.translationValues(0, on ? 4 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: on ? const [Color(0xFFB08A3E), Color(0xFF6E4E14)] : const [Color(0xFFF1D28A), Color(0xFFB98B2C)]),
          boxShadow: on ? [] : [BoxShadow(color: Colors.black.o(.55), blurRadius: 6, offset: const Offset(0, 5))],
        ),
        child: Row(children: [
          Text('${i + 1}', style: mono(20, color: const Color(0xFF2A1708), weight: FontWeight.w700)),
          const SizedBox(width: 8),
          Expanded(child: Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(11.5, color: const Color(0xFF2A1708), weight: FontWeight.w700, height: 1.15))),
          _led(on ? const Color(0xFFFF3B30) : const Color(0xFF5A2A20)),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------------ knob
class _Knob extends StatefulWidget {
  final double size;
  final int count;
  final int index;
  final List<String> labels;
  final ValueChanged<int> onChanged;
  const _Knob({required this.size, required this.count, required this.index, required this.labels, required this.onChanged});

  @override
  State<_Knob> createState() => _KnobState();
}

class _KnobState extends State<_Knob> with SingleTickerProviderStateMixin {
  late final AnimationController ac = AnimationController.unbounded(vsync: this, value: widget.index.toDouble());
  static const sweep = math.pi * 1.5; // 270°

  @override
  void dispose() {
    ac.dispose();
    super.dispose();
  }

  double get step => widget.count <= 1 ? 0 : sweep / (widget.count - 1);

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final c = Offset(s / 2, s / 2);
    return SizedBox(
      width: s,
      height: s,
      child: GestureDetector(
        onPanUpdate: (d) {
          ac.stop();
          final p = d.localPosition - c;
          final prev = p - d.delta;
          var da = p.direction - prev.direction;
          while (da > math.pi) {
            da -= math.pi * 2;
          }
          while (da < -math.pi) {
            da += math.pi * 2;
          }
          ac.value = (ac.value + da / step).clamp(0.0, widget.count - 1.0);
          widget.onChanged(ac.value.round());
        },
        onPanEnd: (_) => ac.animateTo(ac.value.round().toDouble(), duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack),
        onTapDown: (d) {
          // toque nos rótulos ao redor seleciona a posição
          final p = d.localPosition - c;
          if (p.distance > s * .36) {
            var a = p.direction + math.pi * 1.25; // 0 = início do arco
            while (a < 0) {
              a += math.pi * 2;
            }
            a = a % (math.pi * 2);
            final i = (a / step).round();
            if (i >= 0 && i < widget.count && a <= sweep + step / 2) {
              ac.animateTo(i.toDouble(), duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
              widget.onChanged(i);
            }
          }
        },
        child: AnimatedBuilder(
          animation: ac,
          builder: (context, _) {
            final angle = -math.pi * 1.25 + ac.value * step;
            return Stack(alignment: Alignment.center, children: [
              CustomPaint(size: Size(s, s), painter: _KnobScalePainter(widget.count, ac.value, sweep)),
              for (var i = 0; i < widget.count; i++)
                Positioned(
                  left: c.dx + math.cos(-math.pi * 1.25 + i * step) * s * .46 - 22,
                  top: c.dy + math.sin(-math.pi * 1.25 + i * step) * s * .46 - 9,
                  width: 44,
                  child: Text(widget.labels[i], textAlign: TextAlign.center, style: mono(11, color: (ac.value - i).abs() < .5 ? _amber : _brass.o(.6), weight: FontWeight.w700)),
                ),
              Transform.rotate(
                angle: angle + math.pi / 2,
                child: Container(
                  width: s * .62,
                  height: s * .62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(colors: [Color(0xFF2C2C2E), Color(0xFF6C6C70), Color(0xFF2C2C2E), Color(0xFF6C6C70), Color(0xFF2C2C2E)]),
                    border: Border.all(color: _brass, width: 3),
                    boxShadow: [BoxShadow(color: Colors.black.o(.6), blurRadius: 16, offset: const Offset(0, 8))],
                  ),
                  alignment: Alignment.topCenter,
                  child: Container(margin: EdgeInsets.only(top: s * .035), width: 6, height: s * .12, decoration: BoxDecoration(color: _amber, borderRadius: BorderRadius.circular(3), boxShadow: [BoxShadow(color: _amber.o(.8), blurRadius: 8)])),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _KnobScalePainter extends CustomPainter {
  final int count;
  final double value, sweep;
  _KnobScalePainter(this.count, this.value, this.sweep);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * .38;
    final p = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const n = 30;
    for (var i = 0; i <= n; i++) {
      final a = -math.pi * 1.25 + sweep * i / n;
      final on = (i / n) * (count - 1) <= value + .01;
      p.color = on ? _amber : _brass.o(.35);
      final r1 = r + (i % 3 == 0 ? 0 : 5), r2 = r + 12;
      canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r1, c + Offset(math.cos(a), math.sin(a)) * r2, p);
    }
  }

  @override
  bool shouldRepaint(_KnobScalePainter old) => old.value != value || old.count != count;
}

// ------------------------------------------------------------------------ dial
class _DialPainter extends CustomPainter {
  final double freq;
  final List<double> stations;
  final List<Color> colors;
  final int? locked;
  _DialPainter(this.freq, this.stations, this.colors, this.locked);

  @override
  void paint(Canvas canvas, Size size) {
    const ink = Color(0xFF3B2A12);
    final w = size.width - 32;
    double f2x(double f) => 16 + (f - 88) / 20 * w;
    final p = Paint()
      ..color = ink
      ..strokeWidth = 1.4;
    final baseY = size.height * .62;
    for (var i = 0; i <= 200; i++) {
      final f = 88 + i * .1;
      final x = f2x(f);
      final major = i % 10 == 0;
      final mid = i % 5 == 0;
      canvas.drawLine(Offset(x, baseY), Offset(x, baseY - (major ? 24 : (mid ? 15 : 8))), p);
      if (major && (i ~/ 10) % 2 == 0) {
        final tp = TextPainter(text: TextSpan(text: '${f.round()}', style: mono(10.5, color: ink, weight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, baseY + 3));
      }
    }
    canvas.drawLine(Offset(16, baseY), Offset(size.width - 16, baseY), p);
    for (var i = 0; i < stations.length; i++) {
      final x = f2x(stations[i]);
      final lk = locked == i;
      canvas.drawCircle(Offset(x, 28), lk ? 7.5 : 5, Paint()..color = colors[i]);
      if (lk) {
        canvas.drawCircle(Offset(x, 28), 11, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFFE5383B));
      }
      final tp = TextPainter(text: TextSpan(text: kArtists[i].initials, style: mono(8.5, color: ink, weight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, 40));
    }
    // ponteiro
    final nx = f2x(freq);
    canvas.drawLine(Offset(nx, 8), Offset(nx, size.height - 6), Paint()
      ..color = const Color(0xFFE5383B)
      ..strokeWidth = 2.6);
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.freq != freq || old.locked != locked;
}

class _NoisePainter extends CustomPainter {
  final int seed;
  final double amount;
  _NoisePainter(this.seed, this.amount);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final p = Paint();
    final n = (260 * amount).round() + 40;
    for (var i = 0; i < n; i++) {
      p.color = Colors.white.o(.1 + rnd.nextDouble() * .5 * amount);
      canvas.drawRect(Rect.fromLTWH(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height, 2 + rnd.nextDouble() * 12, 1.5), p);
    }
  }

  @override
  bool shouldRepaint(_NoisePainter old) => old.seed != seed;
}
