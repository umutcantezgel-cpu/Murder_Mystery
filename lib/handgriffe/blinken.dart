import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/kai_nacht.dart';
import 'blinken_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';

/// Einem Schiff etwas zublinken ([BlinkenSpiel]). Solange man hält, sind alle
/// Lampen der Klasse an: kurz oder lang. Blinkt das Schiff, schreibt man mit und
/// sucht den Buchstaben. Alles, was leuchtet, steht auch als Zeichen auf dem Streifen.
class Blinken extends StatefulWidget {
  const Blinken({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Blinken> createState() => _BlinkenState();
}

class _BlinkenState extends AufgabeZustand<Blinken> {
  late final BlinkenSpiel _spiel = BlinkenSpiel(widget.szene)..uebernimm(widget.vorher);
  Kaibild? _bild;

  /// Hält gerade jemand, und wie lange schon. Die Stoppuhr gilt, wenn die Bilder nicht nachkommen.
  bool _an = false;
  double _seit = 0;
  final _stoppuhr = Stopwatch();

  /// Die Lichter vom Schiff: von, bis, welcher Buchstabe, lang.
  List<(double, double, int, bool)> _plan = const [];
  final List<String> _gesehen = [];
  double _uhr = 0, _wann = 0, _pause = 0, _hell = 0, _drueben = 0, _fahrt = 0;
  int _gezeigt = 0, _feld = 0, _tippFeld = -1;
  bool _tastatur = false;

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
  bool get beschaeftigt => _an;
  @override
  bool get richtig => _spiel.phase == BlinkPhase.fertig;
  @override
  String anleitung(L l) => l.handgriff_blinken_hilfe;
  @override
  void uebernimm() {
    _spiel.uebernimm(widget.vorher);
    _sieh();
  }

  @override
  void initState() {
    super.initState();
    _fahrt = _soll;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _sieh();
      lebe();
    });
  }

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  /// Wie weit das Schiff schon ist: Es fährt mit jedem Buchstaben ein Stück.
  double get _soll {
    var alle = 0, da = 0;
    for (final (i, s) in _spiel.schritte.indexed) {
      alle += s.wort.length;
      if (i < _spiel.schritt) da += s.wort.length;
    }
    return alle == 0 ? 1 : (da + _spiel.weit) / alle;
  }

  /// Lässt das Schiff blinken, wenn es dran ist.
  void _sieh() {
    if (_spiel.phase != BlinkPhase.sehen && _spiel.phase != BlinkPhase.lesen) return;
    final plan = <(double, double, int, bool)>[];
    var t = 0.7;
    for (var i = 0; i < _spiel.wort.length; i++) {
      for (final z in _spiel.codeVon(_spiel.wort[i]).split('')) {
        final dauer = z == '-' ? 0.95 : 0.26;
        plan.add((t, t + dauer, i, z == '-'));
        t += dauer + 0.34;
      }
      t += 0.8;
    }
    _wann = 0;
    _gezeigt = 0;
    if (_spiel.phase == BlinkPhase.sehen) {
      _gesehen
        ..clear()
        ..addAll([for (var i = 0; i < _spiel.wort.length; i++) '']);
    }
    if (ruhig) {
      for (final (_, _, i, lang) in plan) {
        if (_spiel.phase == BlinkPhase.sehen) _gesehen[i] += lang ? '-' : '.';
      }
      _plan = const [];
      if (_spiel.phase == BlinkPhase.sehen) setState(_spiel.gesehen);
      return;
    }
    _plan = plan;
    lebe();
  }

  bool get _spielt => _plan.isNotEmpty && _wann <= _plan.last.$2 + 0.3;

  @override
  bool takt(double dt) {
    _uhr += dt;
    if (_an) {
      final vor = _seit;
      _seit = math.max(_seit + dt, _stoppuhr.elapsedMicroseconds / 1e6);
      if (vor < BlinkenSpiel.lang && _seit >= BlinkenSpiel.lang) {
        // Ab hier ist es ein langes Licht. Am PC gibt es dafür nur dieses Ticken.
        Klang.instanz.spiele('regung_taste', laut: 0.6);
        Haptics.light();
      }
    }
    _hell += ((_an || ende ? 1.0 : 0.0) - _hell) * math.min(1, dt * 22);
    _fahrt += (_soll - _fahrt) * math.min(1, dt * 0.7);
    var leuchtet = false;
    if (_pause > 0) {
      _pause -= dt;
    } else if (_spielt) {
      _wann += dt;
      while (_gezeigt < _plan.length && _plan[_gezeigt].$1 <= _wann) {
        final (_, _, i, lang) = _plan[_gezeigt++];
        if (_spiel.phase == BlinkPhase.sehen) _gesehen[i] += lang ? '-' : '.';
        Klang.instanz.spiele(lang ? 'morse_lang' : 'morse_kurz', laut: 0.25, streuung: 0);
      }
      leuchtet = _plan.any((p) => p.$1 <= _wann && _wann < p.$2);
      if (!_spielt && _spiel.phase == BlinkPhase.sehen) _spiel.gesehen();
    }
    _drueben += ((leuchtet ? 1.0 : 0.0) - _drueben) * math.min(1, dt * 26);
    // Es schneit und schaukelt die ganze Zeit, außer man möchte das nicht.
    return !ruhig || _an || (_hell - (_an || ende ? 1 : 0)).abs() > 0.02;
  }

  bool get _darf => !ende && _spiel.phase == BlinkPhase.senden && _pause <= 0;

  void _halte() {
    if (!_darf || _an) return;
    _an = true;
    _seit = 0;
    _stoppuhr
      ..reset()
      ..start();
    Klang.instanz.spiele('lampen_an', laut: 0.7);
    Haptics.light();
    melde(null);
    lebe();
  }

  /// Losgelassen. [zaehlt] ist falsch, wenn der Finger wegrutscht.
  void _lass({bool zaehlt = true}) {
    if (!_an) return;
    _stoppuhr.stop();
    final lang = math.max(_seit, _stoppuhr.elapsedMicroseconds / 1e6) >= BlinkenSpiel.lang;
    setState(() => _an = false);
    if (zaehlt) _licht(lang);
    lebe();
  }

  void _licht(bool lang) {
    if (!_darf) return;
    final l = L.of(context), b = _spiel.buchstabe, gut = _spiel.licht(lang: lang);
    if (gut == false) {
      fehler++;
      stoss = 0;
      Klang.instanz.spiele('pech', laut: 0.35);
      melde(lang ? l.handgriff_blinken_zulang(b) : l.handgriff_blinken_zukurz(b), sekunden: 7);
    } else {
      Klang.instanz.spiele('lampen_aus', laut: 0.6);
      if (gut == true) {
        Haptics.medium();
        Klang.instanz.spiele('stift', laut: 0.5);
      }
    }
    setState(() {});
    if (_spiel.ganz) _schrittFertig();
  }

  void _schrittFertig() {
    final text = _spiel.jetzt!.text;
    _spiel.weiter();
    _tippFeld = -1;
    _feld = 0;
    merke();
    if (text.isNotEmpty) melde(text, sekunden: 9);
    if (_spiel.phase == BlinkPhase.fertig) return pruefe();
    _pause = text.isEmpty || ruhig ? 0.5 : math.max(1.6, (Vorleser.dauer(context, text)?.inMilliseconds ?? 0) / 1000 + 0.5);
    _sieh();
    lebe();
  }

  void _tippe(String b) {
    if (ende || _spiel.phase != BlinkPhase.lesen) return;
    if (!_spiel.lies(b)) {
      fehler++;
      stoss = 0;
      Klang.instanz.spiele('ruettel', laut: 0.4);
      melde(L.of(context).handgriff_blinken_falsch, sekunden: 7);
      return lebe();
    }
    Klang.instanz.spiele('stift', laut: 0.6);
    Haptics.light();
    _tippFeld = -1;
    melde(null);
    if (_spiel.ganz) _schrittFertig();
  }

  @override
  void feiere(VoidCallback danach) {
    final t = _spiel.schritte.isEmpty ? '' : _spiel.schritte.last.text;
    if (t.isNotEmpty) melde(t);
    Future<void>.delayed(Duration(milliseconds: ruhig || t.isEmpty ? 300 : 2400), () => mounted ? danach() : null);
  }

  @override
  String? hilf(L l) {
    switch (_spiel.phase) {
      case BlinkPhase.senden:
        if (_an) return null;
        final lang = _spiel.code[_spiel.lichter] == '-';
        _licht(lang);
        return lang ? l.handgriff_blinken_tipp_lang : l.handgriff_blinken_tipp_kurz;
      case BlinkPhase.lesen:
        setState(() => _tippFeld = _spiel.tafel.indexOf(_spiel.buchstabe));
        return l.handgriff_klopfen_tipp_lesen;
      case BlinkPhase.sehen || BlinkPhase.fertig:
        return null;
    }
  }

  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    if (ende) return k != LogicalKeyboardKey.escape;
    if (handgriffDruck.contains(k)) {
      if (_spiel.phase == BlinkPhase.lesen) {
        if (e is KeyDownEvent && _tastatur) _tippe(_spiel.tafel[_feld]);
        if (e is KeyDownEvent) setState(() => _tastatur = true);
      } else {
        if (e is KeyDownEvent) _halte();
        if (e is KeyUpEvent) _lass();
      }
      return true;
    }
    if (_spiel.phase == BlinkPhase.lesen && handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      final breit = _reihe(context), d = switch (k) { LogicalKeyboardKey.arrowRight => 1, LogicalKeyboardKey.arrowLeft => -1, LogicalKeyboardKey.arrowDown => breit, _ => -breit };
      setState(() {
        if (_tastatur && _feld + d >= 0 && _feld + d < 12) _feld += d;
        _tastatur = true;
      });
      return true;
    }
    return false;
  }

  static int _reihe(BuildContext context) => MediaQuery.sizeOf(context).width >= 760 ? 12 : 6;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), phase = _spiel.phase, hilfe = ruhig || fehler >= 3 || (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_klopfen_stand(math.min(_spiel.schritt + 1, _spiel.schritte.length), _spiel.schritte.length),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      werkzeuge: [
        if (phase == BlinkPhase.senden && hilfe) ...[
          HandgriffWerkzeug(l.handgriff_blinken_kurz, Icons.fiber_manual_record, gewaehlt: false, onTap: () => _licht(false)),
          HandgriffWerkzeug(l.handgriff_blinken_lang, Icons.horizontal_rule_rounded, gewaehlt: false, onTap: () => _licht(true)),
        ],
        if (phase == BlinkPhase.lesen && !_spielt) HandgriffWerkzeug(l.handgriff_blinken_nochmal, Icons.replay_rounded, gewaehlt: false, onTap: _sieh),
      ],
      meldung: meldung ?? switch (phase) { BlinkPhase.senden => _spiel.schritt == 0 && _spiel.weit > 0 ? null : l.handgriff_blinken_hilfe, BlinkPhase.sehen => l.handgriff_blinken_hilfe_sehen, BlinkPhase.lesen => l.handgriff_blinken_hilfe_lesen, BlinkPhase.fertig => null },
      leiste: phase == BlinkPhase.fertig
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Streifen(_spiel, gesehen: _gesehen, halten: _an ? _seit : null, ruck: stoss < 0.5 ? math.sin(stoss * 40) * 5 * (1 - stoss * 2) : 0),
                if (phase == BlinkPhase.lesen) _Tafel(_spiel.tafel, breit: _reihe(context), marke: _tastatur ? _feld : -1, tipp: _tippFeld, onTap: _tippe),
              ],
            ),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context), oben = polster.top + HandgriffRahmen.oben;
          final frei = Rect.fromLTRB(0, oben, s.width, math.max(oben + 200, s.height - polster.bottom - HandgriffRahmen.unten - 60));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = Kaibild(s, frei, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          return Semantics(
            label: l.handgriff_blinken_ansage,
            child: Listener(
              key: const Key('blinken-flaeche'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) => _halte(),
              onPointerUp: (_) => _lass(),
              onPointerCancel: (_) => _lass(zaehlt: false),
              child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _KaiMaler(_bild!, uhr: ruhig ? 0 : _uhr, hell: _hell, drueben: _drueben, fahrt: _fahrt))),
            ),
          );
        },
      ),
    );
  }
}

/// Das Wort in Kästchen, darunter Punkte und Striche. Was schon geleuchtet hat, ist golden.
class _Streifen extends StatelessWidget {
  const _Streifen(this.spiel, {required this.gesehen, required this.halten, required this.ruck});

  final BlinkenSpiel spiel;
  final List<String> gesehen;

  /// Wie lange das Licht schon an ist.
  final double? halten;
  final double ruck;

  @override
  Widget build(BuildContext context) {
    final eigen = spiel.jetzt?.eigen ?? true;
    return Padding(
      padding: const EdgeInsets.fromLTRB(MMass.s12, 0, MMass.s12, MMass.s8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < spiel.wort.length; i++)
              Transform.translate(
                offset: Offset(i == spiel.weit ? ruck : 0, 0),
                child: CustomPaint(
                  size: const Size(82, 66),
                  painter: _Kaestchen(
                    buchstabe: eigen || i < spiel.weit ? spiel.wort[i] : '',
                    code: eigen || i < spiel.weit ? spiel.codeVon(spiel.wort[i]) : (i < gesehen.length ? gesehen[i] : ''),
                    fertig: i < spiel.weit ? 9 : (eigen ? (i == spiel.weit ? spiel.lichter : 0) : 9),
                    jetzt: i == spiel.weit,
                    halten: i == spiel.weit ? halten : null,
                    schrift: DefaultTextStyle.of(context).style.fontFamily,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Kaestchen extends CustomPainter {
  _Kaestchen({required this.buchstabe, required this.code, required this.fertig, required this.jetzt, required this.halten, required this.schrift});

  final String buchstabe, code;
  final int fertig;
  final bool jetzt;
  final double? halten;
  final String? schrift;

  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius((Offset.zero & s).deflate(3), const Radius.circular(10));
    c
      ..drawRRect(r, Paint()..color = jetzt ? const Color(0xE61B2338) : const Color(0xB3121828))
      ..drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = jetzt ? 2 : 1..color = jetzt ? const Color(0xFFE9C46A) : const Color(0x55F3EAD6));
    if (buchstabe.isNotEmpty) {
      final t = TextPainter(
        text: TextSpan(text: buchstabe, style: TextStyle(fontFamily: schrift, fontSize: 25, height: 1, fontWeight: FontWeight.w700, color: jetzt || fertig == 9 ? const Color(0xFFF3EAD6) : const Color(0x99F3EAD6))),
        textDirection: TextDirection.ltr,
      )..layout();
      t
        ..paint(c, Offset(s.width / 2 - t.width / 2, 10))
        ..dispose();
    }
    // Ein Punkt ist sieben breit, ein Strich siebzehn.
    const punkt = 7.0, strich = 17.0, luft = 4.0;
    final breit = [for (final z in code.split('')) z == '-' ? strich : punkt].fold(0.0, (a, b) => a + b + luft) - luft, y = buchstabe.isEmpty ? s.height / 2 : s.height - 18;
    // In schmalen Kästchen rücken lange Zeichen zusammen.
    final eng = math.min(1.0, (s.width - 14) / math.max(1, breit));
    c
      ..save()
      ..translate(s.width / 2, y)
      ..scale(eng)
      ..translate(-s.width / 2, -y);
    var x = s.width / 2 - breit / 2;
    for (var i = 0; i < code.length; i++) {
      final b = code[i] == '-' ? strich : punkt, form = RRect.fromRectAndRadius(Rect.fromLTWH(x, y - punkt / 2, b, punkt), const Radius.circular(punkt / 2));
      if (i < fertig) {
        c.drawRRect(form, Paint()..color = const Color(0xFFFFD27A));
      } else {
        c.drawRRect(form, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = jetzt ? const Color(0xCCF3EAD6) : const Color(0x66F3EAD6));
        // Das laufende Licht wächst: erst ein Punkt, dann ein Strich.
        if (i == fertig && halten != null) {
          final w = ui.lerpDouble(punkt, strich, (halten! / BlinkenSpiel.lang).clamp(0.0, 1.0))!;
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y - punkt / 2, w, punkt), const Radius.circular(punkt / 2)), Paint()..color = halten! >= BlinkenSpiel.lang ? const Color(0xFFFFF0C0) : const Color(0xFFFFB84D));
        }
      }
      x += b + luft;
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Kaestchen alt) => alt.buchstabe != buchstabe || alt.code != code || alt.fertig != fertig || alt.jetzt != jetzt || alt.halten != halten;
}

/// Kesslers Tafel: zwölf Buchstaben mit ihren Zeichen.
class _Tafel extends StatelessWidget {
  const _Tafel(this.buchstaben, {required this.breit, required this.marke, required this.tipp, required this.onTap});

  final List<String> buchstaben;
  final int breit, marke, tipp;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final schrift = DefaultTextStyle.of(context).style.fontFamily;
    return Padding(
      padding: const EdgeInsets.fromLTRB(MMass.s12, 0, MMass.s12, MMass.s8),
      child: Column(
        children: [
          for (var z = 0; z < buchstaben.length; z += breit)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, b) in buchstaben.indexed.skip(z).take(breit))
                  Flexible(
                    child: Semantics(
                      container: true,
                      button: true,
                      label: b,
                      excludeSemantics: true,
                      onTap: () => onTap(b),
                      child: GestureDetector(
                        key: ValueKey('blinken-$b'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(b),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 76),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(width: 2.5, color: i == tipp ? const Color(0xFFFFC46B) : (i == marke ? const Color(0xFFF3EAD6) : Colors.transparent)),
                            ),
                            child: CustomPaint(size: const Size(double.infinity, 60), painter: _Kaestchen(buchstabe: b, code: BlinkenSpiel.zeichen(b), fertig: 9, jetzt: false, halten: null, schrift: schrift)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _KaiMaler extends CustomPainter {
  _KaiMaler(this.b, {required this.uhr, required this.hell, required this.drueben, required this.fahrt});

  final Kaibild b;
  final double uhr, hell, drueben, fahrt;

  @override
  void paint(Canvas c, Size size) {
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    final quer = size.width > size.height, von = quer ? 0.46 : 0.86, bis = quer ? 0.92 : 1.2;
    final bug = Offset(size.width * ui.lerpDouble(von, bis, fahrt)!, b.horizont + b.frei.height * 0.085 + math.sin(uhr * 0.8) * 1.6);
    // Sein Spiegelbild, dann das Schiff.
    c
      ..drawRect(Rect.fromLTWH(bug.dx - b.schiffLang, bug.dy - 1, b.schiffLang * 0.97, b.schiffLang * 0.05), Paint()..shader = ui.Gradient.linear(bug, bug.translate(0, b.schiffLang * 0.05), const [Color(0x99060A14), Color(0x00060A14)]))
      ..save();
    Kaibild.schiff(c, bug, b.schiffLang);
    c.restore();
    for (var i = 0; i < 3; i++) {
      c.drawLine(bug.translate(-b.schiffLang * (0.05 + i * 0.3), 1), bug.translate(-b.schiffLang * (0.05 + i * 0.3) - b.schiffLang * 0.2, 2.0 + math.sin(uhr + i)), Paint()..strokeWidth = 1.4..color = const Color(0x44D7E2F5));
    }
    if (drueben > 0.02) {
      final o = b.schiffslampe(bug), r = b.schiffLang * 0.34;
      c
        ..drawCircle(o, r, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, r, [const Color(0xFFFFF4D6).withValues(alpha: 0.75 * drueben), const Color(0xFFFFD98A).withValues(alpha: 0.2 * drueben), const Color(0x00FFD98A)], const [0, 0.25, 1]))
        ..drawCircle(o, r * 0.075, Paint()..color = Colors.white.withValues(alpha: drueben));
      // Ein Stern mit vier langen und vier kurzen Strahlen.
      for (var i = 0; i < 8; i++) {
        final w = i * math.pi / 4, d = Offset(math.cos(w), math.sin(w)), q = Offset(-d.dy, d.dx) * r * 0.018;
        c.drawPath(Path()..addPolygon([o + q, o + d * r * (i.isEven ? 0.72 : 0.3), o - q], true), Paint()..color = const Color(0xFFFFF4D6).withValues(alpha: 0.55 * drueben));
      }
      // Auf dem Wasser zerfällt es in Streifen.
      for (var i = 0; i < 16; i++) {
        final t = i / 16, y = ui.lerpDouble(bug.dy + 5, b.kante, t)!, halb = r * (0.05 + 0.13 * t) * (0.7 + 0.3 * math.sin(uhr * 2.2 + i * 1.9)), dx = math.sin(uhr * 1.3 + i * 2.4) * r * 0.05;
        c.drawLine(Offset(o.dx - halb + dx, y), Offset(o.dx + halb + dx, y), Paint()..strokeCap = StrokeCap.round..strokeWidth = 1.6 + 2 * t..color = const Color(0xFFFFE6A8).withValues(alpha: 0.6 * (1 - t) * drueben));
      }
    }
    // Das Licht der Klasse liegt auf dem Wasser vor dem Kai.
    if (hell > 0.02) {
      final m = Offset(size.width / 2, b.kante), r = math.min(size.width * 0.75, b.frei.height * 1.3);
      c.drawRect(Rect.fromLTRB(0, b.horizont, size.width, size.height), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(m, r, [const Color(0xFFFFB95E).withValues(alpha: 0.34 * hell), const Color(0x00FFB95E)], const [0, 1], TileMode.clamp, (Matrix4.translationValues(0, m.dy * 0.55, 0)..scaleByDouble(1, 0.45, 1, 1)).storage));
    }
    for (var i = 0; i < 90; i++) {
      final tempo = 26.0 + (i * 29 % 100) / 3, x = ((i * 61.8 % 100) / 100 * size.width + math.sin(uhr * 0.6 + i) * 9 + uhr * 5) % size.width, y = ((i * 37 % 100) / 100 * size.height + uhr * tempo) % size.height;
      c.drawCircle(Offset(x, y), 0.9 + (i % 4) * 0.45, Paint()..color = Colors.white.withValues(alpha: 0.35 + (i % 3) * 0.15));
    }
    c.drawPicture(b.kinderDunkel);
    if (hell > 0.98) {
      c.drawPicture(b.kinderHell);
    } else if (hell > 0.02) {
      c
        ..saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, hell))
        ..drawPicture(b.kinderHell)
        ..restore();
    }
    for (var i = 0; i < 28; i++) {
      // Einer ist immer ein wenig zu spät.
      final h = i == 17 ? hell * hell * hell : hell, o = b.lampe(i), r = b.gross * (0.5 + 0.06 * math.sin(uhr * 3 + i));
      if (h > 0.02) c.drawCircle(o, r, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, r, [const Color(0xFFFFF0C0).withValues(alpha: 0.85 * h), const Color(0xFFFFB95E).withValues(alpha: 0.28 * h), const Color(0x00FFB95E)], const [0, 0.35, 1]));
    }
  }

  @override
  bool shouldRepaint(_KaiMaler alt) => alt.uhr != uhr || alt.hell != hell || alt.drueben != drueben || alt.fahrt != fahrt || alt.b != b;
}
