import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/telefon.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'waehlscheibe_spiel.dart';
import 'zustand.dart';

/// Ein Zettel mit einer Nummer, die jemand umständlich aufgeschrieben hat, und ein Telefon mit Wählscheibe ([WaehlscheibeSpiel]).
class Waehlscheibe extends StatefulWidget {
  const Waehlscheibe({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Waehlscheibe> createState() => _WaehlState();
}

class _WaehlState extends HandgriffZustand<Waehlscheibe> {
  late final _spiel = WaehlscheibeSpiel(widget.szene);

  /// Für Tests.
  WaehlscheibeSpiel get spiel => _spiel;
  Telefonplan? _plan;
  ui.Image? _bild, _scheibe;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  @override
  void dispose() {
    _bild?.dispose();
    _scheibe?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Telefonplan(frei), d = math.min(dichte, 2.0);
    _zeiger = p.loch(1);
    _bild?.dispose();
    _scheibe?.dispose();
    _bild = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Telefon.apparat(c, flaeche, p, farbe: widget.szene.text('farbe', 'grau'), zettel: widget.szene.worte('zettel'), stellen: _spiel.nummer.length, herz: widget.szene.ganz('herz'));
    });
    final r = p.radius * einheit * d;
    _scheibe = rastere(Size.square(r * 2 + 2), (c) {
      c.translate(r + 1, r + 1);
      Telefon.scheibe(c, r);
    });
  }

  void _los() => _begonnen ? null : setState(() => _begonnen = true);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    final z = _plan!.bei(p, math.max(rand * 0.8, 3.6 * _plan!.m));
    if (z != null && !zeigerSichtbar) {
      _spiel.fass(z);
      lebe();
    }
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    if (_spiel.ziffer != null && gedrueckt && !zeigerSichtbar) {
      final a = von - _plan!.mitte, b = p - _plan!.mitte;
      if (a.distance > 2.5 * _plan!.m && b.distance > 2.5 * _plan!.m) {
        var w = b.direction - a.direction;
        if (w > math.pi) w -= math.pi * 2;
        if (w < -math.pi) w += math.pi * 2;
        if (_spiel.drehe(w)) _schlaegtAn();
      }
    }
    lebe();
  }

  void _schlaegtAn() {
    Haptics.medium();
    Klang.instanz.spiele('rasten', laut: 0.5, tonhoehe: 1.3);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_plan!.gabel.inflate(rand * 0.3).contains(p) && kurz) return _auflegen();
    final z = kurz || zeigerSichtbar ? _plan!.bei(p, math.max(rand * 0.8, 3.6 * _plan!.m)) : null;
    if (z != null) {
      _spiel.lasse();
      _waehle(z);
    } else {
      final war = _spiel.dreh > 0.3;
      if (!_spiel.lasse() && war) {
        melde(L.of(context).handgriff_waehlen_anschlag);
      } else if (_spiel.dreh > 0) {
        _los();
      }
    }
    lebe();
  }

  @override
  void verwerfe() => _spiel.lasse();

  void _auflegen() {
    if (_spiel.gewaehlt.isEmpty) return;
    Haptics.light();
    Klang.instanz.spiele('schalter', laut: 0.5);
    _spiel.lege();
    lebe();
  }

  void _waehle(int z) {
    _los();
    _spiel.waehle(z);
    lebe();
  }

  @override
  bool taste(KeyEvent e) {
    if (e.logicalKey == LogicalKeyboardKey.backspace) {
      if (e is KeyDownEvent) _auflegen();
      return true;
    }
    final z = int.tryParse(e.character ?? '');
    if (z == null || e is! KeyDownEvent) return false;
    _waehle(z);
    return true;
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    for (final was in _spiel.schrittWeiter(dt)) {
      switch (was) {
        case Waehlereignis.anschlag:
          _schlaegtAn();
        case Waehlereignis.klick:
          Klang.instanz.spiele('ticken', laut: 0.35, tonhoehe: 1.5, spuerbar: false);
        case Waehlereignis.ziffer:
          Haptics.selection();
        case Waehlereignis.falsch:
          Haptics.heavy();
          Klang.instanz.spiele('schalter', laut: 0.6, tonhoehe: 0.8);
          final f = _spiel.falsch;
          melde(f.isEmpty ? L.of(context).handgriff_waehlen_falsch : f[(_spiel.daneben - 1) % f.length]);
        case Waehlereignis.verbunden:
          ruheTasten();
          Klang.instanz.einmal('szene_freizeichen', laut: 0.6);
          melde(null);
      }
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return _spiel.lebt;
  }

  void _tipp() {
    _los();
    _spiel.tipp();
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.verbunden ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_waehlen_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('waehlscheibe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: Semantics(
        label: widget.szene.worte('zettel').join('\n'),
        child: spielflaeche(flaechenKey: const Key('waehlscheibe-flaeche'), cursor: _spiel.ziffer != null ? SystemMouseCursors.grabbing : SystemMouseCursors.grab, maler: () => _Maler(this)),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _WaehlState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value, s = z._scheibe!, glatt = Paint()..filterQuality = FilterQuality.medium;
    c
      ..drawImageRect(z._bild!, Rect.fromLTWH(0, 0, z._bild!.width.toDouble(), z._bild!.height.toDouble()), Offset.zero & size, glatt)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    for (var i = 0; i < spiel.gewaehlt.length; i++) {
      Telefon.eingetragen(c, p.kasten(i, spiel.nummer.length), spiel.gewaehlt[i], m);
    }
    c
      ..save()
      ..translate(p.mitte.dx, p.mitte.dy)
      ..rotate(spiel.dreh)
      ..drawImageRect(s, Rect.fromLTWH(0, 0, s.width.toDouble(), s.height.toDouble()), Rect.fromCircle(center: Offset.zero, radius: p.radius), glatt)
      ..restore();
    if (spiel.ziffer case final n?) {
      c.drawCircle(p.loch(n, spiel.dreh), p.lochradius, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6 * m..color = const Color(0xFFD9682B));
    }
    Telefon.anschlag(c, p);
    if (!z._begonnen && spiel.ziffer == null) {
      // Ein Pfeil, wohin man dreht.
      final k = 0.5 + 0.5 * math.sin(t * 4), f = Color.fromRGBO(217, 104, 43, 0.55 + 0.4 * k), r = p.radius + 3.4 * m;
      c.drawArc(Rect.fromCircle(center: p.mitte, radius: r), -1.5, 1.4, false, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 0.8 * m..color = f);
      final e = Offset.fromDirection(-0.1), q = Offset(-e.dy, e.dx), o = p.mitte + e * r;
      final spitze = o + q * 2.6 * m, a = o + e * 1.5 * m, b = o - e * 1.5 * m;
      c.drawPath(Path()..addPolygon([spitze, a, b], true), Paint()..color = f);
    }
    if (z.zeigerSichtbar) c.drawCircle(z._zeiger, 2.9 * m, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.55 * m..color = const Color(0xFFD9682B));
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
