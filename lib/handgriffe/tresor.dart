import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tresor_spiel.dart';
import 'zustand.dart';

/// Einen Tresor öffnen, nach Gehör oder mit der Folge aus dem Fall.
class Tresor extends StatefulWidget {
  const Tresor({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tresor> createState() => _TresorState();
}

class _TresorState extends HandgriffZustand<Tresor> {
  late final TresorSpiel _spiel = TresorSpiel(widget.szene);
  _Tresorbild? _bild;
  Offset _zeiger = Offset.zero;
  double _weg = 0, _fahrt = 0, _lauf = 0, _tasten = 0, _haelt = 0, _letzterTon = -1, _seit = 0;
  bool _begonnen = false, _notizen = false, _ende = false, _dreht = false;

  @override
  void dispose() {
    _bild?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_bild?.pixel == pixel) return;
    _bild?.dispose();
    _bild = _Tresorbild(_spiel, flaeche, frei, pixel, einheit, math.min(dichte, 2.5));
    _zeiger = _bild!.rad + Offset(0, -_bild!.r * 0.7);
  }

  @override
  bool schritt(double dt) {
    _seit += dt;
    if (_tasten != 0 && (_haelt += dt) > 0.22) {
      // Erst genau, dann schneller: gehalten nimmt das Rad Fahrt auf.
      _fahrt = math.min(24, _fahrt + dt * 14);
      _drehe(_tasten * _fahrt * dt);
    } else if (!_spiel.offen) {
      _fahrt = 5;
    }
    _spiel.takt(dt);
    if (_spiel.offen) {
      _lauf = math.min(1, _lauf + dt / 2.4);
      if (_lauf == 1 && !_ende) setState(() => _ende = true);
      return _lauf < 1;
    }
    return gedrueckt || _tasten != 0 || _seit < 0.6;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _weg = 0;
    _dreht = (p - _bild!.rad).distance < _bild!.r * 1.35;
    lebe();
  }

  @override
  void bewege(Offset p) {
    final m = _bild!.rad, alt = _zeiger - m, neu = p - m;
    _zeiger = p;
    if (!gedrueckt || !_dreht || alt.distance < 1 || neu.distance < 1) return;
    var w = neu.direction - alt.direction;
    if (w > math.pi) w -= 2 * math.pi;
    if (w < -math.pi) w += 2 * math.pi;
    _weg += w.abs();
    _drehe(w / (2 * math.pi) * _spiel.marken);
  }

  void _drehe(double um) {
    final laut = _spiel.drehe(um);
    _seit = 0;
    lebe();
    if (laut == null) return;
    if (!_begonnen) setState(() => _begonnen = true);
    if (_spiel.zuSchnell) {
      if (meldung == null) melde(L.of(context).handgriff_tresor_schnell);
    }
    if (laut == 1) {
      Haptics.heavy();
      Klang.instanz.spiele('radfall', laut: 0.9, streuung: 0);
    } else if (zeit.value - _letzterTon > 0.045 || laut > 0.45) {
      _letzterTon = zeit.value;
      if (laut > 0.45) Haptics.selection();
      laut > 0.45 ? Klang.instanz.spiele('radfall', laut: 0.35, tonhoehe: 1.35) : Klang.instanz.spiele('rad', laut: 0.15 + laut);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (kurz && _weg < 0.05 && ((p - _bild!.rad).distance < _bild!.r * 0.4 || (p - _bild!.hebel).distance < _bild!.hebelR * 1.3)) _nimm();
  }

  void _nimm() {
    if (_spiel.offen) return;
    final l = L.of(context), gut = _spiel.nimm();
    setState(() => _begonnen = true);
    if (!gut) {
      Haptics.light();
      Klang.instanz.spiele('tippen', varianten: 3, laut: 0.7, tonhoehe: 0.6);
      melde(_spiel.lauscht ? l.handgriff_tresor_nichts : l.handgriff_tresor_falsch);
      return;
    }
    zeigeEffekt(_bild!.rad - Offset(0, _bild!.r), funkeln: true);
    if (_spiel.offen) {
      Haptics.heavy();
      Klang.instanz.spiele('tresorauf', laut: 0.9);
      melde(null);
    } else {
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.4);
      melde(_spiel.lauscht ? l.handgriff_tresor_sitzt : l.handgriff_tresor_gewaehlt);
    }
    lebe();
  }

  void _tipp() {
    _spiel.tipp();
    final l = L.of(context);
    final (von, bis) = _spiel.tippFeld!;
    setState(() => _begonnen = true);
    melde(_spiel.lauscht ? l.handgriff_tipp_zahl(_spiel.zeige(von), _spiel.zeige(bis)) : l.handgriff_tipp_code('${_spiel.genommen.length + 1}', _spiel.zeige(von)));
  }

  /// Links und rechts drehen das Rad, der Zeiger wird hier nicht gebraucht.
  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    final um = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? 1.0 : (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.arrowUp ? -1.0 : 0.0);
    if (um != 0) {
      if (e is KeyDownEvent) {
        // Ein Druck ist genau eine Marke, auch schnell hintereinander.
        _tasten = um;
        _haelt = 0;
        _drehe(_spiel.stand - _spiel.stand.round() + um);
      } else if (e is KeyUpEvent && _tasten == um) {
        // Losgelassen rastet das Rad auf der nächsten Marke ein.
        _tasten = 0;
        _drehe(_spiel.stand - _spiel.stand.round());
      }
      lebe();
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) _nimm();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen');
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: l.handgriff_stand(_spiel.genommen.length, _spiel.folge.length),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.offen ? null : _tipp,
      onTaste: _taste,
      tasten: [HandgriffTaste(l.handgriff_tasten_drehen), HandgriffTaste.druck(l.handgriff_tasten_nehmen)],
      onBlaettern: (um) => _drehe(um.toDouble()),
      meldung: meldung ?? (_begonnen ? null : (_spiel.lauscht ? l.handgriff_tresor_hilfe : l.handgriff_tresor_code)),
      werkzeuge: [if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true))],
      fertig: _spiel.offen ? null : HandgriffFertig(l.handgriff_tresor_nehmen, _nimm, schluessel: const Key('tresor-nehmen')),
      auflage: _notizen
          ? HandgriffAuflage(titel: l.handgriff_notizen, zettel: notizen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _notizen = false))
          : _ende
          ? HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis))
          : null,
      szene: spielflaeche(
        flaechenKey: const Key('tresor-flaeche'),
        cursor: SystemMouseCursors.grab,
        onRad: (d) => _drehe(d > 0 ? 1 : -1),
        maler: () => _TresorMaler(this, l),
      ),
    );
  }
}

/// Tür, Rad und Innenraum als fertige Bilder.
class _Tresorbild {
  _Tresorbild(this.spiel, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    if (frei.height > frei.width) {
      r = math.min(frei.width * 0.4, frei.height * 0.24);
      hebelR = r * 0.42;
      rad = Offset(frei.center.dx, frei.top + 17 + r * 1.2);
      hebel = Offset(frei.center.dx, math.min(rad.dy + r * 1.3 + hebelR * 1.3, frei.bottom - hebelR * 1.4));
      schirm = Rect.fromLTWH(frei.left + 1, frei.top + 1, frei.width - 2, 12);
    } else {
      r = math.min(frei.height * 0.42, frei.width * 0.2);
      hebelR = r * 0.52;
      rad = Offset(frei.center.dx, frei.center.dy + 1);
      hebel = Offset(rad.dx + r * 1.45 + hebelR * 1.5, rad.dy);
      schirm = Rect.fromCenter(center: Offset((frei.left + rad.dx - r * 1.25) / 2 + 1, rad.dy), width: math.min(rad.dx - r * 1.3 - frei.left - 2, 34), height: 14);
    }
    final d = math.min(dichte, 2.0);
    tuer = rastere(pixel * d, (c) {
      c.scale(u * d);
      _tuer(c);
    });
    innen = rastere(pixel * d, (c) {
      c.scale(u * d);
      _innen(c);
    });
    scheibe = rastere(Size.square(r * 2 * u * dichte), (c) {
      c
        ..scale(u * dichte)
        ..translate(r, r);
      _scheibe(Stift(c, 5));
    });
  }

  final TresorSpiel spiel;
  final Size flaeche, pixel;
  final Rect frei;
  late final double r, hebelR;
  late final Offset rad, hebel;
  late final Rect schirm;
  late final ui.Image tuer, innen, scheibe;

  late final Color stahl = farbeAus(spiel.szene.text('farbe')) ?? const Color(0xFF45504F);
  static const messing = Color(0xFFC79A3F);

  void _tuer(Canvas c) {
    final s = Stift(c, 8), f = Offset.zero & flaeche;
    c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomRight, [ton(stahl, 0.16), stahl, ton(stahl, -0.42)], const [0, 0.45, 1]));
    // Hammerschlaglack: viele kleine weiche Dellen.
    for (var i = 0; i < 2600; i++) {
      final o = Offset(s.z.zwischen(0, f.width), s.z.zwischen(0, f.height)), w = s.z.zwischen(0.3, 0.9);
      c
        ..drawOval(Rect.fromCenter(center: o, width: w * 1.3, height: w), Paint()..color = const Color(0x0DFFFFFF))
        ..drawOval(Rect.fromCenter(center: o.translate(0.14, 0.18), width: w * 1.2, height: w * 0.9), Paint()..color = const Color(0x12000000));
    }
    // Eingelassenes Feld mit Zierlinie und Nieten.
    final feld = RRect.fromRectAndRadius(f.deflate(5.5), const Radius.circular(3));
    for (final (weg, farbe, breite) in [(const Offset(0.5, 0.5), const Color(0x40FFFFFF), 0.5), (Offset.zero, const Color(0xB3000000), 0.8)]) {
      c.drawRRect(feld.shift(weg), Paint()..style = PaintingStyle.stroke..strokeWidth = breite..color = farbe);
    }
    c.drawRRect(feld.deflate(1.6), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35..color = messing.withValues(alpha: 0.75));
    for (var i = 0; i < 9; i++) {
      for (final o in [Offset(f.width * (i + 0.5) / 9, 2.7), Offset(f.width * (i + 0.5) / 9, f.height - 2.7), Offset(2.7, f.height * (i + 0.5) / 9), Offset(f.width - 2.7, f.height * (i + 0.5) / 9)]) {
        s.metall(kreisPfad(o, 0.95), ton(stahl, 0.18), h: 0.35);
      }
    }
    // Lagerring des Rads und Sockel des Griffs.
    s.schatten(kreisPfad(rad, r * 1.2), h: 1.6, staerke: 0.7);
    s.metall(kreisPfad(rad, r * 1.2), const Color(0xFF8C9298), h: 0, kante: 0.3);
    s.kreis(rad, r * 1.07, const Color(0xFF15171A));
    s.metall(kreisPfad(hebel, hebelR * 0.62), messing, h: 0.9, kante: 0.2);
    // Der Pfeil steht fest über dem Rad.
    final o = rad - Offset(0, r * 1.06);
    s.koerper(vieleck([o + const Offset(-1.3, -2.2), o + const Offset(1.3, -2.2), o + const Offset(0, 1.2)]), const Color(0xFFC8372D), h: 0.3);
    // Hörrohr: Die Glocke liegt neben dem Rad an der Tür.
    if (spiel.lauscht) {
      final g = frei.height > frei.width ? Offset(frei.left + 6, hebel.dy + 3) : rad + Offset.fromDirection(2.35, r * 1.62);
      s.strang(Path()..moveTo(g.dx, g.dy)..cubicTo(g.dx - 9, g.dy + 3, g.dx - 5, g.dy + 26, g.dx - 24, g.dy + 34), const Color(0xFF2A2320), 1.3, h: 0.9);
      s.metall(kreisPfad(g, 3.6), const Color(0xFFB9BEC4), h: 1);
      s.kreis(g, 2.6, const Color(0xFF2B2C30));
      s.kreis(g + const Offset(-0.4, -0.5), 1.6, const Color(0xFF45474E));
    }
    // Rand im Schatten, Lichtfleck auf dem Rad.
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(rad, f.longestSide * 0.72, const [Color(0x00000000), Color(0x26000000), Color(0xC4000000)], const [0, 0.42, 1]));
  }

  void _scheibe(Stift s) {
    final c = s.c, n = spiel.marken;
    s.metall(kreisPfad(Offset.zero, r), const Color(0xFF3A3D42), h: 0, kante: 0.2);
    // Geriffelter Rand.
    for (var i = 0; i < 120; i++) {
      final d = Offset.fromDirection(i / 120 * 2 * math.pi);
      s.strich(d * r * 0.95, d * r * 0.995, i.isEven ? const Color(0x66FFFFFF) : const Color(0x99000000), 0.26);
    }
    s.kreis(Offset.zero, r * 0.94, const Color(0xFF101114));
    c.drawCircle(Offset.zero, r * 0.94, Paint()..shader = ui.Gradient.sweep(Offset.zero, const [Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x1CFFFFFF), Color(0x00FFFFFF), Color(0x22FFFFFF)], const [0, 0.25, 0.5, 0.75, 1]));
    const weiss = Color(0xFFF2EDE0);
    final gross = spiel.zeichen != null ? 1 : (n > 60 ? 10 : 5);
    for (var i = 0; i < n; i++) {
      final w = -math.pi / 2 + i / n * 2 * math.pi, d = Offset.fromDirection(w), lang = i % gross == 0;
      s.strich(d * r * 0.92, d * r * (lang ? 0.82 : (i % 5 == 0 ? 0.855 : 0.88)), weiss, lang ? 0.34 : 0.17);
      if (!lang) continue;
      final t = TextPainter(
        text: TextSpan(text: spiel.zeige(i), style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, fontWeight: FontWeight.w700, color: weiss)),
        textDirection: TextDirection.ltr,
      )..layout();
      final k = r * (spiel.zeichen != null ? 0.12 : 0.135) / 30;
      c
        ..save()
        ..rotate(w + math.pi / 2)
        ..translate(0, -r * 0.72)
        ..scale(k);
      t.paint(c, Offset(-t.width / 2, -t.height / 2));
      c.restore();
      t.dispose();
    }
    // Der Knauf mit Griffrillen.
    s.schatten(kreisPfad(Offset.zero, r * 0.44), h: 1.2, staerke: 0.8);
    s.metall(kreisPfad(Offset.zero, r * 0.44), const Color(0xFFA9AEB4), h: 0, kante: 0.25);
    for (var i = 0; i < 48; i++) {
      final d = Offset.fromDirection(i / 48 * 2 * math.pi);
      s.strich(d * r * 0.36, d * r * 0.43, i.isEven ? const Color(0x8CFFFFFF) : const Color(0x8C000000), 0.3);
    }
    s.metall(kreisPfad(Offset.zero, r * 0.33), const Color(0xFFBFC4C9), h: 0.3);
    s.strich(Offset(0, -r * 0.3), Offset(0, -r * 0.2), const Color(0xFFC8372D), 0.6);
  }

  void _innen(Canvas c) {
    final f = Offset.zero & flaeche;
    Untergrund(c, flaeche, 21, farbe: farbeAus(spiel.szene.text('innenfarbe'))).male('samt');
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(frei.center - Offset(0, frei.height * 0.1), f.longestSide * 0.6, const [Color(0x66FFCB7A), Color(0x14FFB050), Color(0xB8000000)], const [0, 0.45, 1]));
    for (final (i, d) in spiel.szene.liste('inhalt').indexed) {
      final ding = fundstuecke[d.text('was')];
      if (ding == null) continue;
      c
        ..save()
        ..translate(frei.left + frei.width * d.zahl('x', 50) / 100, frei.top + frei.height * d.zahl('y', 50) / 100)
        ..rotate(d.zahl('dreh') * math.pi / 180)
        ..scale(d.zahl('gross', 1) * 1.6);
      ding.male(Stift(c, 40 + i, farbe: farbeAus(d.text('farbe'))));
      c.restore();
    }
  }

  void dispose() {
    tuer.dispose();
    innen.dispose();
    scheibe.dispose();
  }
}

class _TresorMaler extends CustomPainter {
  _TresorMaler(this.z, this.l) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TresorState z;
  final L l;

  static const _gold = Color(0xFFFFC95E), _kreide = Color(0xFFF3EAD6);

  static void _bild(Canvas c, ui.Image b, Rect r) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  static void _text(Canvas c, String t, Offset mitte, double hoehe, Color farbe, {String schrift = MSchriftFamilie.ui, FontWeight dick = FontWeight.w700}) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: 30, fontWeight: dick, color: farbe)), textDirection: TextDirection.ltr)..layout();
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..scale(hoehe / 30);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  @override
  void paint(Canvas c, Size size) {
    final b = z._bild!, u = z.einheit, f = Offset.zero & z.flaeche;
    final auf = Curves.easeInOutCubic.transform(((z._lauf - 0.31) / 0.69).clamp(0, 1));
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(u);
    if (auf > 0) _bild(c, b.innen, f);
    c.save();
    if (auf > 0) {
      // Die Tür schwingt nach links auf und wird dabei schmal.
      c.transform((Matrix4.identity()..setEntry(3, 2, 0.006)..rotateY(-auf * 1.42)).storage);
    }
    if (auf < 1) {
      _bild(c, b.tuer, f);
      _rad(c, b);
      _hebel(c, b);
      if (auf == 0 && !z._spiel.offen) {
        _anzeige(c, b);
        _richtung(c, b);
      }
      if (auf > 0) c.drawRect(f, Paint()..color = Color.fromRGBO(0, 0, 0, 0.5 * auf));
    }
    c.restore();
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  void _rad(Canvas c, _Tresorbild b) {
    final s = z._spiel;
    c
      ..save()
      ..translate(b.rad.dx, b.rad.dy)
      ..save()
      ..rotate(-s.stand / s.marken * 2 * math.pi);
    if (s.tippFeld case (final von, final bis)) {
      _bild(c, b.scheibe, Rect.fromCircle(center: Offset.zero, radius: b.r));
      final a = -math.pi / 2 + (von - 0.5) / s.marken * 2 * math.pi, w = (((bis - von) % s.marken) + 1) / s.marken * 2 * math.pi;
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: b.r * 0.875), a, w, false, Paint()..style = PaintingStyle.stroke..strokeWidth = b.r * 0.12..color = _gold.withValues(alpha: 0.4));
    } else {
      _bild(c, b.scheibe, Rect.fromCircle(center: Offset.zero, radius: b.r));
    }
    c
      ..restore()
      // Der Glanz dreht sich nicht mit.
      ..drawCircle(Offset.zero, b.r, Paint()..shader = ui.Gradient.linear(Offset(-b.r, -b.r), Offset(b.r, b.r), const [Color(0x2EFFFFFF), Color(0x00FFFFFF), Color(0x40000000)], const [0, 0.45, 1]))
      ..restore();
  }

  void _hebel(Canvas c, _Tresorbild b) {
    final w = Curves.easeInOutCubic.transform((z._lauf / 0.29).clamp(0, 1)) * 2.1;
    c
      ..save()
      ..translate(b.hebel.dx, b.hebel.dy)
      ..rotate(w);
    final s = Stift(c, 2);
    for (var i = 0; i < 3; i++) {
      c
        ..save()
        ..rotate(i * 2 * math.pi / 3);
      s.metall(eckPfad(Offset(0, -b.hebelR * 0.55), b.hebelR * 0.2, b.hebelR * 0.9, b.hebelR * 0.1), const Color(0xFFB9BEC4), h: 0.9);
      s.metall(kreisPfad(Offset(0, -b.hebelR), b.hebelR * 0.2), _Tresorbild.messing, h: 1);
      c.restore();
    }
    s.metall(kreisPfad(Offset.zero, b.hebelR * 0.34), const Color(0xFFC9CED4), h: 0.8);
    c.restore();
  }

  /// Papierstreifen mit den Ausschlägen, darunter die Zahlen, die schon sitzen.
  void _anzeige(Canvas c, _Tresorbild b) {
    final s = z._spiel, r = b.schirm;
    final zahlen = s.lauscht ? Rect.fromLTRB(r.left, r.bottom - r.height * 0.42, r.right, r.bottom) : r;
    if (s.lauscht) {
      final band = Rect.fromLTRB(r.left, r.top, r.right, r.bottom - r.height * 0.46);
      c
        ..drawRRect(RRect.fromRectAndRadius(band, const Radius.circular(0.9)), Paint()..color = const Color(0xE60B0D12))
        ..drawRRect(RRect.fromRectAndRadius(band, const Radius.circular(0.9)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.2..color = _gold.withValues(alpha: 0.5));
      final n = s.ausschlag.length, dx = (band.width - 2) / n, y = band.bottom - 0.8, h = band.height - 1.7;
      final p = Path()..moveTo(band.left + 1, y);
      for (var i = 0; i < n; i++) {
        final x = band.left + 1 + dx * i, a = s.ausschlag[i];
        p
          ..lineTo(x + dx * 0.35, y)
          ..lineTo(x + dx * 0.5, y - h * a)
          ..lineTo(x + dx * 0.65, y);
        if (a > 0.9) c.drawCircle(Offset(x + dx * 0.5, y - h * a), 1.4, Paint()..color = _gold.withValues(alpha: 0.45)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
      }
      c.drawPath(p..lineTo(band.right - 1, y), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.28..strokeJoin = StrokeJoin.round..color = _gold);
    }
    final n = s.folge.length, breite = math.min(zahlen.width / n, 9.0), h = math.min(zahlen.height * 0.92, 5.6);
    for (var i = 0; i < n; i++) {
      final m = Offset(zahlen.center.dx + (i - (n - 1) / 2) * breite, zahlen.center.dy), feld = RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: breite * 0.86, height: h), const Radius.circular(0.7));
      final da = i < s.genommen.length, dran = i == s.genommen.length;
      c
        ..drawRRect(feld, Paint()..color = da ? const Color(0xFF3A2A10) : const Color(0xE60B0D12))
        ..drawRRect(feld, Paint()..style = PaintingStyle.stroke..strokeWidth = dran ? 0.36 : 0.18..color = (da || dran ? _gold : _kreide).withValues(alpha: da || dran ? 1 : 0.35));
      if (da || dran) _text(c, s.zeige(da ? s.genommen[i] : s.marke), m, h * 0.62, da ? _gold : _kreide.withValues(alpha: 0.75));
    }
  }

  /// Bogenpfeil: so herum wird jetzt gedreht.
  void _richtung(Canvas c, _Tresorbild b) {
    final s = z._spiel, rechts = s.nachRechts, q = b.r * 1.135, a = 0.55 + 0.35 * math.sin(z.zeit.value * 3);
    final von = -math.pi / 2 + (rechts ? 0.22 : -0.22), w = rechts ? 0.72 : -0.72, stift = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..strokeCap = StrokeCap.round..color = _gold.withValues(alpha: a);
    c.drawArc(Rect.fromCircle(center: b.rad, radius: q), von, w, false, stift);
    final e = b.rad + Offset.fromDirection(von + w, q), d = Offset.fromDirection(von + w + (rechts ? math.pi / 2 : -math.pi / 2));
    final n = Offset(-d.dy, d.dx);
    c.drawPath(vieleck([e + d * 1.8, e + n * 1.2, e - n * 1.2]), Paint()..color = _gold.withValues(alpha: a));
  }

  @override
  bool shouldRepaint(_TresorMaler alt) => true;
}
