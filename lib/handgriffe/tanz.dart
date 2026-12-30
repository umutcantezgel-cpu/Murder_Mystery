import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart' show MSchriftFamilie;
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/tanzboden.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tanz_spiel.dart';
import 'zustand.dart';

/// Tanzen lernen ([TanzSpiel]): Auf dem Parkett ist mit Kreide gezeichnet, wohin die Füße gehören. Erst tanzt jemand vor,
/// dann setzt man selbst Fuß um Fuß, und mit jedem Schritt spielt die Spieluhr einen Ton weiter.
class Tanz extends StatefulWidget {
  const Tanz({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tanz> createState() => _TanzState();
}

/// Ein Fuß unterwegs.
class _Fuss {
  _Fuss(this.links);

  final bool links;
  Tritt von = (ort: Offset.zero, dreht: 0), nach = (ort: Offset.zero, dreht: 0);
  double seit = 9, dauer = 0.2, huepft = 0;

  void geh(Tritt t, {double dauer = 0.2, double huepft = 0}) {
    von = jetzt;
    nach = t;
    // Immer der kürzere Weg herum.
    final d = (t.dreht - von.dreht + math.pi) % (2 * math.pi) - math.pi;
    von = (ort: von.ort, dreht: t.dreht - d);
    seit = 0;
    this.dauer = dauer;
    this.huepft = huepft;
  }

  double get _t => (seit / dauer).clamp(0.0, 1.0);
  Tritt get jetzt {
    final t = Curves.easeInOut.transform(_t);
    return (ort: Offset.lerp(von.ort, nach.ort, t)!, dreht: ui.lerpDouble(von.dreht, nach.dreht, t)!);
  }

  double get hoch => math.sin(_t * math.pi) * (0.7 + huepft);
}

class _TanzState extends HandgriffZustand<Tanz> {
  late final spiel = TanzSpiel(widget.szene);
  late final String _wer = widget.szene.text('wer');
  final ich = [_Fuss(true), _Fuss(false)], lehrer = [_Fuss(true), _Fuss(false)];
  final _spuren = <(Tritt, double)>[];
  Tanzweg? weg;
  ui.Image? _boden;
  Size? _groesse;
  Rect _feld = Rect.zero;
  Offset _zeiger = Offset.zero, _uhrplatz = Offset.zero, rand0 = Offset.zero;
  double m = 1;
  bool _ende = false;
  int _schlag = -9;
  double _seitSchlag = 9;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.05, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anfang = widget.szene.text('anfang');
      melde([if (anfang.isNotEmpty) anfang, spiel.figur.text].join(' '), wer: _wer);
      lebe();
    });
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _boden?.dispose();
    spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final hoch = frei.height > frei.width * 0.9, d = math.min(dichte, 2.0);
    // Oben in der Ecke steht die Spieluhr, daneben wartet, wer vorgetanzt hat.
    m = (hoch ? math.min(frei.width / 46, frei.height / 84) : math.min(frei.height / 40, frei.width / 92)).clamp(0.5, 1.15);
    _uhrplatz = hoch ? Offset(frei.right - 10 * m, frei.top + 5 * m) : Offset(frei.right - 9.5 * m, frei.top + 5 * m);
    _feld = hoch ? Rect.fromLTRB(frei.left + 5 * m, frei.top + 14 * m, frei.right - 5 * m, frei.bottom - 15 * m) : Rect.fromLTRB(frei.left + 6 * m, frei.top + 3 * m, frei.right - 14 * m, frei.bottom - 2 * m);
    _zeiger = _feld.center;
    rand0 = Offset(frei.left + m, frei.top + (hoch ? 1.5 : 0) * m);
    _boden?.dispose();
    _boden = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Tanzboden.boden(c, flaeche, m);
    });
    _spuren.clear();
    _neuerWeg(gleich: true);
  }

  ({Tritt links, Tritt rechts}) get _warteplatz => (links: (ort: _uhrplatz + Offset(-2.7, 14) * m, dreht: -0.12), rechts: (ort: _uhrplatz + Offset(2.7, 14) * m, dreht: 0.12));

  void _neuerWeg({bool gleich = false}) {
    final w = weg = Tanzweg(spiel.figur, _feld, m), dran = spiel.phase == Tanzphase.dran || spiel.phase == Tanzphase.danach || spiel.geschafft;
    for (final (i, f) in [...ich, ...lehrer].indexed) {
      final platz = (i < 2) == dran ? w.start : _warteplatz;
      f.geh(f.links ? platz.links : platz.rechts, dauer: gleich ? 0.001 : 0.55);
      if (gleich) f.seit = 1;
    }
  }

  void _stelle(List<_Fuss> wer, int i, {bool huepft = false}) {
    final t = weg!.tritte[i];
    for (final f in wer) {
      final hin = f.links ? t.links : t.rechts;
      if (hin != null) f.geh(hin, dauer: huepft ? 0.32 : 0.2, huepft: huepft ? 0.8 : 0);
    }
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    final i = spiel.ziel;
    if (i == null) {
      spiel.weiter();
    } else if ((p - weg!.ziel(i)).distance > 15 * m) {
      melde(L.of(context).handgriff_tanz_daneben);
    } else {
      spiel.tritt();
    }
    lebe();
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) => spiel.hoch();

  @override
  void verwerfe() => spiel.hoch();

  /// Mit Tasten tanzt man mit den Füßen, nicht mit dem Zeiger: links, rechts, hoch für beide, Leertaste für den nächsten.
  @override
  bool verarbeiteTaste(KeyEvent e) {
    final k = e.logicalKey, druck = handgriffDruck.contains(k);
    if (!druck && !handgriffPfeile.contains(k)) return super.verarbeiteTaste(e);
    if (e is KeyDownEvent) {
      finger = false;
      spiel.ziel == null
          ? spiel.weiter()
          : spiel.tritt(
              seite: druck
                  ? null
                  : k == LogicalKeyboardKey.arrowLeft
                  ? -1
                  : k == LogicalKeyboardKey.arrowRight
                  ? 1
                  : 0,
            );
      lebe();
    } else if (e is KeyUpEvent) {
      spiel.hoch();
    }
    return true;
  }

  double _lage(Offset o) => ((o.dx / flaeche.width) * 2 - 1) * 0.6;

  @override
  bool schritt(double dt) {
    final l = L.of(context), klang = Klang.instanz, fertig = spiel.fertig;
    _seitSchlag += dt;
    for (final f in [...ich, ...lehrer]) {
      f.seit += dt;
    }
    for (final (was, i) in spiel.schritt(dt)) {
      switch (was) {
        case Tanzereignis.ansage:
          _spuren.clear();
          _neuerWeg();
          melde(spiel.figur.text, wer: _wer);
        case Tanzereignis.schlag:
          _schlag = i;
          _seitSchlag = 0;
          klang.taste(TanzSpiel.bass(i), art: 'spieluhr', laut: i < 0 ? 0.3 : (i % 3 == 0 ? 0.42 : 0.2));
        case Tanzereignis.vor:
          final huepft = spiel.figur.schritte[i] == Tanzschritt.huepfer;
          _stelle(lehrer, i, huepft: huepft);
          klang
            ..taste(TanzSpiel.ton(i), art: 'spieluhr', laut: 0.7, lage: _lage(weg!.ziel(i)))
            ..spiele('stock', laut: huepft ? 0.5 : 0.22, tonhoehe: 1.3, spuerbar: false);
        case Tanzereignis.dran:
          _spuren.clear();
          final s = weg!.start, w = _warteplatz;
          for (final f in ich) {
            f.geh(f.links ? s.links : s.rechts, dauer: 0.6);
          }
          for (final f in lehrer) {
            f.geh(f.links ? w.links : w.rechts, dauer: 0.7);
          }
          setState(() {});
        case Tanzereignis.genau || Tanzereignis.gut || Tanzereignis.spaet:
          final x = spiel.figur.schritte[i], huepft = x == Tanzschritt.huepfer;
          _stelle(ich, i, huepft: huepft);
          final links = weg!.tritte[i].links;
          if (links != null && x != Tanzschritt.verbeugung) _spuren.add((links, zeit.value));
          klang
            ..taste(TanzSpiel.ton(i), art: 'spieluhr', laut: 0.85, lage: _lage(weg!.ziel(i)))
            ..spiele('stock', laut: huepft ? 0.75 : 0.4, tonhoehe: x == Tanzschritt.links ? 0.9 : 1.05, spuerbar: false);
          huepft ? Haptics.medium() : Haptics.selection();
          if (was == Tanzereignis.genau) zeigeEffekt(weg!.ziel(i), funkeln: true);
          setState(() {});
        case Tanzereignis.gestolpert:
          klang.spiele('pech', laut: 0.3);
          Haptics.heavy();
          melde(l.handgriff_tanz_frueh);
        case Tanzereignis.zukurz:
          melde(l.handgriff_tanz_kurz);
        case Tanzereignis.gelobt:
          melde(spiel.figur.gut, wer: _wer);
          setState(() {});
        case Tanzereignis.nochmal:
          melde(spiel.figur.nochmal, wer: _wer);
        case Tanzereignis.geschafft:
          Haptics.heavy();
          setState(() {});
      }
    }
    if (spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    spiel.tipp();
    melde(spiel.gefuehrt ? L.of(context).handgriff_tanz_gefuehrt : L.of(context).handgriff_tanz_langsam);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), n = spiel.figuren.length;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: spiel.phase == Tanzphase.vormachen || spiel.phase == Tanzphase.ansage ? l.handgriff_tanz_zusehen : widget.szene.text('auftrag'),
      stand: l.handgriff_takt_stand(math.min(spiel.stand + 1, n), n),
      onZurueck: widget.onZurueck,
      onTipp: spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung,
      meldungUnten: g.height > g.width * 0.9 ? null : 0.62,
      fertig: spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tanz-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tanz-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z.spiel, z.zeit]));

  final _TanzState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z.spiel, w = z.weg!, m = z.m, t = z.zeit.value, b = z._boden!;
    c
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _kreide(c, w, m);
    for (final (s, seit) in z._spuren) {
      Tanzboden.nass(c, s.ort, s.dreht, m, (1 - (t - seit) / 9).clamp(0.0, 1.0), links: true);
    }
    final ziel = spiel.ziel;
    if (ziel != null) {
      // Der übernächste Schuh glimmt schon.
      for (var i = ziel + 1, n = 0; i < w.tritte.length && n < 1; i++) {
        if (!spiel.figur.schritte[i].tut) continue;
        _schuhe(c, w, i, m, Tanzboden.gold, 0.5, 0.05);
        n++;
      }
      _ziel(c, w, ziel, m, t);
    }
    final puls = math.exp(-z._seitSchlag * 5);
    Tanzboden.taenzer(c, z._uhrplatz, m, z._schlag < 0 ? z._schlag + 3 : z._schlag, puls);
    // Wer vorgetanzt hat, wippt mit dem Fuß.
    final lehrerZuerst = spiel.phase == Tanzphase.dran || spiel.phase == Tanzphase.danach;
    for (final wer in lehrerZuerst ? [z.lehrer, z.ich] : [z.ich, z.lehrer]) {
      final ist = identical(wer, z.ich), stolpert = ist && spiel.seitStolpern < 0.5 ? math.sin(spiel.seitStolpern * 34) * (1 - spiel.seitStolpern * 2) : 0.0;
      for (final f in wer) {
        final o = f.jetzt, wippt = !ist && !f.links && f.seit > f.dauer && lehrerZuerst ? puls * 0.35 : 0.0;
        // Beim Verbeugen rücken die Füße zusammen.
        Tanzboden.schuh(c, ist ? z.widget.szene.text('schuhe', 'stiefel') : 'seide', o.ort, o.dreht, m, links: f.links, hoch: math.max(f.hoch, wippt), wackelt: stolpert);
      }
    }
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _kreide(Canvas c, Tanzweg w, double m) {
    final p = Path()..moveTo(w.linie.first.dx, w.linie.first.dy);
    for (final o in w.linie.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    c
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9 * m..color = const Color(0x18F4EBD8)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.6 * m))
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.28 * m..strokeCap = StrokeCap.round..color = const Color(0x7AF4EBD8));
    // Der Name der Figur, mit Kreide an den Rand geschrieben.
    final wort = TextPainter(
      text: TextSpan(text: z.spiel.figur.titel, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 4.3 * m, color: const Color(0xB4F4EBD8))),
      textDirection: TextDirection.ltr,
    )..layout();
    wort
      ..paint(c, Offset(z.rand0.dx, z.rand0.dy))
      ..dispose();
    for (var i = 0; i < w.tritte.length; i++) {
      final s = z.spiel.figur.schritte[i];
      if (s == Tanzschritt.verbeugung) continue;
      _schuhe(c, w, i, m, Tanzboden.kreide, 0.34, 0.03);
      if (s == Tanzschritt.huepfer) {
        // Zwei kleine Bögen: Hier geht es nach oben.
        final o = w.ziel(i);
        for (final r in const [7.4, 8.8]) {
          c.drawArc(Rect.fromCircle(center: o, radius: r * m), -math.pi * 0.72, math.pi * 0.44, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3 * m..strokeCap = StrokeCap.round..color = const Color(0x88F4EBD8));
        }
      }
    }
  }

  void _schuhe(Canvas c, Tanzweg w, int i, double m, Color f, double staerke, double voll) {
    final t = w.tritte[i];
    if (t.links case final x?) Tanzboden.umriss(c, x.ort, x.dreht, m, links: true, farbe: f, staerke: staerke, voll: voll);
    if (t.rechts case final x?) Tanzboden.umriss(c, x.ort, x.dreht, m, links: false, farbe: f, staerke: staerke, voll: voll);
  }

  /// Der goldene Schuh, und ein Ring, der auf dem Schlag bei ihm ankommt.
  void _ziel(Canvas c, Tanzweg w, int i, double m, double t) {
    final spiel = z.spiel, o = w.ziel(i), ab = i - spiel.uhr, wartet = ab <= 0, puls = 0.5 + 0.5 * math.sin(t * 6), r = 7.2 * m;
    c.drawCircle(o, r * 1.7, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 200, 100, 0.3 + (wartet ? 0.16 * puls : 0)), const Color(0x00FFC864)]).createShader(Rect.fromCircle(center: o, radius: r * 1.7)));
    _schuhe(c, w, i, m, Tanzboden.gold, 1, 0.42);
    Paint ring(double breit, double a) => Paint()..style = PaintingStyle.stroke..strokeWidth = breit * m..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 224, 150, a);
    c.drawCircle(o, r, ring(0.35, 0.5));
    if (spiel.figur.schritte[i] == Tanzschritt.verbeugung) {
      // Halten, bis der Kreis sich schließt.
      if (spiel.beugt > 0) c.drawArc(Rect.fromCircle(center: o, radius: r), -math.pi / 2, spiel.beugt * 2 * math.pi, false, ring(1.2, 1));
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(Path()..moveTo(o.dx + s * 1.5 * m, o.dy - r - 2.6 * m)..lineTo(o.dx, o.dy - r - 1.2 * m), ring(0.4, 0.8));
      }
    }
    if (!wartet && ab < 1.6) {
      final k = 1 - ab / 1.6;
      c.drawCircle(o, r + 13 * m * (1 - k), ring(0.3 + 0.5 * k, 0.25 + 0.7 * k));
    } else if (wartet) {
      c.drawCircle(o, r + puls * 0.8 * m, ring(0.7, 0.9));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
