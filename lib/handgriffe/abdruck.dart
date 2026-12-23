import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'abdruck_spiel.dart';
import 'bild/fingerbild.dart';
import 'bild/fundstuecke.dart';
import 'bild/griffstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Einen Fingerabdruck sichern: den Gegenstand einstauben, einen klaren Abdruck
/// mit Folie abziehen und in der Kartei die passende Hand finden.
class Fingerabdruck extends StatefulWidget {
  const Fingerabdruck({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Fingerabdruck> createState() => _FingerabdruckState();
}

class _FingerabdruckState extends HandgriffZustand<Fingerabdruck> {
  late final Fundstueck _ding = griffstuecke[widget.szene.text('ding')] ?? fundstuecke[widget.szene.text('ding')] ?? griffstuecke['trinkglas']!;
  late final AbdruckSpiel _spiel = AbdruckSpiel(widget.szene, Size(_ding.breite, _ding.hoehe));
  _AbdruckBilder? _bilder;
  bool _begonnen = false, _karte = false, _ende = false;

  @override
  void dispose() {
    _bilder?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _spiel.zeiger;

  @override
  bool schritt(double dt) {
    final vorher = _spiel.phase, lebt = _spiel.schritt(dt);
    if (vorher != _spiel.phase) setState(() {});
    if (_spiel.phase == Abdruckphase.bewiesen && _spiel.lauf == 1 && !_karte) setState(() => _karte = true);
    return lebt;
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    _spiel.vermesse(frei);
    if (_bilder?.groesse != pixel) {
      _bilder?.dispose();
      _bilder = _AbdruckBilder(_spiel, _ding, flaeche, pixel, einheit, dichte);
    }
  }

  bool get _staeubt => _spiel.phase == Abdruckphase.staeuben;

  @override
  void druecke(Offset p) {
    // Ein Druck auf einen klaren Abdruck soll abziehen, nicht weiter stäuben.
    if (_staeubt && _spiel.bei(p, rand: rand * 0.3) == null) {
      _spiel.beginneStrich(p);
      streicht();
    } else {
      _spiel.bewege(p);
    }
  }

  @override
  void bewege(Offset p) {
    if (gedrueckt && _staeubt && gezogen && !_begonnen) setState(() => _begonnen = true);
    if (gedrueckt && _staeubt && gezogen && _spiel.striche.isEmpty) _spiel.beginneStrich(p);
    final strich = gedrueckt && gezogen;
    _spiel.bewege(p, streicht: strich);
    if (strich && _staeubt) streicht();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (!kurz || !_staeubt) return;
    final a = _spiel.bei(p, rand: rand * 0.4);
    if (a == null) return;
    if (a.verwischt) {
      Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
      melde(a.text.isEmpty ? L.of(context).handgriff_abdruck_verwischt : a.text);
      return;
    }
    Haptics.medium();
    Klang.instanz.spiele('folie', laut: 0.8);
    melde(null);
    setState(() => _spiel.ziehAb(a));
    lebe();
  }

  void _blaettere(int um) {
    if (_spiel.phase != Abdruckphase.vergleichen) return;
    Klang.instanz.spiele('blatt', laut: 0.35, tonhoehe: 1.1);
    setState(() => _spiel.blaettere(um));
  }

  void _passt() {
    final gut = _spiel.passt();
    if (gut) {
      Haptics.heavy();
      Klang.instanz.spiele('erfolg', laut: 0.6);
      melde(null);
      lebe();
    } else {
      _falsch(L.of(context).handgriff_abdruck_falsch);
    }
    setState(() {});
  }

  void _keine() {
    if (_spiel.keine()) {
      Haptics.medium();
      Klang.instanz.spiele('erfolg', laut: 0.6);
      melde(null);
      setState(() => _karte = true);
    } else {
      _falsch(L.of(context).handgriff_abdruck_doch);
    }
  }

  void _falsch(String t) {
    Haptics.light();
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.5);
    melde(t);
  }

  void _tipp() {
    final l = L.of(context), staeubt = _staeubt;
    if (!_spiel.tipp()) return;
    lebe();
    setState(() {});
    melde(staeubt ? (_spiel.tippZiel!.klar ? l.handgriff_tipp_abziehen : l.handgriff_tipp_staub) : l.handgriff_tipp_karte);
  }

  void _gelesen() => setState(() {
    _karte = false;
    _spiel.weiter();
    if (_spiel.genug) {
      if (widget.szene.text('ende').isEmpty) {
        widget.onFertig(_spiel.ergebnis);
      } else {
        _ende = true;
      }
    }
  });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), vergleicht = _spiel.phase == Abdruckphase.vergleichen, a = _spiel.gewaehlt;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: vergleicht || _spiel.phase == Abdruckphase.bewiesen ? widget.szene.text('frage', l.handgriff_abdruck_vergleichen) : widget.szene.text('auftrag'),
      stand: vergleicht ? l.handgriff_stand(_spiel.karte + 1, _spiel.kartei.length) : l.handgriff_stand(_spiel.geschafft, _spiel.anzahl),
      onZurueck: widget.onZurueck,
      onTipp: _staeubt || vergleicht ? _tipp : null,
      onTaste: verarbeiteTaste,
      onBlaettern: _blaettere,
      meldung: meldung ?? (_begonnen || !_staeubt ? null : l.handgriff_abdruck_hilfe),
      werkzeuge: !vergleicht
          ? const []
          : [
              HandgriffWerkzeug(l.handgriff_vorige, Icons.chevron_left_rounded, gewaehlt: false, onTap: () => _blaettere(-1)),
              HandgriffWerkzeug(l.handgriff_naechste, Icons.chevron_right_rounded, gewaehlt: false, onTap: () => _blaettere(1)),
              HandgriffWerkzeug(l.handgriff_abdruck_keiner, Icons.person_off_outlined, gewaehlt: false, onTap: _keine),
            ],
      fertig: vergleicht && !_spiel.aktuell.ausgeschlossen ? HandgriffFertig(l.handgriff_abdruck_passt, _passt, schluessel: const Key('abdruck-passt')) : null,
      auflage: _karte && a != null
          ? HandgriffAuflage(
              key: ValueKey(a.id),
              titel: _spiel.phase == Abdruckphase.bewiesen ? _spiel.aktuell.name : l.handgriff_abdruck_fremd,
              text: a.text,
              knopf: l.handgriff_weiter,
              onKnopf: _gelesen,
            )
          : _ende
          ? HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis))
          : null,
      szene: spielflaeche(
        flaechenKey: const Key('abdruck-flaeche'),
        cursor: _staeubt ? SystemMouseCursors.none : SystemMouseCursors.precise,
        onRad: (d) => _blaettere(d > 0 ? 1 : -1),
        maler: () => _AbdruckMaler(_spiel, _bilder!, einheit, zeit, l, tasten: zeigerSichtbar, finger: () => finger),
      ),
    );
  }
}

class _AbdruckBilder {
  _AbdruckBilder(this.spiel, Fundstueck ding, Size flaeche, this.groesse, this.u, double dichte) : _d = math.min(dichte, 3) {
    final szene = spiel.szene, tischMass = math.min(_d, 2.0);
    tisch = _raster(groesse * tischMass, (c) {
      c.scale(u * tischMass);
      Untergrund(c, flaeche, 7, farbe: _farbe(szene.text('grundfarbe'))).male(szene.text('grund', 'samt'));
      c.drawRect(Offset.zero & flaeche, Paint()..color = const Color(0x4005040A));
    });
    _k = math.min(u * spiel.mass * _d, 2200 / math.max(ding.breite, ding.hoehe));
    feld = Rect.fromCenter(center: Offset.zero, width: ding.breite + 8, height: ding.hoehe + 8);
    this.ding = _aufFeld((c) => ding.male(Stift(c, 3, farbe: _farbe(szene.text('farbe')))));
    spuren = _aufFeld((c) {
      for (final a in spiel.abdruecke) {
        c
          ..save()
          ..translate(a.ort.dx, a.ort.dy)
          ..rotate(a.dreh)
          ..scale(a.breite / 2);
        if (a.verwischt) {
          // Ein Daumen, der gerutscht ist: viele blasse Lagen nebeneinander.
          final l = a.finger.linien(zeilen: 130, luecke: a.luecke);
          for (var i = 0; i < 9; i++) {
            c.save();
            c.translate((i - 4) * 0.085, (i - 4) * 0.05);
            Fingerbild.male(c, l, pulver.withValues(alpha: 0.2), zeilen: 130);
            c.restore();
          }
        } else {
          Fingerbild.male(c, a.finger.linien(luecke: a.luecke), pulver.withValues(alpha: 0.92));
        }
        c.restore();
      }
    });
  }

  final AbdruckSpiel spiel;
  final Size groesse;
  final double u, _d;
  late final double _k;
  late final Rect feld;
  late final ui.Image tisch, ding, spuren;
  final Map<Object, ui.Image> _gross = {};

  /// Auf Dunklem und Glas stäubt man hell, auf Hellem dunkel.
  late final Color pulver = switch (spiel.szene.text('pulver')) {
    'schwarz' => const Color(0xFF1D1917),
    'weiss' => const Color(0xFFF4F0E6),
    _ => const ['teller', 'tasse', 'tuerklinke'].contains(spiel.szene.text('ding')) ? const Color(0xFF1D1917) : const Color(0xFFF4F0E6),
  };

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;

  static ui.Image _raster(Size s, void Function(Canvas c) male) {
    final r = ui.PictureRecorder();
    male(Canvas(r));
    final p = r.endRecording(), b = p.toImageSync(math.max(1, s.width.ceil()), math.max(1, s.height.ceil()));
    p.dispose();
    return b;
  }

  ui.Image _aufFeld(void Function(Canvas c) male) => _raster(feld.size * _k, (c) {
    c
      ..scale(_k)
      ..translate(-feld.left, -feld.top);
    male(c);
  });

  /// Ein Abdruck bildschirmfüllend für den Vergleich, 2 mal 2,7 groß.
  ui.Image gross(Object wessen) => _gross[wessen] ??= () {
    final k = math.min(u * _d * 26, 900.0);
    return _raster(const Size(Fingerbild.breite, Fingerbild.hoehe) * k, (c) {
      c
        ..scale(k)
        ..translate(Fingerbild.breite / 2, Fingerbild.hoehe / 2);
      if (wessen is Abdruck) {
        Fingerbild.male(c, wessen.finger.linien(zeilen: 620, luecke: wessen.luecke), const Color(0xFF26211F), zeilen: 620);
      } else if (wessen is Karteikarte) {
        Fingerbild.male(c, wessen.finger.linien(zeilen: 620), const Color(0xFF1E2440), zeilen: 620);
      }
    });
  }();

  void dispose() {
    for (final b in [tisch, ding, spuren, ..._gross.values]) {
      b.dispose();
    }
  }
}

class _AbdruckMaler extends CustomPainter {
  _AbdruckMaler(this.spiel, this.bilder, this.u, this.zeit, this.l, {required this.tasten, required this.finger}) : super(repaint: Listenable.merge([spiel, zeit]));

  final AbdruckSpiel spiel;
  final _AbdruckBilder bilder;
  final double u;
  final ValueNotifier<double> zeit;
  final L l;
  final bool tasten;
  final bool Function() finger;

  static Rect _ganz(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
  static Paint get _filter => Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas c, Size size) {
    c
      ..drawImageRect(bilder.tisch, _ganz(bilder.tisch), Offset.zero & size, _filter)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(u);
    switch (spiel.phase) {
      case Abdruckphase.staeuben:
        _ding(c);
        if (spiel.tippZiel case final z?) maleTippRing(c, spiel.nachWelt(z.ort), zeit.value, r: z.breite * spiel.mass * 1.2);
        _pinsel(c);
        if (tasten) maleZeiger(c, spiel.zeiger);
      case Abdruckphase.abziehen:
        _ding(c);
        _folie(c);
      case Abdruckphase.vergleichen || Abdruckphase.bewiesen:
        _vergleich(c);
    }
    c.restore();
  }

  void _ding(Canvas c) {
    final f = bilder.feld;
    c
      ..save()
      ..translate(spiel.frei.center.dx, spiel.frei.center.dy)
      ..scale(spiel.mass)
      ..drawImageRect(bilder.ding, _ganz(bilder.ding), f, _filter);
    if (spiel.striche.isNotEmpty) {
      Path weg() {
        final p = Path();
        for (final s in spiel.striche) {
          p.moveTo(s.first.dx, s.first.dy);
          if (s.length == 1) p.lineTo(s.first.dx + 0.01, s.first.dy);
          for (final q in s.skip(1)) {
            p.lineTo(q.dx, q.dy);
          }
        }
        return p;
      }

      final p = weg();
      Paint strich(double breite, Color farbe) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = AbdruckSpiel.pinsel * 2 * breite
        ..color = farbe;
      // Feiner Staub bleibt überall hängen, wo der Pinsel war, aber nur auf dem Ding.
      c.saveLayer(f, Paint());
      for (final (b, a) in const [(1.1, 0.05), (0.9, 0.07), (0.6, 0.07)]) {
        c.drawPath(p, strich(b, bilder.pulver.withValues(alpha: a)));
      }
      c
        ..drawImageRect(bilder.ding, _ganz(bilder.ding), f, _filter..blendMode = BlendMode.dstIn)
        ..restore()
        ..saveLayer(f, Paint());
      for (final (b, a) in const [(1.05, 0.15), (0.92, 0.25), (0.8, 0.4), (0.68, 1.0)]) {
        c.drawPath(p, strich(b, Color.fromRGBO(255, 255, 255, a)));
      }
      c
        ..drawImageRect(bilder.spuren, _ganz(bilder.spuren), f, _filter..blendMode = BlendMode.srcIn)
        ..restore();
    }
    for (final a in spiel.abdruecke) {
      if (!a.erledigt) continue;
      // Schon gesichert: ein blasses Klebeband darüber.
      c
        ..save()
        ..translate(a.ort.dx, a.ort.dy)
        ..rotate(a.dreh)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: a.breite * 1.3, height: a.breite * 1.7), const Radius.circular(0.4)), Paint()..color = const Color(0x55E9D9A6))
        ..restore();
    }
    c.restore();
  }

  void _pinsel(Canvas c) {
    final o = spiel.zeiger;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.9);
    final s = Stift(c, 5);
    // Weicher runder Pinsel, der Stiel zeigt nach rechts oben.
    s.koerper(eckPfad(const Offset(17, 0), 16, 1.8, 0.9), const Color(0xFF241A16), h: 1.2, glanz: 0.4);
    s.metall(eckPfad(const Offset(7.6, 0), 4, 2.6, 0.5), const Color(0xFFC79A3F), h: 0.8);
    final haar = Path()
      ..moveTo(6, -1.2)
      ..cubicTo(3, -4.6, -3, -4.4, -4, 0)
      ..cubicTo(-3, 4.4, 3, 4.6, 6, 1.2)
      ..close();
    s.koerper(haar, const Color(0xFF6B5847), h: 0.7, glanz: 0.3, kante: 0);
    for (var i = 0; i < 26; i++) {
      final w = (i / 25 - 0.5) * 2;
      s.linie(Path()..moveTo(5.6, w * 1.1)..quadraticBezierTo(1.5, w * 4.2, -3.4 + w.abs() * 1.6, w * 3.3), i.isEven ? const Color(0x59F0DFC4) : const Color(0x59241509), 0.16);
    }
    c.restore();
  }

  /// Die Folie legt sich auf, wird angedrückt und nimmt den Abdruck mit.
  void _folie(Canvas c) {
    final a = spiel.gewaehlt!, t = spiel.lauf;
    final auf = Curves.easeOutCubic.transform((t / 0.35).clamp(0, 1)), hoch = Curves.easeInOutCubic.transform(((t - 0.55) / 0.45).clamp(0, 1));
    final von = spiel.nachWelt(a.ort), o = Offset.lerp(von, spiel.frei.center, hoch)!;
    final b = a.breite * spiel.mass * 1.35 * (1 + hoch * 1.7) * (1.35 - 0.35 * auf);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(a.dreh * (1 - hoch));
    final r = Rect.fromCenter(center: Offset.zero, width: b, height: b * 1.36);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(Offset(0.6 + hoch, 0.8 + hoch * 2)), const Radius.circular(0.6)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)), Paint()..color = Color.fromRGBO(238, 232, 214, (0.3 + 0.62 * hoch) * auf))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.2..color = const Color(0x99FFFFFF));
    if (hoch > 0) {
      final p = Rect.fromCenter(center: Offset.zero, width: b / 1.35, height: b / 1.35 * 1.35);
      c.drawImageRect(bilder.gross(a), _ganz(bilder.gross(a)), p, _filter..color = Color.fromRGBO(0, 0, 0, hoch));
    }
    // Der Glanz läuft beim Andrücken einmal darüber.
    final g = ((t - 0.3) / 0.3).clamp(0.0, 1.0);
    if (g > 0 && g < 1) {
      c
        ..clipRect(r)
        ..drawRect(Rect.fromLTWH(r.left + r.width * (g * 1.4 - 0.4), r.top, r.width * 0.3, r.height), Paint()..color = const Color(0x44FFFFFF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    }
    c.restore();
  }

  // Der Vergleich: zwei Karten, auf beiden dieselbe Stelle unter der Lupe.

  (Rect, Rect) get _karten {
    final f = spiel.frei;
    if (f.height > f.width) {
      final h = math.min(f.height * 0.49, f.width * 0.92);
      return (Rect.fromLTWH(f.left, f.center.dy - h - 0.8, f.width, h), Rect.fromLTWH(f.left, f.center.dy + 0.8, f.width, h));
    }
    final b = math.min(f.width * 0.49, f.height * 1.35), h = math.min(f.height, b / 1.12);
    return (Rect.fromLTWH(f.center.dx - b - 1, f.center.dy - h / 2, b, h), Rect.fromLTWH(f.center.dx + 1, f.center.dy - h / 2, b, h));
  }

  Rect _druckfeld(Rect k) {
    final h = k.height - 5, b = h * Fingerbild.breite / Fingerbild.hoehe;
    return Rect.fromLTWH(k.left + 3.4, k.top + 2.5, b, h);
  }

  void _vergleich(Canvas c) {
    final (oben, unten) = _karten;
    final a = spiel.gewaehlt!, k = spiel.aktuell;
    _karte(c, oben, l.handgriff_abdruck_tatort, a.name, bilder.gross(a), const Color(0xFFEFE8D8), 1);
    _karte(c, unten, k.name, k.text, bilder.gross(k), const Color(0xFFF1E6C8), 2, kartei: true);
    final d1 = _druckfeld(oben), d2 = _druckfeld(unten);
    if (k.ausgeschlossen) {
      final p = Paint()..strokeWidth = 0.9..strokeCap = StrokeCap.round..color = const Color(0xCCB3261E);
      c
        ..drawLine(d2.topLeft + const Offset(1, 2), d2.bottomRight - const Offset(1, 2), p)
        ..drawLine(d2.topRight + const Offset(-1, 2), d2.bottomLeft + const Offset(1, -2), p);
    }
    if (spiel.phase == Abdruckphase.bewiesen) {
      _beweis(c, d1, d2);
      return;
    }
    // Der Zeiger liegt auf einem der beiden Abdrücke; die Stelle gilt für beide.
    final z = finger() ? spiel.zeiger - const Offset(0, 7) : spiel.zeiger;
    for (final d in [d1, d2]) {
      if (!d.inflate(2).contains(z)) continue;
      final q = Offset((z.dx - d.left) / d.width, (z.dy - d.top) / d.height);
      _lupe(c, d1, bilder.gross(a), q);
      _lupe(c, d2, bilder.gross(k), q);
      break;
    }
  }

  void _karte(Canvas c, Rect r, String titel, String text, ui.Image druck, Color papier, int samen, {bool kartei = false}) {
    c
      ..save()
      ..translate(r.center.dx, r.center.dy);
    final s = Stift(c, samen), p = eckPfad(Offset.zero, r.width, r.height, 0.7);
    s.papier(p, papier, h: 0.9, fasern: 90);
    if (kartei) {
      c.drawLine(Offset(-r.width / 2 + 1, -r.height / 2 + 1.6), Offset(r.width / 2 - 1, -r.height / 2 + 1.6), Paint()..strokeWidth = 0.22..color = const Color(0x99A3242F));
    }
    c.restore();
    final d = _druckfeld(r);
    c
      ..drawRect(d.inflate(0.5), Paint()..color = const Color(0x40FFFFFF))
      ..drawRect(d.inflate(0.5), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.14..color = const Color(0x66503820))
      ..drawImageRect(druck, _ganz(druck), d, _filter);
    final platz = r.right - d.right - 3.4;
    if (platz < 6) return;
    var y = d.top + 1;
    for (final (t, stil, g) in [(titel, MPapierSchrift.ueberschrift, 3.1), (text, MPapierSchrift.hand, 3.0)]) {
      if (t.isEmpty) continue;
      final tp = TextPainter(text: TextSpan(text: t, style: stil.copyWith(fontSize: g * 10, height: 1.15)), textDirection: TextDirection.ltr, maxLines: 6, ellipsis: '…')..layout(maxWidth: platz * 10);
      c
        ..save()
        ..translate(d.right + 2, y)
        ..scale(0.1);
      tp.paint(c, Offset.zero);
      c.restore();
      y += tp.height / 10 + 1.4;
      tp.dispose();
    }
  }

  void _lupe(Canvas c, Rect d, ui.Image druck, Offset q) {
    const r = 7.2, zoom = 2.3;
    final m = Offset(d.left + d.width * q.dx.clamp(0, 1), d.top + d.height * q.dy.clamp(0, 1)), kreis = kreisPfad(m, r);
    c
      ..drawPath(kreis.shift(const Offset(0.7, 1.1)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1))
      ..save()
      ..clipPath(kreis)
      ..drawColor(const Color(0xFFF5F0E3), BlendMode.src)
      ..translate(m.dx, m.dy)
      ..scale(zoom)
      ..translate(-m.dx, -m.dy)
      ..drawImageRect(druck, _ganz(druck), d, _filter)
      ..restore()
      ..drawPath(kreis, Paint()..shader = const RadialGradient(colors: [Color(0x00000000), Color(0x00000000), Color(0x44000000)], stops: [0, 0.8, 1]).createShader(Rect.fromCircle(center: m, radius: r)));
    final ring = Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: m, radius: r + 0.7))..addOval(Rect.fromCircle(center: m, radius: r - 0.1));
    Stift(c, 1).metall(ring, const Color(0xFFC79A3F), h: 0);
  }

  /// Merkpunkt für Merkpunkt wird auf beiden Karten eingekreist und verbunden.
  void _beweis(Canvas c, Rect d1, Rect d2) {
    final m = spiel.merkpunkte, t = spiel.lauf * 1.25;
    Offset auf(Rect d, Offset p) => Offset(d.left + d.width * (p.dx / Fingerbild.breite + 0.5), d.top + d.height * (p.dy / Fingerbild.hoehe + 0.5));
    for (final (i, p) in m.indexed) {
      final a = ((t - i / m.length) * 3).clamp(0.0, 1.0);
      if (a <= 0) continue;
      final x = auf(d1, p), y = auf(d2, p), stift = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = const Color(0xFFC22A20);
      c
        ..drawArc(Rect.fromCircle(center: x, radius: 1.7), -1, math.pi * 2 * a, false, stift)
        ..drawArc(Rect.fromCircle(center: y, radius: 1.7), -1, math.pi * 2 * a, false, stift)
        ..drawLine(x, Offset.lerp(x, y, a)!, Paint()..strokeWidth = 0.2..color = const Color(0x99C22A20));
    }
  }

  @override
  bool shouldRepaint(_AbdruckMaler alt) => alt.bilder != bilder || alt.u != u || alt.tasten != tasten;
}
