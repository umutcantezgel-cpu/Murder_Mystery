import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'klopfen_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';

/// Durch den Fels klopfen ([KlopfenSpiel]). Von drüben kommen Schläge, man sucht
/// die Buchstaben auf der Schiefertafel. Dann klopft man selbst: tippen, kurz
/// warten, wieder tippen. Alles Hörbare steht auch als Kreidestrich da.
class Klopfen extends StatefulWidget {
  const Klopfen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Klopfen> createState() => _KlopfenState();
}

class _KlopfenState extends AufgabeZustand<Klopfen> {
  late final KlopfenSpiel _spiel = KlopfenSpiel(widget.szene)..uebernimm(widget.vorher);
  _Wandbild? _bild;

  /// Die Schläge von drüben: Zeit, Buchstabe, Gruppe.
  List<(double, int, int)> _plan = const [];
  double _uhr = 0, _still = 0, _pause = 0;
  int _gespielt = 0;

  /// Wellen im Fels: Ort und Alter. Von drüben kommen sie aus dem Spalt.
  final List<(Offset?, double)> _wellen = [];
  final List<List<int>> _striche = [];

  /// Feld der Tafel, auf dem Pfeiltasten und Controller stehen, und was der Tipp zeigt.
  int _feld = 0, _tippFeld = -1;
  bool _tastatur = false;

  static const _schlag = 0.34, _gruppe = 0.86, _zeichen = 1.5, _stille = 1.15;

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get richtig => _spiel.phase == KlopfPhase.fertig;
  @override
  String anleitung(L l) => l.handgriff_klopfen_hilfe_hoeren;
  @override
  void uebernimm() {
    _spiel.uebernimm(widget.vorher);
    _hoere();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pause = 0.9;
      _hoere();
    });
  }

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  /// Lässt es von drüben klopfen.
  void _hoere() {
    if (_spiel.phase != KlopfPhase.hoeren && _spiel.phase != KlopfPhase.lesen) return;
    final wort = _spiel.wort, plan = <(double, int, int)>[];
    var t = 0.5;
    for (var i = 0; i < wort.length; i++) {
      final z = KlopfenSpiel.zeichen(wort[i]);
      if (z == null) continue;
      for (final (g, n) in [(0, z.$1), (1, z.$2)]) {
        for (var k = 0; k < n; k++) {
          plan.add((t, i, g));
          t += _schlag;
        }
        t += g == 0 ? _gruppe - _schlag : _zeichen - _schlag;
      }
    }
    _plan = plan;
    _uhr = 0;
    _gespielt = 0;
    if (_spiel.phase == KlopfPhase.hoeren) {
      _striche
        ..clear()
        ..addAll([for (var i = 0; i < wort.length; i++) [0, 0]]);
    }
    if (ruhig) {
      // Ohne Bewegung steht gleich alles da.
      for (final (_, i, g) in plan) {
        if (_spiel.phase == KlopfPhase.hoeren) _striche[i][g]++;
      }
      _plan = const [];
      if (_spiel.phase == KlopfPhase.hoeren) setState(_spiel.gehoert);
    }
    lebe();
  }

  bool get _spielt => _gespielt < _plan.length;

  @override
  bool takt(double dt) {
    var regt = false;
    if (_pause > 0) {
      _pause -= dt;
      return true;
    }
    if (_spielt) {
      regt = true;
      _uhr += dt;
      while (_spielt && _plan[_gespielt].$1 <= _uhr) {
        final (_, i, g) = _plan[_gespielt++];
        if (_spiel.phase == KlopfPhase.hoeren) _striche[i][g]++;
        _wellen.add((null, 0));
        Klang.instanz.spiele('felsdrueben', laut: 0.9);
      }
      if (!_spielt && _spiel.phase == KlopfPhase.hoeren) _spiel.gehoert();
    }
    for (var i = _wellen.length - 1; i >= 0; i--) {
      final (o, t) = _wellen[i];
      t > 0.8 ? _wellen.removeAt(i) : _wellen[i] = (o, t + dt);
      regt = true;
    }
    // Eine kurze Pause schließt die Gruppe.
    if (_spiel.phase == KlopfPhase.klopfen && _spiel.schlaege > 0 && !ruhig) {
      _still += dt;
      regt = true;
      if (_still >= _stille) _gruppeZu();
    }
    return regt;
  }

  void _klopfe(Offset? o) {
    if (ende || _spiel.phase != KlopfPhase.klopfen || _spielt) return;
    _spiel.klopf();
    _still = 0;
    if (!ruhig) _wellen.add((o ?? _bild?.wand.center, 0));
    Klang.instanz.spiele('felsklopf');
    Haptics.medium();
    melde(null);
    lebe();
  }

  void _gruppeZu() {
    if (_spiel.phase != KlopfPhase.klopfen || _spiel.schlaege == 0) return;
    final l = L.of(context), b = _spiel.buchstabe, gut = _spiel.gruppe();
    _still = 0;
    _tippFeld = -1;
    if (gut == null) return setState(() {});
    if (!gut) {
      fehler++;
      stoss = 0;
      Klang.instanz.spiele('pech', laut: 0.4);
      melde(l.handgriff_klopfen_verzaehlt(b), sekunden: 7);
      return lebe();
    }
    Klang.instanz.spiele('stift', laut: 0.6);
    setState(() {});
    if (_spiel.ganz) _schrittFertig(_spiel.jetzt!.worte[_spiel.wahl!].text);
  }

  void _schrittFertig(String text) {
    _spiel.weiter();
    _tippFeld = -1;
    merke();
    if (_spiel.phase == KlopfPhase.fertig) return pruefe();
    if (text.isNotEmpty) melde(text, sekunden: 9);
    // Erst wird zu Ende gelesen, dann klopft es wieder.
    _pause = text.isEmpty ? 0.6 : math.max(1.6, (Vorleser.dauer(context, text)?.inMilliseconds ?? 0) / 1000 + 0.5);
    _hoere();
    lebe();
  }

  void _tippeBuchstabe(int f) {
    if (ende || _spiel.phase != KlopfPhase.lesen) return;
    final b = KlopfenSpiel.tafel[f ~/ 5][f % 5], s = _spiel.jetzt!;
    if (!_spiel.lies(b)) {
      fehler++;
      stoss = 0;
      Klang.instanz.spiele('ruettel', laut: 0.4);
      melde(L.of(context).handgriff_klopfen_andersherum, sekunden: 7);
      return lebe();
    }
    Klang.instanz.spiele('stift', laut: 0.6);
    Haptics.light();
    _tippFeld = -1;
    melde(null);
    if (_spiel.ganz) _schrittFertig(s.text);
  }

  void _waehle(int i) {
    if (ende || _spiel.phase != KlopfPhase.waehlen || _spiel.verworfen.contains(i)) return;
    final w = _spiel.jetzt!.worte[i];
    Klang.instanz.spiele('zettel', laut: 0.6);
    if (_spiel.waehle(i)) {
      melde(null);
    } else {
      fehler++;
      melde(w.text, sekunden: 9);
    }
    lebe();
  }

  @override
  String? hilf(L l) {
    switch (_spiel.phase) {
      case KlopfPhase.hoeren || KlopfPhase.fertig:
        return null;
      case KlopfPhase.waehlen:
        final schlecht = [for (final (i, w) in _spiel.jetzt!.worte.indexed) if (!w.gut && !_spiel.verworfen.contains(i)) i];
        if (schlecht.isEmpty) return null;
        final w = _spiel.jetzt!.worte[schlecht.first];
        setState(() => _spiel.verworfen.add(schlecht.first));
        return w.text;
      case KlopfPhase.lesen || KlopfPhase.klopfen:
        final z = KlopfenSpiel.zeichen(_spiel.buchstabe)!;
        setState(() => _tippFeld = (z.$1 - 1) * 5 + z.$2 - 1);
        return _spiel.phase == KlopfPhase.lesen ? l.handgriff_klopfen_tipp_lesen : l.handgriff_klopfen_tipp_klopfen;
    }
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey;
    if (_spiel.phase == KlopfPhase.klopfen) {
      if (handgriffDruck.contains(k)) {
        if (e is KeyDownEvent) _klopfe(null);
        return true;
      }
      if (k == LogicalKeyboardKey.arrowRight) {
        if (e is KeyDownEvent) _gruppeZu();
        return true;
      }
      return handgriffPfeile.contains(k);
    }
    final wahl = _spiel.phase == KlopfPhase.waehlen, n = wahl ? _spiel.jetzt!.worte.length : 25;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      final d = switch (k) { LogicalKeyboardKey.arrowRight => 1, LogicalKeyboardKey.arrowLeft => -1, LogicalKeyboardKey.arrowDown => wahl ? 1 : 5, _ => wahl ? -1 : -5 };
      setState(() {
        if (_tastatur && _feld + d >= 0 && _feld + d < n) _feld += d;
        if (_feld >= n) _feld = 0;
        _tastatur = true;
      });
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent && _tastatur) wahl ? _waehle(_feld.clamp(0, n - 1)) : _tippeBuchstabe(_feld);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), p = _spiel.phase;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: _spiel.schritte.length < 2 ? null : l.handgriff_klopfen_stand(math.min(_spiel.schritt + 1, _spiel.schritte.length), _spiel.schritte.length),
      onZurueck: onZurueck,
      onTipp: ende || p == KlopfPhase.hoeren ? null : tipp,
      onTaste: _taste,
      tasten: p == KlopfPhase.klopfen ? [HandgriffTaste(l.handgriff_tasten_klopfen, taste: 'E', pad: 'A')] : null,
      werkzeuge: [
        if (p == KlopfPhase.lesen || p == KlopfPhase.hoeren)
          HandgriffWerkzeug(l.handgriff_klopfen_nochmal, Icons.hearing_rounded, gewaehlt: _spielt, onTap: () {
            if (!_spielt) _hoere();
          }),
        if (p == KlopfPhase.klopfen) HandgriffWerkzeug(_spiel.reihe == 0 ? l.handgriff_klopfen_reihe_fertig : l.handgriff_klopfen_spalte_fertig, Icons.more_horiz_rounded, gewaehlt: false, onTap: _gruppeZu),
      ],
      meldung: meldung ??
          switch (p) {
            KlopfPhase.hoeren => l.handgriff_klopfen_hilfe_hoeren,
            KlopfPhase.lesen => l.handgriff_klopfen_hilfe_lesen,
            KlopfPhase.waehlen => l.handgriff_klopfen_hilfe_waehlen,
            KlopfPhase.klopfen => _spiel.reihe == 0 ? l.handgriff_klopfen_hilfe_reihe(_spiel.buchstabe) : l.handgriff_klopfen_hilfe_spalte(_spiel.buchstabe),
            KlopfPhase.fertig => null,
          },
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context);
          final frei = Rect.fromLTRB(12, polster.top + HandgriffRahmen.oben, s.width - 12, math.max(polster.top + HandgriffRahmen.oben + 260, s.height - polster.bottom - HandgriffRahmen.unten - 44));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = _Wandbild(s, frei, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          final b = _bild!, lesen = p == KlopfPhase.lesen;
          return Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                container: true,
                button: p == KlopfPhase.klopfen,
                label: _ansage(l),
                onTap: p == KlopfPhase.klopfen ? () => _klopfe(null) : null,
                child: GestureDetector(
                  key: const Key('klopfen-wand'),
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapDown: (d) => _klopfe(d.localPosition),
                  child: CustomPaint(
                    painter: _WandMaler(
                      b,
                      spiel: _spiel,
                      striche: _striche,
                      wellen: [..._wellen],
                      ruck: stoss < 0.4 && !ruhig ? math.sin(stoss * 50) * (0.4 - stoss) * 14 : 0,
                      marke: _tastatur && lesen ? _feld : -1,
                      tipp: _tippFeld,
                    ),
                  ),
                ),
              ),
              if (lesen)
                for (var f = 0; f < 25; f++)
                  Positioned.fromRect(
                    rect: b.buchstabe(f),
                    child: Semantics(
                      container: true,
                      button: true,
                      label: KlopfenSpiel.tafel[f ~/ 5][f % 5],
                      onTap: () => _tippeBuchstabe(f),
                      child: GestureDetector(
                        key: ValueKey('tafel-${KlopfenSpiel.tafel[f ~/ 5][f % 5]}'),
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: () {
                          if (_tastatur) setState(() => _tastatur = false);
                          _tippeBuchstabe(f);
                        },
                      ),
                    ),
                  ),
              if (p == KlopfPhase.waehlen)
                Positioned.fromRect(
                  rect: b.wand,
                  child: Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final (i, w) in _spiel.jetzt!.worte.indexed)
                          _Wortzettel(w.wort, key: ValueKey('wort-$i'), schief: (i - 1) * 0.03, weg: _spiel.verworfen.contains(i), marke: _tastatur && _feld == i, onTap: () => _waehle(i)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Für Bildschirmleser: was gerade geklopft wurde.
  String _ansage(L l) {
    if (_spiel.phase == KlopfPhase.lesen && _spiel.weit < _striche.length) return l.handgriff_klopfen_ansage(_striche[_spiel.weit][0], _striche[_spiel.weit][1]);
    return l.handgriff_klopfen_fels;
  }
}

class _Wortzettel extends StatelessWidget {
  const _Wortzettel(this.wort, {super.key, required this.schief, required this.weg, required this.marke, required this.onTap});

  final String wort;
  final double schief;
  final bool weg, marke;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: schief,
        child: Semantics(
          button: !weg,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: weg ? null : onTap,
            child: AnimatedOpacity(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
              opacity: weg ? 0.42 : 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4ECD8),
                  border: Border.all(color: marke ? const Color(0xFFFFC46B) : const Color(0x22000000), width: marke ? 3 : 1),
                  boxShadow: const [BoxShadow(color: Color(0x99080402), blurRadius: 8, offset: Offset(2, 5))],
                ),
                child: Text(wort, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 3, color: const Color(0xFF2F251E), decoration: weg ? TextDecoration.lineThrough : null)),
              ),
            ),
          ),
        ),
      );
}

/// Maße und alles, was stehen bleibt: Fels, Spalt, Papierstreifen und Schiefertafel.
class _Wandbild {
  _Wandbild(this.pixel, this.frei, double dichte) {
    final breit = frei.width > frei.height * 1.15;
    final seite = breit ? math.min(frei.height, frei.width * 0.46) : math.min(frei.width, frei.height * 0.52);
    tafel = breit ? Rect.fromLTWH(frei.right - seite, frei.center.dy - seite / 2, seite, seite) : Rect.fromLTWH(frei.center.dx - seite / 2, frei.bottom - seite, seite, seite);
    final streifen = math.min(92.0, frei.height * 0.17);
    zettel = breit ? Rect.fromLTWH(frei.left, frei.bottom - streifen, frei.width - seite - 24, streifen) : Rect.fromLTWH(frei.left, tafel.top - 12 - streifen, frei.width, streifen);
    wand = Rect.fromLTRB(frei.left, frei.top, breit ? tafel.left - 24 : frei.right, zettel.top - 10);
    spalt = Offset(wand.center.dx, wand.center.dy);
    grund = rastere(pixel * dichte, (c) {
      c.scale(dichte);
      const u = 6.0;
      c
        ..save()
        ..scale(u);
      Untergrund(c, pixel / u, 47, farbe: const Color(0xFF4A4641)).male('stein');
      c.restore();
      _male(c);
    });
  }

  final Size pixel;
  final Rect frei;
  late final Rect wand, zettel, tafel;
  late final Offset spalt;
  late final ui.Image grund;

  double get feld => tafel.width / 6.1;

  /// Rechteck eines Buchstabens auf der Tafel.
  Rect buchstabe(int f) => Rect.fromLTWH(tafel.left + feld * (0.98 + f % 5), tafel.top + feld * (0.98 + f ~/ 5), feld, feld);

  static void kreide(Canvas c, String t, Offset m, double gross, Color f) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: gross, height: 1, fontWeight: FontWeight.w800, color: f)), textDirection: TextDirection.ltr)..layout();
    p.paint(c, m - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  /// [n] Kreidestriche um [m]; der fünfte liegt quer über den vieren.
  static void striche(Canvas c, int n, Offset m, double hoch, Color f, {double? dick}) {
    final p = Paint()..color = f..strokeWidth = dick ?? hoch * 0.17..strokeCap = StrokeCap.round, w = hoch * 0.36, k = math.min(n, 4);
    for (var i = 0; i < n; i++) {
      if (i == 4) {
        c.drawLine(m.translate(-w * 2, hoch * 0.34), m.translate(w * 2, -hoch * 0.34), p);
      } else if (i < 4) {
        final x = (i - (k - 1) / 2) * w;
        c.drawLine(m.translate(x + (i.isEven ? 0.6 : -0.4), -hoch / 2), m.translate(x, hoch / 2), p);
      } else {
        c.drawLine(m.translate(w * (2.6 + (i - 5) * 1.0), -hoch / 2), m.translate(w * (2.6 + (i - 5) * 1.0), hoch / 2), p);
      }
    }
  }

  void _male(Canvas c) {
    c.drawRect(Offset.zero & pixel, Paint()..color = const Color(0x55060810));
    // Der Spalt: ein Riss, hinter dem jemand eine Lampe hat.
    final h = wand.height, m = spalt;
    Path riss(double k) => Path()
      ..moveTo(m.dx - h * 0.05 * k, m.dy + h * 0.52)
      ..lineTo(m.dx - h * 0.09 * k, m.dy + h * 0.24)
      ..lineTo(m.dx - h * 0.02 * k, m.dy + h * 0.02)
      ..lineTo(m.dx - h * 0.08 * k, m.dy - h * 0.2)
      ..lineTo(m.dx + h * 0.02, m.dy - h * 0.5)
      ..lineTo(m.dx + h * 0.07 * k, m.dy - h * 0.18)
      ..lineTo(m.dx + h * 0.1 * k, m.dy + h * 0.06)
      ..lineTo(m.dx + h * 0.04 * k, m.dy + h * 0.26)
      ..lineTo(m.dx + h * 0.08 * k, m.dy + h * 0.52)
      ..close();
    c
      ..drawCircle(m, h * 0.7, Paint()..shader = ui.Gradient.radial(m, h * 0.7, const [Color(0x66FFB95E), Color(0x00FFB95E)]))
      ..drawPath(riss(1.45), Paint()..color = const Color(0xFF2B2622))
      ..drawPath(riss(1), Paint()..shader = ui.Gradient.linear(m.translate(0, -h / 2), m.translate(0, h / 2), const [Color(0xFF5A3A18), Color(0xFFFFCF7E), Color(0xFF8A5A24)], const [0, 0.55, 1]))
      ..drawPath(riss(1.45), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x55FFE2B0));
    // Papierstreifen.
    c
      ..drawRect(zettel.shift(const Offset(2, 4)), Paint()..color = const Color(0x88080402)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
      ..drawRect(zettel, Paint()..shader = ui.Gradient.linear(zettel.topLeft, zettel.bottomRight, const [Color(0xFFFBF5E6), Color(0xFFEDE3CB)]));
    // Schiefertafel im Holzrahmen.
    final aussen = RRect.fromRectAndRadius(tafel, const Radius.circular(7)), innen = tafel.deflate(feld * 0.17);
    c
      ..drawRRect(aussen.shift(const Offset(3, 6)), Paint()..color = const Color(0x99080402)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7))
      ..drawRRect(aussen, Paint()..shader = ui.Gradient.linear(tafel.topLeft, tafel.bottomRight, const [Color(0xFFA9794A), Color(0xFF6B4626)]))
      ..drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.bottomRight, const [Color(0xFF353B3C), Color(0xFF232829)]));
    final z = MaterialZufall(5);
    for (var i = 0; i < 26; i++) {
      final a = Offset(z.zwischen(innen.left, innen.right), z.zwischen(innen.top, innen.bottom));
      c.drawCircle(a, z.zwischen(8, 26), Paint()..color = const Color(0x07FFFFFF));
    }
    const kreideTon = Color(0xFFEDEAE0), zahl = Color(0xFFF2C879);
    for (var i = 0; i < 5; i++) {
      striche(c, i + 1, Offset(tafel.left + feld * 0.6, tafel.top + feld * (1.48 + i)), feld * 0.34, zahl, dick: feld * 0.05);
      striche(c, i + 1, Offset(tafel.left + feld * (1.48 + i), tafel.top + feld * 0.6), feld * 0.34, zahl, dick: feld * 0.05);
    }
    final linie = Paint()..color = const Color(0x66EDEAE0)..strokeWidth = 1.4;
    c
      ..drawLine(tafel.topLeft + Offset(feld * 0.98, feld * 0.3), tafel.bottomLeft + Offset(feld * 0.98, -feld * 0.3), linie)
      ..drawLine(tafel.topLeft + Offset(feld * 0.3, feld * 0.98), tafel.topRight + Offset(-feld * 0.3, feld * 0.98), linie);
    for (var f = 0; f < 25; f++) {
      kreide(c, KlopfenSpiel.tafel[f ~/ 5][f % 5], buchstabe(f).center, feld * 0.56, kreideTon);
    }
    c.drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(Offset(pixel.width / 2, spalt.dy), pixel.longestSide * 0.95, const [Color(0x00000000), Color(0x00000000), Color(0xB3020304)], const [0, 0.45, 1]));
  }

  void dispose() => grund.dispose();
}

class _WandMaler extends CustomPainter {
  _WandMaler(this.b, {required this.spiel, required this.striche, required this.wellen, required this.ruck, required this.marke, required this.tipp});

  final _Wandbild b;
  final KlopfenSpiel spiel;
  final List<List<int>> striche;
  final List<(Offset?, double)> wellen;
  final double ruck;
  final int marke, tipp;

  @override
  void paint(Canvas c, Size size) {
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    c
      ..save()
      ..clipRect(b.wand.inflate(8));
    for (final (o, t) in wellen) {
      final m = o ?? b.spalt, k = (t / 0.8).clamp(0.0, 1.0), drueben = o == null;
      for (final v in const [0.0, 0.22]) {
        final kk = (k - v) / (1 - v);
        if (kk <= 0) continue;
        c.drawCircle(m, b.wand.height * (0.08 + kk * 0.5), Paint()..style = PaintingStyle.stroke..strokeWidth = 5 * (1 - kk)..color = (drueben ? const Color(0xFFFFD08A) : const Color(0xFFEFE8DA)).withValues(alpha: (1 - kk) * 0.7));
      }
      // Ein wenig Staub rieselt.
      for (var i = 0; i < 6; i++) {
        final w = i * 1.05 + t, a = m + Offset(math.cos(w) * 26 * (0.5 + k), 12 + k * k * 70 + math.sin(w) * 9);
        c.drawCircle(a, 1.6, Paint()..color = Color.fromRGBO(214, 200, 176, (1 - k) * 0.8));
      }
    }
    c.restore();
    _streifen(c);
    for (final (f, farbe) in [(marke, const Color(0xFFF3EAD6)), (tipp, const Color(0xFFFFC46B))]) {
      if (f < 0) continue;
      c.drawRRect(RRect.fromRectAndRadius(b.buchstabe(f).deflate(3), const Radius.circular(8)), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = farbe);
    }
  }

  /// Das Wort auf dem Papier: ein Kästchen je Buchstabe, darin die Schläge.
  void _streifen(Canvas c) {
    final wort = spiel.wort, n = wort.length;
    if (n == 0) return;
    final r = b.zettel, br = math.min(r.height * 1.05, (r.width - 24) / n), x0 = r.center.dx - br * n / 2, hoere = spiel.jetzt?.worte.isEmpty ?? true;
    const tinte = Color(0xFF2F251E), blass = Color(0x552F251E), rot = Color(0xFF9A2E2A);
    for (var i = 0; i < n; i++) {
      final jetzt = i == spiel.weit && spiel.phase != KlopfPhase.hoeren, k = Rect.fromLTWH(x0 + i * br, r.top + 7, br, r.height - 14).deflate(3).shift(Offset(jetzt ? ruck : 0, 0));
      c.drawRRect(RRect.fromRectAndRadius(k, const Radius.circular(4)), Paint()..style = PaintingStyle.stroke..strokeWidth = jetzt ? 2.4 : 1.1..color = jetzt ? rot : blass);
      final fertig = i < spiel.weit;
      if (!hoere || fertig) _Wandbild.kreide(c, wort[i], k.topCenter + Offset(0, k.height * 0.36), math.min(k.height * 0.52, br * 0.7), fertig ? tinte : blass);
      final (a, d) = hoere
          ? (i < striche.length ? (striche[i][0], striche[i][1]) : (0, 0))
          : fertig
              ? KlopfenSpiel.zeichen(wort[i])!
              : (jetzt ? (spiel.reihe == 0 ? (spiel.schlaege, 0) : (spiel.reihe, spiel.schlaege)) : (0, 0));
      // Solange der Buchstabe fehlt, stehen die Schläge groß da.
      final klein = !hoere || fertig, y = klein ? k.bottom - k.height * 0.19 : k.center.dy, hoch = math.min(klein ? k.height * 0.2 : k.height * 0.36, br * (klein ? 0.2 : 0.24));
      _Wandbild.striche(c, a, Offset(k.center.dx - br * 0.23, y), hoch, fertig ? blass : tinte, dick: math.max(1.4, hoch * 0.13));
      _Wandbild.striche(c, d, Offset(k.center.dx + br * 0.23, y), hoch, fertig ? blass : rot, dick: math.max(1.4, hoch * 0.13));
    }
  }

  @override
  bool shouldRepaint(_WandMaler alt) => true;
}
