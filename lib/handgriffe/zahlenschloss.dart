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
import 'rahmen.dart';

/// Ein Schloss mit Rädchen, die man mit dem Finger dreht. `loesung` ist das
/// Wort oder die Zahl, `zeichen` steht auf jedem Rädchen (sonst die Ziffern).
/// Stimmt es, springt der Bügel weg und der Deckel hebt sich.
class Zahlenschloss extends StatefulWidget {
  const Zahlenschloss({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Zahlenschloss> createState() => _ZahlenschlossState();
}

class _ZahlenschlossState extends AufgabeZustand<Zahlenschloss> {
  late final _zeichen = szene.text('zeichen', '0123456789'), _loesung = szene.text('loesung');
  late final int _n = _loesung.length;

  /// Wie weit jedes Rädchen gedreht ist, in Zeichen, und wohin es rastet.
  late final List<double> _lage = _vorher() ?? List.filled(_n, 0.0), _ziel = [..._lage];
  late final List<bool> _fest = List.filled(_n, false);
  _Schlossbild? _bild;

  /// Welches Rädchen am Finger hängt und welches die Tasten drehen.
  int? _hand;
  int _marke = 0;
  bool _tastatur = false, _gezogen = false;
  double _tempo = 0, _auf = 0;
  Offset _unten = Offset.zero;
  VoidCallback? _danach;

  List<double>? _vorher() {
    final v = widget.vorher;
    if (v is! List || v.length != _n) return null;
    final l = v.whereType<int>().toList();
    return l.length == _n && l.every((i) => i >= 0 && i < _zeichen.length) ? [for (final i in l) i.toDouble()] : null;
  }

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
  String anleitung(L l) => l.handgriff_raedchen_hilfe;
  int _steht(int i) => _ziel[i].round() % _zeichen.length;
  @override
  Object get stand => [for (var i = 0; i < _n; i++) _steht(i)];
  @override
  bool get richtig => [for (var i = 0; i < _n; i++) _zeichen[_steht(i)]].join() == _loesung;

  @override
  bool get beschaeftigt => _hand != null;

  @override
  void uebernimm() {
    final neu = _vorher();
    if (neu == null) return;
    for (var i = 0; i < _n; i++) {
      // Auf dem kürzeren Weg dorthin.
      var um = (neu[i].round() - _steht(i)) % _zeichen.length;
      if (um > _zeichen.length / 2) um -= _zeichen.length;
      _ziel[i] = _ziel[i].roundToDouble() + um;
      _fest[i] = _fest[i] && um == 0;
    }
  }

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  @override
  bool takt(double dt) {
    var lebt = _hand != null;
    for (var i = 0; i < _n; i++) {
      if (i == _hand) continue;
      final weg = _ziel[i] - _lage[i];
      if (weg == 0) continue;
      final vor = _lage[i].round();
      _lage[i] = ruhig || weg.abs() < 0.004 ? _ziel[i] : _lage[i] + weg * (1 - math.exp(-dt * 17));
      if (_lage[i].round() != vor) _klick();
      lebt = true;
    }
    if (ende && _auf < 1) {
      _auf = ruhig ? 1 : math.min(1, _auf + dt / 1.15);
      lebt = true;
      if (_auf == 1) _danach?.call();
    }
    return lebt;
  }

  void _klick() {
    Haptics.selection();
    Klang.instanz.spiele('rad', laut: 0.5);
  }

  void _drehe(int i, int um) {
    if (ende || _fest[i]) return;
    _marke = i;
    _ziel[i] = _ziel[i].roundToDouble() + um;
    merke();
    lebe();
  }

  @override
  void feiere(VoidCallback danach) {
    _danach = danach;
    Haptics.heavy();
    Klang.instanz.spiele('schlossauf', laut: 0.9);
  }

  @override
  String? hilf(L l) {
    final i = [for (var i = 0; i < _n; i++) i].indexWhere((i) => !_fest[i]);
    if (i < 0) return null;
    // Der kürzere Weg zum richtigen Zeichen.
    var um = (_zeichen.indexOf(_loesung[i]) - _steht(i)) % _zeichen.length;
    if (um > _zeichen.length / 2) um -= _zeichen.length;
    _ziel[i] = _ziel[i].roundToDouble() + um;
    _fest[i] = true;
    return l.handgriff_tipp_raedchen;
  }

  // Finger, Maus und Tasten.

  void _druecke(PointerDownEvent e) {
    final b = _bild;
    if (ende || b == null || _hand != null) return;
    _unten = e.localPosition;
    _gezogen = false;
    _tastatur = false;
    _tempo = 0;
    final i = b.raedchen(e.localPosition);
    if (i != null && !_fest[i]) {
      _hand = _marke = i;
      lebe();
    }
  }

  void _bewege(PointerMoveEvent e) {
    if ((e.localPosition - _unten).distance > 8) _gezogen = true;
    final i = _hand;
    if (i == null || !_gezogen) return;
    final vor = _lage[i].round(), um = -e.delta.dy / _bild!.schritt;
    _lage[i] += um;
    _tempo = _tempo * 0.6 + um * 0.4;
    if (_lage[i].round() != vor) _klick();
    lebe();
  }

  void _lasse(PointerUpEvent e) {
    final i = _hand, b = _bild;
    _hand = null;
    if (ende || b == null) return;
    if (i != null) {
      if (_gezogen) {
        // Ein Schwung dreht noch ein Stück weiter.
        _ziel[i] = (_lage[i] + _tempo * 5).roundToDouble();
        merke();
      } else {
        final dy = e.localPosition.dy - b.fenster(i).center.dy;
        if (dy.abs() > b.schritt * 0.4) _drehe(i, dy > 0 ? 1 : -1);
      }
      lebe();
    } else if (!_gezogen && b.buegel.inflate(14).contains(e.localPosition)) {
      pruefe();
    }
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      setState(() => _tastatur = true);
      if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowDown) {
        _drehe(_marke, k == LogicalKeyboardKey.arrowDown ? 1 : -1);
      } else {
        setState(() => _marke = (_marke + (k == LogicalKeyboardKey.arrowRight ? 1 : -1)).clamp(0, _n - 1));
      }
      return true;
    }
    final ziffer = _zeichen.indexOf((e.character ?? '').toUpperCase());
    if (e is KeyDownEvent && (e.character ?? '').isNotEmpty && ziffer >= 0 && !HardwareKeyboard.instance.isControlPressed) {
      // Tippen geht auch: Das Rädchen rollt hin, dann ist das nächste dran.
      if (!_fest[_marke]) {
        var um = (ziffer - _steht(_marke)) % _zeichen.length;
        if (um > _zeichen.length / 2) um -= _zeichen.length;
        _drehe(_marke, um);
      }
      setState(() {
        _tastatur = true;
        _marke = math.min(_marke + 1, _n - 1);
      });
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) pruefe();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: [
        HandgriffTaste(l.handgriff_tasten_drehen),
        if (!Eingabe.pad.value) HandgriffTaste(l.handgriff_tasten_tippen, taste: '${_zeichen[0]}–${_zeichen[_zeichen.length - 1]}'),
        HandgriffTaste.druck(l.handgriff_oeffnen.toLowerCase()),
      ],
      meldung: meldung,
      fertig: ende ? null : HandgriffFertig(l.handgriff_oeffnen, pruefe, schluessel: const Key('handgriff-pruefen')),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context), scaler = MediaQuery.textScalerOf(context), gross = s.width >= 900;
          final texte = szene.worte('text'), hinweise = szene.worte('hinweise'), blattBreite = math.min(s.width - 32, 640.0);
          final oben = polster.top + HandgriffRahmen.oben + math.max(0.0, scaler.scale(14) - 14) * 2.6;
          final blatt = texte.isEmpty ? 0.0 : AufgabenBlatt.hoehe(texte, hinweise, blattBreite, scaler, gross: gross);
          final frei = Rect.fromLTRB(12, oben + blatt + 14, s.width - 12, math.max(oben + blatt + 200, s.height - polster.bottom - HandgriffRahmen.unten - 8));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = _Schlossbild(szene, _n, s, frei, _zeichen, MSchrift.von(context).titel, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          final b = _bild!, hebt = Curves.easeOutBack.transform(((_auf - 0.42) / 0.58).clamp(0, 1));
          return Stack(
            fit: StackFit.expand,
            children: [
              Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _druecke,
                onPointerMove: _bewege,
                onPointerUp: _lasse,
                onPointerCancel: (_) {
                  if (_hand case final i?) _ziel[i] = _lage[i].roundToDouble();
                  _hand = null;
                },
                onPointerSignal: (e) {
                  if (b.raedchen(e.localPosition) case final i?) nimmRad(e, (e) => _drehe(i, e.scrollDelta.dy > 0 ? 1 : -1));
                },
                child: CustomPaint(painter: _SchlossMaler(this, b, hebt), size: Size.infinite),
              ),
              if (texte.isNotEmpty)
                Positioned(
                  left: (s.width - blattBreite) / 2,
                  top: oben - hebt * b.hub,
                  width: blattBreite,
                  height: blatt,
                  child: IgnorePointer(ignoring: hinweise.isEmpty, child: AufgabenBlatt(texte, hinweise, gross: gross)),
                ),
              for (var i = 0; i < _n; i++)
                Positioned.fromRect(
                  key: ValueKey('raedchen-$i'),
                  rect: b.fenster(i),
                  child: Semantics(
                    container: true,
                    slider: true,
                    selected: _tastatur && _marke == i,
                    label: l.handgriff_raedchen(i + 1),
                    value: _zeichen[_steht(i)],
                    increasedValue: _zeichen[(_steht(i) + 1) % _zeichen.length],
                    decreasedValue: _zeichen[(_steht(i) - 1) % _zeichen.length],
                    onIncrease: () => _drehe(i, 1),
                    onDecrease: () => _drehe(i, -1),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Maße des Schlosses und alles, was sich nicht ändert, einmal gerastert.
class _Schlossbild {
  _Schlossbild(Map<String, Object?> szene, this.n, this.pixel, this.frei, String zeichen, TextStyle schrift, double dichte) {
    final hoch = frei.height, breit = math.min(frei.width, 620.0);
    rad = Size(math.min(92, (breit - 46) / math.max(3, n) - 9), 0);
    final h = math.min(rad.width * 1.9, hoch * 0.44);
    rad = Size(math.min(rad.width, h / 1.5), h);
    schritt = h * 0.47;
    final b = n * (rad.width + 9) + 41;
    platte = Rect.fromCenter(center: Offset(frei.center.dx, frei.top + hoch * 0.56), width: b, height: h + 58);
    naht = platte.top - math.min(34, hoch * 0.09);
    buegel = Rect.fromLTRB(platte.center.dx - 25, naht - 26, platte.center.dx + 25, platte.top + 20);
    hub = math.min(66, naht * 0.2);
    final grund = szene.text('grund', 'dielen'), farbe = farbeAus(szene.text('grundfarbe'));
    ui.Image flaeche(int samen, double heller, void Function(Canvas c, Stift s) dazu) => rastere(pixel * dichte, (c) {
      const u = 6.0;
      c.scale(dichte * u);
      final g = pixel / u;
      Untergrund(c, g, samen, farbe: farbe ?? (grund == 'dielen' ? ton(const Color(0xFF52301A), heller) : null)).male(grund);
      c.drawRect(Offset.zero & g, Paint()..shader = const RadialGradient(center: Alignment(-0.1, 0.1), radius: 1.1, colors: [Color(0x00000000), Color(0x33080402), Color(0xC7050302)], stops: [0.3, 0.62, 1]).createShader(Offset.zero & g));
      c.scale(1 / u);
      dazu(c, Stift(c, samen));
    });
    kasten = flaeche(71, 0, (c, s) {
      // Oberkante im Licht, darüber beginnt der Deckel.
      c.drawRect(Rect.fromLTWH(0, naht, pixel.width, 5), Paint()..shader = ui.Gradient.linear(Offset(0, naht), Offset(0, naht + 5), const [Color(0x88FFE2B0), Color(0x00FFE2B0)]));
      _platte(c, s);
    });
    deckel = flaeche(72, 0.07, (c, s) {});
    glyphen = [
      for (final z in zeichen.split(''))
        TextPainter(
          // Die Schmuckschrift hat Mediävalziffern, eine Null sähe aus wie ein kleines o.
          text: TextSpan(text: z, style: schrift.copyWith(fontSize: h * 0.42, height: 1, color: const Color(0xFF1E1712), shadows: const [], fontFeatures: const [ui.FontFeature.liningFigures(), ui.FontFeature.tabularFigures()])),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
  }

  final int n;
  final Size pixel;
  final Rect frei;
  late Size rad;
  late final double schritt, naht, hub;
  late final Rect platte, buegel;
  late final ui.Image kasten, deckel;
  late final List<TextPainter> glyphen;

  static const messing = Color(0xFFC79A3F);

  Rect fenster(int i) => Rect.fromCenter(center: Offset(platte.center.dx + (i - (n - 1) / 2) * (rad.width + 9), platte.center.dy + 7), width: rad.width, height: rad.height);

  int? raedchen(Offset p) {
    for (var i = 0; i < n; i++) {
      if (fenster(i).inflate(5).contains(p)) return i;
    }
    return null;
  }

  void _platte(Canvas c, Stift s) {
    final r = RRect.fromRectAndRadius(platte, const Radius.circular(13));
    c
      ..drawRRect(r.shift(const Offset(4, 8)), Paint()..color = const Color(0x99050201)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9))
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(platte.topLeft, platte.bottomRight, [ton(messing, 0.42), messing, ton(messing, -0.42), ton(messing, -0.1)], const [0, 0.35, 0.8, 1]))
      ..save()
      ..clipRRect(r);
    // Gebürstet, mit Kratzern um die Rädchen, wo Finger rutschen.
    for (var i = 0; i < 260; i++) {
      final y = s.z.zwischen(platte.top, platte.bottom), x = s.z.zwischen(platte.left - 60, platte.right);
      c.drawLine(Offset(x, y), Offset(x + s.z.zwischen(20, 120), y + s.z.zwischen(-0.6, 0.6)), Paint()..strokeWidth = 0.6..color = i.isEven ? const Color(0x1AFFFFFF) : const Color(0x14301804));
    }
    c.restore();
    c
      ..drawRRect(r.deflate(1), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x80FFF0C4))
      ..drawRRect(r.deflate(6), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x66402205));
    for (final o in [platte.topLeft + const Offset(17, 17), platte.topRight + const Offset(-17, 17), platte.bottomLeft + const Offset(17, -17), platte.bottomRight + const Offset(-17, -17)]) {
      final k = Rect.fromCircle(center: o, radius: 6);
      c
        ..drawCircle(o + const Offset(0.8, 1.4), 6.4, Paint()..color = const Color(0x77301804))
        ..drawCircle(o, 6, Paint()..shader = RadialGradient(center: const Alignment(-0.4, -0.5), colors: [ton(messing, 0.6), messing, ton(messing, -0.45)]).createShader(k))
        ..drawLine(o + const Offset(-3.6, 2.4), o + const Offset(3.6, -2.4), Paint()..strokeWidth = 1.5..color = const Color(0xB3301804));
    }
    for (var i = 0; i < n; i++) {
      final f = RRect.fromRectAndRadius(fenster(i).inflate(3), const Radius.circular(7));
      c
        ..drawRRect(f, Paint()..color = const Color(0xFF150D07))
        ..drawRRect(f.shift(const Offset(0, 1.2)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0x8CFFEBB8));
    }
  }

  void dispose() {
    kasten.dispose();
    deckel.dispose();
    for (final g in glyphen) {
      g.dispose();
    }
  }
}

class _SchlossMaler extends CustomPainter {
  _SchlossMaler(this.z, this.b, this.hebt);

  final _ZahlenschlossState z;
  final _Schlossbild b;
  final double hebt;

  void _bild(Canvas c, ui.Image i, Rect von, Offset nach) {
    final d = i.width / b.pixel.width;
    c.drawImageRect(i, Rect.fromLTRB(von.left * d, von.top * d, von.right * d, von.bottom * d), nach & von.size, Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  void paint(Canvas c, Size g) {
    final auf = hebt * b.hub;
    _bild(c, b.kasten, Offset.zero & g, Offset.zero);
    if (auf > 0) {
      // Der Blick unter den Deckel: dunkel, mit warmem Licht von hinten.
      final spalt = Rect.fromLTRB(0, b.naht - auf, g.width, b.naht);
      c
        ..drawRect(spalt, Paint()..color = const Color(0xFF0B0604))
        ..drawRect(spalt, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(center: const Alignment(0, 1), radius: 5, colors: [const Color(0xFFE8A33D).withValues(alpha: 0.75 * hebt.clamp(0, 1)), const Color(0x00E8A33D)]).createShader(Rect.fromCenter(center: spalt.center, width: g.width * 0.35, height: spalt.height)));
    }
    _bild(c, b.deckel, Rect.fromLTRB(0, 0, g.width, b.naht), Offset(0, -auf));
    c
      ..drawRect(Rect.fromLTWH(0, b.naht - 4 - auf, g.width, 4), Paint()..color = const Color(0x59000000))
      ..drawLine(Offset(0, b.naht - auf), Offset(g.width, b.naht - auf), Paint()..strokeWidth = 2.4..color = const Color(0xE6080402));
    for (var i = 0; i < b.n; i++) {
      _raedchen(c, i);
    }
    _buegel(c, auf);
  }

  void _raedchen(Canvas c, int i) {
    final f = b.fenster(i), h = f.height / 2, n = b.glyphen.length, lage = z._lage[i];
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(f, const Radius.circular(5)))
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF4A4036), Color(0xFFD9CCB2), Color(0xFFF8F1E0), Color(0xFFD4C6AA), Color(0xFF3E352B)], const [0, 0.26, 0.47, 0.72, 1]));
    // Eine Walze: Zeichen wandern über die Rundung und werden zum Rand hin flach.
    for (var k = -2; k <= 2; k++) {
      final nah = lage.round() + k, w = (nah - lage) * 0.82;
      if (w.abs() > 1.45) continue;
      final p = b.glyphen[nah % n], y = f.center.dy + math.sin(w) * h * 1.02;
      c
        ..save()
        ..translate(f.center.dx, y)
        ..scale(1, math.max(0.05, math.cos(w)));
      p.paint(c, Offset(-p.width / 2, -p.height / 2));
      c.restore();
      // Kerbe zwischen zwei Zeichen.
      final kw = w + 0.41;
      if (kw.abs() < 1.4) {
        final ky = f.center.dy + math.sin(kw) * h * 1.02;
        c
          ..drawLine(Offset(f.left, ky), Offset(f.right, ky), Paint()..strokeWidth = 1.5 * math.cos(kw)..color = const Color(0x66402C14))
          ..drawLine(Offset(f.left, ky + 1.4), Offset(f.right, ky + 1.4), Paint()..strokeWidth = math.cos(kw)..color = const Color(0x80FFFFFF));
      }
      // Rändel am Rand, damit der Finger Halt findet.
      for (var q = 0; q < 5; q++) {
        final qw = w - 0.41 + q * 0.164;
        if (qw.abs() > 1.4) continue;
        final qy = f.center.dy + math.sin(qw) * h * 1.02, farbe = Paint()..strokeWidth = 1.6 * math.cos(qw)..color = const Color(0x8C6B4A1E);
        c
          ..drawLine(Offset(f.left, qy), Offset(f.left + 6, qy), farbe)
          ..drawLine(Offset(f.right - 6, qy), Offset(f.right, qy), farbe);
      }
    }
    c
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xCC0A0502), Color(0x000A0502), Color(0x000A0502), Color(0xD90A0502)], const [0, 0.3, 0.68, 1]))
      ..drawRect(Rect.fromLTRB(f.left, f.center.dy - h * 0.3, f.right, f.center.dy - h * 0.18), Paint()..color = const Color(0x33FFFFFF))
      ..restore();
    if (z._fest[i]) c.drawRect(f, Paint()..blendMode = BlendMode.multiply..color = const Color(0xFFFFCE6B));
    // Zwei Pfeilspitzen zeigen die Zeile, die zählt.
    if (i == 0 || i == b.n - 1) {
      for (final links in [if (i == 0) true, if (i == b.n - 1) false]) {
        final x = links ? f.left - 7 : f.right + 7, d = links ? 6.0 : -6.0;
        c.drawPath(
          Path()
            ..moveTo(x, f.center.dy)
            ..lineTo(x - d, f.center.dy - 6)
            ..lineTo(x - d, f.center.dy + 6)
            ..close(),
          Paint()..color = const Color(0xFF3A1D08),
        );
      }
    }
    if (z._fest[i] || (z._tastatur && z._marke == i)) {
      c.drawRRect(
        RRect.fromRectAndRadius(f.inflate(3.5), const Radius.circular(7)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = z._fest[i] ? const Color(0xFFFFDF8A) : MRoh.papier,
      );
    }
  }

  /// Der Überwurf hält Deckel und Kasten zusammen und klappt beim Öffnen hoch.
  void _buegel(Canvas c, double auf) {
    final r = b.buegel, t = Curves.easeOutBack.transform((z._auf / 0.34).clamp(0, 1));
    final ruck = z.ruhig || z.ende ? 0.0 : math.sin(z.stoss * 46) * 4 * math.exp(-z.stoss * 8);
    final angel = Offset(r.center.dx, r.top + 9);
    c
      ..save()
      ..translate(angel.dx + ruck, angel.dy - auf)
      ..scale(1, 1 - t * 1.72);
    final hoehe = r.height - 9, s = Stift(c, 4);
    final form = Path()
      ..moveTo(-15, 0)
      ..lineTo(-15, hoehe - 21)
      ..quadraticBezierTo(-24, hoehe - 12, -16, hoehe - 3)
      ..quadraticBezierTo(0, hoehe + 6, 16, hoehe - 3)
      ..quadraticBezierTo(24, hoehe - 12, 15, hoehe - 21)
      ..lineTo(15, 0)
      ..close();
    c.drawPath(form.shift(const Offset(3, 6)), Paint()..color = const Color(0x88050201)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    s.metall(form, _Schlossbild.messing, h: 1.2, kante: 1);
    s.metall(kreisPfad(Offset(0, hoehe - 11), 8.5), ton(_Schlossbild.messing, 0.15), h: 1.4, kante: 0.8);
    c.restore();
    // Das Scharnier am Deckel.
    c
      ..save()
      ..translate(angel.dx, angel.dy - auf);
    final rolle = RRect.fromRectAndRadius(const Rect.fromLTRB(-23, -9, 23, 5), const Radius.circular(6));
    c
      ..drawRRect(rolle.shift(const Offset(1.5, 3)), Paint()..color = const Color(0x77050201)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5))
      ..drawRRect(rolle, Paint()..shader = ui.Gradient.linear(const Offset(0, -9), const Offset(0, 5), [ton(_Schlossbild.messing, 0.1), ton(_Schlossbild.messing, 0.6), _Schlossbild.messing, ton(_Schlossbild.messing, -0.55)], const [0, 0.3, 0.55, 1]));
    for (final x in const [-9.0, 9.0]) {
      c.drawLine(Offset(x, -8), Offset(x, 4), Paint()..strokeWidth = 1.2..color = const Color(0x99301804));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_SchlossMaler alt) => true;
}
