import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'gesichter.dart';
import 'orte.dart';
import 'saal.dart';

/// Ein Gespräch im Kino, Satz für Satz. Gesprochene Sätze blättern selbst weiter, der letzte wartet.
class Gespraech extends StatefulWidget {
  const Gespraech({super.key, required this.reden, required this.worte, required this.stimme, this.titel, this.unter, this.weiter, required this.onFertig, this.onZu});
  final List<Rede> reden;
  final Kinoworte worte;
  final Kapitelstimme stimme;

  /// Über dem ersten Satz.
  final String? titel, unter;

  /// Was auf dem Knopf am letzten Satz steht.
  final String? weiter;
  final VoidCallback onFertig;
  final VoidCallback? onZu;

  @override
  State<Gespraech> createState() => _GespraechState();
}

class _GespraechState extends State<Gespraech> with SingleTickerProviderStateMixin {
  int _nr = 0;
  bool _fertig = false;
  Timer? _bald;
  late final _mund = AnimationController(vsync: this);

  Rede get _r => widget.reden[_nr];
  bool get _letzte => _nr == widget.reden.length - 1;

  @override
  void initState() {
    super.initState();
    unawaited(_sprich());
  }

  @override
  void dispose() {
    _bald?.cancel();
    _mund.dispose();
    widget.stimme.stopp();
    super.dispose();
  }

  Future<void> _sprich() async {
    final nr = _nr, r = _r;
    // Der Mund geht so lange, wie die Zeile dauert, dann steht das Bild wieder.
    _mund.duration = widget.stimme.dauer(r.wer, r.text.text);
    if (r.wer.isNotEmpty) unawaited(_mund.forward(from: 0));
    if (!await widget.stimme.sprich(r.wer, r.text.text) || !mounted || nr != _nr || _letzte) return;
    _bald = Timer(const Duration(milliseconds: 420), _weiter);
  }

  void _weiter() {
    _bald?.cancel();
    if (_fertig) return;
    if (_letzte) return _schluss();
    setState(() => _nr++);
    unawaited(_sprich());
  }

  void _schluss() {
    if (_fertig) return;
    _fertig = true;
    _bald?.cancel();
    widget.stimme.stopp();
    widget.onFertig();
  }

  /// Wer am selben Ort in dieser Szene vorkommt.
  List<String> get _leute {
    // Nur das Stück der Szene, das am Stück an diesem Ort spielt.
    var a = _nr, b = _nr;
    while (a > 0 && widget.reden[a - 1].ort == _r.ort) {
      a--;
    }
    while (b < widget.reden.length - 1 && widget.reden[b + 1].ort == _r.ort) {
      b++;
    }
    final alle = <String>[];
    for (var i = a; i <= b; i++) {
      final wer = widget.reden[i].wer;
      if (wer.isNotEmpty && !alle.contains(wer)) alle.add(wer);
    }
    // Zu viele Köpfe passen nicht nebeneinander: dann nur, wer schon da ist oder gleich redet.
    if (alle.length <= 3) return alle;
    final nah = <String>[];
    for (var i = _nr; i >= a && nah.length < 3; i--) {
      final wer = widget.reden[i].wer;
      if (wer.isNotEmpty && !nah.contains(wer)) nah.add(wer);
    }
    return [for (final x in alle) if (nah.contains(x)) x];
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), hoehe = MediaQuery.sizeOf(context).height;
    final flach = hoehe < 480;
    final bild = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: Ortsbild(_r.ort))),
        _Koepfe(leute: _leute, spricht: _r.wer, namen: widget.worte.leute.map((k, v) => MapEntry(k, v.text)), mund: _mund),
        if (widget.titel case final t? when _nr == 0)
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(breit ? 48 : 18, breit ? 120 : 64, 18, breit ? 24 : 12),
              decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00120605), Color(0xF2120605)])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.unter ?? '', style: s.marke.copyWith(fontSize: breit ? 21 : 16, color: f.akzentHell)),
                  Semantics(header: true, child: Text(t, style: s.titel.copyWith(fontSize: breit ? 60 : flach ? 28 : 36, height: 1.05, color: const Color(0xFFFFF3D6)))),
                ],
              ),
            ),
          ),
      ],
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_r.wer.isNotEmpty) ...[Text(widget.worte.leute[_r.wer]?.text ?? _r.wer, style: s.marke.copyWith(fontSize: breit ? 22 : 17, color: f.akzentHell)), const SizedBox(height: 4)],
        Semantics(liveRegion: true, child: Text(_r.text.text, style: (_r.wer.isEmpty ? s.kursiv : s.text).copyWith(fontSize: breit ? 30 : flach ? 19 : 22, height: 1.27, color: _r.wer.isEmpty ? f.papierLeise : f.papier))),
      ],
    );
    final knoepfe = Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        MKnopf(key: const ValueKey('kino-weiter'), text: _letzte ? widget.weiter ?? l.kino_naechster : l.kino_naechster, icon: Icons.chevron_right_rounded, onPressed: _weiter),
        if (!_letzte) MKnopf(key: const ValueKey('kino-skip'), text: l.kino_ueberspringen, art: MKnopfArt.leise, onPressed: _schluss),
      ],
    );
    final seite = breit || flach;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _weiter,
      child: Column(
        children: [
          Expanded(child: bild),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: f.grund, border: Border(top: BorderSide(color: f.akzent.withValues(alpha: 0.7), width: 2))),
            padding: EdgeInsets.fromLTRB(breit ? 48 : 18, breit ? 22 : 12, breit ? 48 : 18, rand.bottom + (breit ? 26 : 14)),
            height: breit ? 230 : flach ? 150 : null,
            constraints: seite ? null : BoxConstraints(minHeight: math.min(236, hoehe * 0.4), maxHeight: hoehe * 0.6),
            child: seite
                ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Align(alignment: Alignment.topLeft, child: SingleChildScrollView(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1000), child: text)))), const SizedBox(width: 24), knoepfe])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Flexible(child: ConstrainedBox(constraints: BoxConstraints(minHeight: math.min(124, hoehe * 0.16)), child: SingleChildScrollView(child: text))), const SizedBox(height: 10), knoepfe]),
          ),
        ],
      ),
    );
  }
}

class _Koepfe extends StatelessWidget {
  const _Koepfe({required this.leute, required this.spricht, required this.namen, required this.mund});
  final List<String> leute;
  final String spricht;
  final Map<String, String> namen;
  final AnimationController mund;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final n = leute.length;
          if (n == 0) return const SizedBox();
          final h = math.min(box.maxHeight * 0.78, box.maxWidth * 0.94 / (n == 1 ? 0.8 : 0.62 * n) * 1.2), w = h * 0.8, ruhig = MBewegung.ruhig(context);
          final schritt = n < 2 ? 0.0 : math.min((box.maxWidth * 0.96 - w) / (n - 1), w * 1.15), links = (box.maxWidth - schritt * (n - 1) - w) / 2;
          Widget kopf(int i) {
            final wer = leute[i], an = wer == spricht;
            return Positioned(
              key: ValueKey(wer),
              left: links + i * schritt,
              bottom: 0,
              child: AnimatedScale(
                scale: an ? 1.05 : 0.93,
                alignment: Alignment.bottomCenter,
                duration: ruhig ? Duration.zero : const Duration(milliseconds: 190),
                curve: Curves.easeOutBack,
                child: Semantics(label: namen[wer], child: RepaintBoundary(child: CustomPaint(size: Size(w, h), painter: Kopfbild(wer, an: an, mund: an && !ruhig ? mund : null, hoert: spricht.isNotEmpty)))),
              ),
            );
          }

          final vorn = leute.indexOf(spricht);
          return Stack(clipBehavior: Clip.hardEdge, children: [for (var i = 0; i < n; i++) if (i != vorn) kopf(i), if (vorn >= 0) kopf(vorn)]);
        },
      );
}

/// Ein Kopf aus Papier, der spricht, solange [mund] läuft.
class Kopfbild extends CustomPainter {
  Kopfbild(this.wer, {this.an = false, this.mund, this.hoert = false}) : super(repaint: mund);
  final String wer;
  final bool an, hoert;
  final AnimationController? mund;

  @override
  void paint(Canvas c, Size g) {
    c.save();
    final m = g.height / 236;
    c.translate(g.width / 2, g.height - 124 * m);
    c.scale(m);
    var offen = 0.0, lid = 0.0;
    if (mund case final a? when a.isAnimating) {
      // Zwölf Bilder in der Sekunde, wie mit der Schere gelegt.
      final s = (a.value * a.duration!.inMilliseconds / 1000 * 12).floor();
      offen = const [0.0, 0.7, 0.3, 1.0, 0.2, 0.6, 0.0, 0.8, 0.4][(s * 5 + s ~/ 7) % 9];
      lid = s % 43 == 40 || s % 43 == 41 ? 1 : 0;
      if (s % 24 < 12) c.translate(0, -1.2);
    }
    maleGesicht(c, wer, offen: offen, lid: lid, matt: an || !hoert ? 0 : 1);
    c.restore();
  }

  @override
  bool shouldRepaint(Kopfbild alt) => alt.wer != wer || alt.an != an || alt.mund != mund || alt.hoert != hoert;
}
