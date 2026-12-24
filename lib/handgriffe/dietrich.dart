import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'dietrich_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein Schloss mit Haken und Spanner öffnen. Man sieht ins aufgeschnittene
/// Schloss, daneben den Zylinder von vorn.
class Dietrich extends StatefulWidget {
  const Dietrich({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Dietrich> createState() => _DietrichState();
}

class _DietrichState extends HandgriffZustand<Dietrich> {
  late final DietrichSpiel _spiel = DietrichSpiel(widget.szene);
  _Schlossbild? _bild;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  double _spitze = -10, _wende = 0, _lauf = 0;
  bool _begonnen = false, _ende = false;

  @override
  void dispose() {
    _bild?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  // Mit Tasten soll man den Stift so fein heben können wie mit dem Finger.
  @override
  double get tastenTempo => gedrueckt ? 7 : 40;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_bild?.pixel != pixel) {
      _bild?.dispose();
      _bild = _Schlossbild(widget.szene, _spiel.stifte.length, flaeche, frei, pixel, einheit, math.min(dichte, 2.5));
      if (_zeiger == Offset.zero) _zeiger = _bild!.nachWelt(Offset(_bild!.x(0), 40));
    }
  }

  @override
  bool schritt(double dt) {
    final ziel = _bild!.x(_spiel.aktiv), feder = _spiel.feder(dt, haelt: gedrueckt);
    _spitze += (ziel - _spitze) * (1 - math.exp(-dt * 18));
    final soll = _spiel.gesetzt / _spiel.stifte.length * 0.16;
    if (_spiel.offen) {
      _lauf = math.min(1, _lauf + dt / 1.7);
      _wende = 0.16 + Curves.easeInOutBack.transform((_lauf / 0.55).clamp(0, 1)) * (math.pi / 2 - 0.16);
      if (_lauf == 1 && !_ende) setState(() => _ende = true);
      return _lauf < 1;
    }
    _wende += (soll - _wende) * (1 - math.exp(-dt * 12));
    return feder || gedrueckt || (ziel - _spitze).abs() > 0.02 || (soll - _wende).abs() > 0.002 || _spiel.tippStift != null;
  }

  int _naechster(Offset p) {
    final x = _bild!.nachSchloss(p).dx;
    var b = 0;
    for (var i = 1; i < _spiel.stifte.length; i++) {
      if ((_bild!.x(i) - x).abs() < (_bild!.x(b) - x).abs()) b = i;
    }
    return b;
  }

  @override
  void druecke(Offset p) {
    if (_spiel.offen) return;
    _zeiger = _griff = p;
    _spiel.unter(_naechster(p));
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_spiel.offen) return;
    if (!gedrueckt) {
      _spiel.unter(_naechster(p));
      lebe();
      return;
    }
    switch (_spiel.hebe((_griff.dy - p.dy) / _bild!.mass)) {
      case Stiftereignis.klick:
        Haptics.medium();
        Klang.instanz.spiele('stiftsitz', laut: 0.8);
        setState(() => _begonnen = true);
        melde(L.of(context).handgriff_dietrich_klick);
      case Stiftereignis.zuWeit:
        Haptics.heavy();
        Klang.instanz.spiele('stiftfall', laut: 0.8);
        setState(() => _begonnen = true);
        melde(L.of(context).handgriff_dietrich_zuweit);
      case Stiftereignis.locker:
        Haptics.selection();
        Klang.instanz.spiele('stift', laut: 0.5);
        setState(() => _begonnen = true);
        melde(L.of(context).handgriff_dietrich_locker);
      case Stiftereignis.klemmt:
        Haptics.selection();
        Klang.instanz.spiele('stift', laut: 0.3);
        setState(() => _begonnen = true);
        melde(L.of(context).handgriff_dietrich_klemmt);
      case Stiftereignis.nichts:
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) => _los();

  @override
  void verwerfe() => _los();

  void _los() {
    if (_spiel.lasse()) {
      zeigeEffekt(_bild!.nachWelt(Offset(_bild!.x(_spiel.aktiv), _Schlossbild.fuge)), funkeln: true);
      melde(null);
      if (_spiel.offen) {
        Haptics.heavy();
        Klang.instanz.spiele('schlossauf', laut: 0.9);
      }
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _spiel.tipp();
    setState(() => _begonnen = true);
    melde(L.of(context).handgriff_tipp_stift);
    lebe();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: l.handgriff_stand(_spiel.gesetzt, _spiel.stifte.length),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.offen ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_dietrich_hilfe),
      auflage: _ende ? HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('dietrich-flaeche'), cursor: SystemMouseCursors.click, maler: () => _SchlossMaler(this)),
    );
  }
}

/// Wo auf der freien Fläche der Schnitt und der Zylinder von vorn stehen.
class Schlossmasse {
  Schlossmasse(Rect frei, this.stifte) {
    final hoch = frei.height > frei.width;
    // Der Schnitt ist 64 mal 50 groß, der Zylinder von vorn steht darüber oder links.
    if (hoch) {
      mass = math.min(frei.width / 66, frei.height * 0.55 / 50);
      ort = Offset(frei.center.dx - 30 * mass, frei.bottom - 50 * mass - 1);
      vornR = math.min(frei.width * 0.24, (ort.dy - frei.top) * 0.42);
      vorn = Offset(frei.center.dx, (frei.top + ort.dy) / 2);
    } else {
      mass = math.min(frei.height / 48, frei.width * 0.58 / 66);
      vornR = math.min(frei.height * 0.4, frei.width * 0.17);
      final b = vornR * 2 + 8 + 66 * mass, links = frei.center.dx - b / 2;
      vorn = Offset(links + vornR, frei.center.dy);
      ort = Offset(links + vornR * 2 + 8 + 4 * mass, frei.center.dy - 23 * mass);
    }
  }

  final int stifte;
  late final double mass, vornR;
  late final Offset ort, vorn;

  double x(int i) => 13 + i * 38 / (stifte - 1);
  Offset nachWelt(Offset p) => ort + p * mass;
}

/// Was sich nicht bewegt: Tür, Schlosskörper im Schnitt, Schild.
class _Schlossbild {
  _Schlossbild(this.szene, this.stifte, Size flaeche, Rect frei, this.pixel, double u, double dichte) : masse = Schlossmasse(frei, stifte) {
    grund = rastere(pixel * math.min(dichte, 2), (c) {
      c.scale(u * math.min(dichte, 2));
      Untergrund(c, flaeche, 11, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'dielen'));
      c.drawRect(Offset.zero & flaeche, Paint()..shader = ui.Gradient.radial(vorn, flaeche.longestSide * 0.7, const [Color(0x1A05040A), Color(0xB005040A)]));
      _schild(Stift(c, 4));
      c
        ..translate(ort.dx, ort.dy)
        ..scale(mass);
      _koerper(Stift(c, 9));
    });
  }

  final Map<String, Object?> szene;
  final int stifte;
  final Size pixel;
  final Schlossmasse masse;

  double get mass => masse.mass;
  double get vornR => masse.vornR;
  Offset get ort => masse.ort;
  Offset get vorn => masse.vorn;
  late final ui.Image grund;

  /// Höhen im Schnitt: Scherfuge zwischen Zylinder und Gehäuse, Schlüsselkanal.
  static const fuge = 24.0, kanalOben = 32.5, kanalUnten = 39.5, ruhe = 36.0;

  late final Color metall = farbeAus(szene.text('farbe')) ?? switch (szene.text('schloss')) { 'eisen' => const Color(0xFF6E6A68), 'silber' => const Color(0xFFB9BEC4), _ => const Color(0xFFC0913C) };

  double x(int i) => masse.x(i);
  Offset nachSchloss(Offset p) => (p - ort) / mass;
  Offset nachWelt(Offset p) => masse.nachWelt(p);

  void _schild(Stift s) {
    s.metall(kreisPfad(vorn, vornR), ton(metall, -0.12), h: 1.2, kante: 0.3);
    s.c.drawCircle(vorn, vornR * 0.9, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35..color = ton(metall, -0.5).withValues(alpha: 0.6));
    s.c.drawCircle(vorn + const Offset(0.2, 0.25), vornR * 0.9, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.2..color = ton(metall, 0.6).withValues(alpha: 0.5));
    for (var i = 0; i < 4; i++) {
      final o = vorn + Offset.fromDirection(math.pi / 4 + i * math.pi / 2, vornR * 0.76);
      s.metall(kreisPfad(o, vornR * 0.075), ton(metall, 0.05), h: 0.2);
      s.strich(o + Offset.fromDirection(i * 1.3, vornR * 0.05), o - Offset.fromDirection(i * 1.3, vornR * 0.05), ton(metall, -0.7), 0.25);
    }
    s.kreis(vorn, vornR * 0.6, ton(metall, -0.72));
  }

  void _koerper(Stift s) {
    final c = s.c, haus = eckPfad(const Offset(30, 23), 60, 46, 2.4);
    s.schatten(haus, h: 1.6, staerke: 0.7);
    s.metall(haus, ton(metall, -0.2), h: 0, kante: 0.3);
    // Schnittfläche: heller, mit feinen Fräsrillen.
    final schnitt = eckPfad(const Offset(30, 23), 57, 43, 1.4);
    c.drawPath(schnitt, Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(60, 46), [ton(metall, 0.18), ton(metall, -0.06), ton(metall, -0.34)], const [0, 0.5, 1]));
    c
      ..save()
      ..clipPath(schnitt);
    for (var i = 0; i < 150; i++) {
      final y = i * 0.32;
      s.strich(Offset(1, y), Offset(59, y + s.z.zwischen(-0.2, 0.2)), i.isEven ? const Color(0x14FFFFFF) : const Color(0x1A000000), 0.1);
    }
    // Der Zylinder unter der Fuge ist ein eigenes, dunkleres Stück.
    final kern = Path()..addRect(const Rect.fromLTRB(1.5, fuge, 57, 41.5));
    c.drawPath(kern, Paint()..shader = ui.Gradient.linear(const Offset(0, fuge), const Offset(0, 41.5), [ton(metall, 0.06), ton(metall, -0.16), ton(metall, -0.42)], const [0, 0.4, 1]));
    s
      ..strich(const Offset(1.5, fuge), const Offset(57, fuge), ton(metall, -0.75), 0.45)
      ..strich(const Offset(1.5, fuge + 0.4), const Offset(57, fuge + 0.4), ton(metall, 0.55).withValues(alpha: 0.6), 0.16)
      ..strich(const Offset(1.5, 41.5), const Offset(57, 41.5), ton(metall, -0.75), 0.4);
    const tief = Color(0xFF120D0A);
    final kanal = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2, kanalOben, 55, kanalUnten), const Radius.circular(0.8)));
    c.drawPath(kanal, Paint()..color = tief);
    c.drawRect(const Rect.fromLTRB(0, kanalOben, 55, kanalOben + 1.6), Paint()..shader = ui.Gradient.linear(const Offset(0, kanalOben), const Offset(0, kanalOben + 1.6), const [Color(0xCC000000), Color(0x00000000)]));
    for (var i = 0; i < stifte; i++) {
      final r = Rect.fromLTRB(x(i) - 2.5, 2.6, x(i) + 2.5, kanalOben + 0.5);
      c
        ..drawRect(r, Paint()..color = tief)
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.topRight, const [Color(0x99000000), Color(0x22FFFFFF), Color(0x66000000)], const [0, 0.6, 1]));
      s
        ..strich(r.topLeft, r.bottomLeft, ton(metall, -0.6), 0.2)
        ..strich(r.topRight, r.bottomRight, ton(metall, 0.35), 0.2);
    }
    c.restore();
  }

  void dispose() => grund.dispose();
}

class _SchlossMaler extends CustomPainter {
  _SchlossMaler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DietrichState z;

  static const _stahl = Color(0xFFB4BAC2), _messing = Color(0xFFDDAE4E), _gold = Color(0xFFFFD27A);

  @override
  void paint(Canvas c, Size size) {
    final b = z._bild!, spiel = z._spiel, t = z.zeit.value;
    c
      ..drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _vonVorn(c, b);
    c
      ..save()
      ..translate(b.ort.dx, b.ort.dy)
      ..scale(b.mass);
    for (final (i, s) in spiel.stifte.indexed) {
      _stift(c, b, i, s, t);
    }
    _haken(c, b, t);
    c.restore();
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    if (spiel.offen) _licht(c);
    c.restore();
  }

  void _stift(Canvas c, _Schlossbild b, int i, Schlossstift s, double t) {
    final spiel = z._spiel, haelt = z.gedrueckt && i == spiel.aktiv;
    // Der klemmende Stift zittert unter dem Haken.
    final zittert = haelt && i == spiel.klemmt && s.hub > 0.3 ? math.sin(t * 70) * 0.1 : 0.0;
    final x = b.x(i) + zittert, laenge = 12 - s.soll;
    final unten = _Schlossbild.ruhe - s.hub, oben = unten - laenge, grenze = s.gesetzt ? _Schlossbild.fuge : oben;
    final st = Stift(c, 3 + i);
    // Feder: Zickzack zwischen Deckel und Oberstift.
    final federUnten = grenze - 6.2, windungen = 7;
    for (final vorn in const [false, true]) {
      final p = Path();
      for (var w = 0; w < windungen; w++) {
        final y1 = 3 + (federUnten - 3) * w / windungen, y2 = 3 + (federUnten - 3) * (w + 0.5) / windungen, y3 = 3 + (federUnten - 3) * (w + 1) / windungen;
        if (vorn) {
          p
            ..moveTo(x - 1.6, y1)
            ..lineTo(x + 1.6, y2);
        } else {
          p
            ..moveTo(x + 1.6, y2)
            ..lineTo(x - 1.6, y3);
        }
      }
      st.linie(p, vorn ? const Color(0xFFC9CED4) : const Color(0xFF5E636B), 0.42);
    }
    void bolzen(Path p, Color f) {
      final r = p.getBounds();
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [ton(f, -0.45), ton(f, 0.15), ton(f, 0.6), f, ton(f, -0.55)], const [0, 0.22, 0.38, 0.62, 1]));
      st.linie(p, ton(f, -0.7).withValues(alpha: 0.7), 0.14);
    }

    bolzen(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 2.1, grenze - 6, x + 2.1, grenze), const Radius.circular(0.4))), _stahl);
    bolzen(
      Path()
        ..moveTo(x - 2.1, oben + 0.3)
        ..quadraticBezierTo(x, oben - 0.2, x + 2.1, oben + 0.3)
        ..lineTo(x + 2.1, unten - 1.8)
        ..lineTo(x + 0.7, unten)
        ..lineTo(x - 0.7, unten)
        ..lineTo(x - 2.1, unten - 1.8)
        ..close(),
      _messing,
    );
    if (s.gesetzt || s.gerastet) {
      c.drawLine(Offset(x - 2.6, _Schlossbild.fuge), Offset(x + 2.6, _Schlossbild.fuge), Paint()..strokeWidth = 0.55..color = _gold);
      st.hauch(Offset(x, _Schlossbild.fuge), s.gerastet ? 5 : 3.4, _gold.withValues(alpha: s.gerastet ? 0.75 : 0.4));
    }
    if (spiel.tippStift == i) {
      // Bis hierher muss der Messingstift: seine Oberkante an die Fuge.
      final a = 0.55 + 0.45 * math.sin(t * 5);
      c.drawLine(Offset(x - 4.2, _Schlossbild.fuge), Offset(x + 4.2, _Schlossbild.fuge), Paint()..strokeWidth = 0.5..color = _gold.withValues(alpha: a));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 3, _Schlossbild.fuge - 9, x + 3, _Schlossbild.ruhe + 1), const Radius.circular(1.4)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = _gold.withValues(alpha: a * 0.8));
    }
  }

  void _haken(Canvas c, _Schlossbild b, double t) {
    final spiel = z._spiel, s = spiel.stifte[spiel.aktiv], x = z._spitze;
    if (spiel.offen && z._lauf > 0.1) return;
    // Der Spanner liegt unten im Kanal und drückt den Zylinder herum.
    final st = Stift(c, 1);
    st.strang(Path()..moveTo(7, 38.9)..lineTo(-7, 38.9)..quadraticBezierTo(-9.4, 39, -9.6, 42)..lineTo(-10, 56), const Color(0xFF8E959E), 1.3, h: 0.6);
    final y = z.gedrueckt && !s.gesetzt ? _Schlossbild.ruhe - s.hub + 0.5 : 37.4;
    st.strang(
      Path()
        ..moveTo(-24, 44)
        ..lineTo(-6, 38.2)
        ..cubicTo(x * 0.4, 37.4, x - 7, 38.4, x - 3, 38.1)
        ..quadraticBezierTo(x - 0.6, 37.9, x, y),
      const Color(0xFFD5DAE0),
      0.95,
      h: 0.5,
    );
  }

  void _vonVorn(Canvas c, _Schlossbild b) {
    final r = b.vornR * 0.56;
    c
      ..save()
      ..translate(b.vorn.dx, b.vorn.dy)
      ..rotate(z._wende);
    final s = Stift(c, 6);
    s.metall(kreisPfad(Offset.zero, r), ton(b.metall, 0.08), h: 0.2, kante: 0.25);
    for (var i = 1; i < 7; i++) {
      c.drawCircle(Offset.zero, r * i / 7, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.1..color = Color.fromRGBO(255, 255, 255, i.isEven ? 0.14 : 0.05));
    }
    // Schlüsselloch mit dem typischen Knick im Profil.
    final loch = Path()
      ..moveTo(-r * 0.12, -r * 0.62)
      ..lineTo(r * 0.12, -r * 0.62)
      ..lineTo(r * 0.12, -r * 0.2)
      ..lineTo(r * 0.24, -r * 0.05)
      ..lineTo(r * 0.12, r * 0.14)
      ..lineTo(r * 0.12, r * 0.64)
      ..lineTo(-r * 0.12, r * 0.64)
      ..lineTo(-r * 0.12, r * 0.24)
      ..lineTo(-r * 0.24, r * 0.05)
      ..lineTo(-r * 0.12, -r * 0.12)
      ..close();
    c.drawPath(loch, Paint()..color = const Color(0xFF0B0807));
    s.linie(loch, ton(b.metall, 0.5).withValues(alpha: 0.6), 0.14);
    if (z._lauf < 0.6) {
      s.strang(Path()..moveTo(0, r * 0.52)..lineTo(r * 0.1, r * 0.95)..lineTo(r * 1.5, r * 1.25), const Color(0xFF8E959E), r * 0.09, h: 0.8);
      s.strang(Path()..moveTo(0, -r * 0.1)..lineTo(-r * 0.25, r * 0.6)..lineTo(-r * 0.9, r * 2.1), const Color(0xFFD5DAE0), r * 0.075, h: 1);
    }
    c.restore();
  }

  /// Die Tür geht auf: warmes Licht fällt durch den Spalt.
  void _licht(Canvas c) {
    final a = Curves.easeInOutCubic.transform(((z._lauf - 0.5) / 0.5).clamp(0, 1)), f = z.flaeche;
    if (a == 0) return;
    final x = f.width * (1 - 0.32 * a);
    c
      ..drawRect(Rect.fromLTRB(x, 0, f.width, f.height), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(f.width, 0), const [Color(0xFFFFE2A6), Color(0xFFE09A3A)]))
      ..drawRect(Rect.fromLTRB(x - 40 * a, 0, x, f.height), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.linear(Offset(x - 40 * a, 0), Offset(x, 0), [const Color(0x00FFC878), Color.fromRGBO(255, 200, 120, 0.4 * a)]))
      ..drawRect(Rect.fromLTRB(x - 1.6, 0, x, f.height), Paint()..color = const Color(0xFF1A100A));
  }

  @override
  bool shouldRepaint(_SchlossMaler alt) => true;
}
