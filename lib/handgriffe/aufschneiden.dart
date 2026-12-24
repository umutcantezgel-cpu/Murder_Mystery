import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'aufschneiden_spiel.dart';
import 'bild/schnittgut.dart';
import 'bild/stift.dart' show rastere;
import 'bild/untergrund.dart';
import 'brief_satz.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Die Schere mit dem Kranich an einer Kante entlangführen ([AufschneidenSpiel]), bis ein Brief oder ein Buch aufgeht.
class Aufschneiden extends StatefulWidget {
  const Aufschneiden({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Aufschneiden> createState() => _AufschneidenState();
}

class _AufschneidenState extends HandgriffZustand<Aufschneiden> {
  late final _spiel = AufschneidenSpiel(widget.szene);

  /// Was in Handschrift vorn auf dem Umschlag steht.
  late final BriefSatz? _satz = widget.szene.text('text').isEmpty ? null : BriefSatz({'schrift': 'hand', 'tinte': '3a4a6a', ...widget.szene}, const Rect.fromLTRB(-25, -12, 13, 12));
  ui.Image? _tisch;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _mitte = Offset.zero, _griff = Offset.zero;
  double _mass = 1, _klapp = 0, _bis = 0;
  bool _haelt = false, _begonnen = false, _ende = false, _aufgegangen = false;

  /// Zuerst liegt die Schere neben dem Ding. Man nimmt sie und setzt sie an, erst dann schneidet sie.
  bool _angesetzt = false;
  late Offset _liegt = _ruhe;

  Offset get _ruhe => _spiel.was == Schnittgut.folie ? const Offset(12, 34) : const Offset(12, 27);

  void _setzeAn() {
    if (_angesetzt) return;
    _angesetzt = true;
    Haptics.medium();
    Klang.instanz.spiele('regung_schere', laut: 0.3, spuerbar: false);
  }

  @override
  void dispose() {
    _tisch?.dispose();
    _satz?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => _haelt ? 13 : 46;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    final p = Schnittbild.platz(_spiel.was);
    _mass = math.min(frei.width / p.width, frei.height / p.height);
    _mitte = frei.center - p.center * _mass;
    if (_zeiger == Offset.zero) _zeiger = _nachFlaeche(_liegt - const Offset(8, 0));
    if (_groesse == pixel) return;
    _groesse = pixel;
    _tisch?.dispose();
    final d = math.min(dichte, 2.0);
    _tisch = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Untergrund(c, flaeche, 23, farbe: _farbe(widget.szene.text('grundfarbe'))).male(widget.szene.text('grund', 'dielen'));
      Schnittbild.tisch(c, flaeche, frei, _mitte);
    });
  }

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;

  Offset _nachDing(Offset p) => (p - _mitte) / _mass;
  Offset _nachFlaeche(Offset p) => p * _mass + _mitte;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (_spiel.durch) return;
    // Anfassen kann man sie an der Spitze oder am Griff, oder man tippt gleich dorthin, wo es losgeht.
    if (!_angesetzt && (p - _nachFlaeche(_spiel.ort)).distance < math.max(rand, 8 * _mass)) _setzeAn();
    final o = _nachFlaeche(_angesetzt ? _spiel.ort : _liegt), hinten = o - Offset.fromDirection(_angesetzt ? _spiel.richtung : 0.12, 14 * _mass);
    final luft = math.max(rand, 9 * _mass);
    if ((p - o).distance > luft && (p - hinten).distance > luft * 1.3) return melde(L.of(context).handgriff_schere_hilfe);
    _haelt = true;
    _griff = o - p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!_haelt) return _spiel.beruehre();
    if (!_angesetzt) {
      _liegt = _nachDing(p + _griff);
      if ((_liegt - _spiel.ort).distance < 5) _setzeAn();
      return _spiel.beruehre();
    }
    final l = L.of(context);
    switch (_spiel.fuehre(_nachDing(p + _griff))) {
      case Schnitthindernis.zuSchnell:
        Klang.instanz.spiele('ruettel', laut: 0.4);
        Haptics.heavy();
        melde(l.handgriff_schere_schnell);
      case Schnitthindernis.daneben:
        Haptics.medium();
        melde(l.handgriff_schere_daneben);
      case null:
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) => verwerfe();

  @override
  void verwerfe() {
    _haelt = false;
    _spiel.halte();
  }

  @override
  bool schritt(double dt) {
    final war = _spiel.geschnitten, fertig = _spiel.fertig;
    final lebt = _spiel.schritt(dt);
    // Die Klingen gehen auf und zu, solange sie vorankommen.
    if (_spiel.geschnitten > war) {
      _klapp += dt * 7;
      if (_spiel.geschnitten > _bis) {
        _bis = _spiel.geschnitten + 6.5;
        Klang.instanz.spiele(_spiel.was == Schnittgut.folie ? 'folie' : 'regung_schere', laut: 0.42, tonhoehe: 0.96, streuung: 0.07, spuerbar: false);
        Haptics.selection();
      }
    }
    if (_spiel.durch && !_aufgegangen) {
      _aufgegangen = true;
      _haelt = false;
      ruheTasten();
      Haptics.medium();
      Klang.instanz.spiele('blatt', laut: 0.7);
      melde(null);
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return lebt;
  }

  void _tipp() {
    if (_spiel.durch) return;
    if (!_begonnen) setState(() => _begonnen = true);
    _setzeAn();
    _spiel.tipp();
    melde(L.of(context).handgriff_schere_tipp);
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
      onTipp: _spiel.durch ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_schere_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('aufschneiden-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: Semantics(
        label: _satz == null ? null : widget.szene.text('text'),
        child: spielflaeche(
          flaechenKey: const Key('aufschneiden-flaeche'),
          cursor: _spiel.durch ? SystemMouseCursors.basic : (_haelt ? SystemMouseCursors.grabbing : SystemMouseCursors.grab),
          maler: () => _Maler(this, tasten: zeigerSichtbar),
        ),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.tasten}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _AufschneidenState z;
  final bool tasten;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, auf = spiel.offen;
    c
      ..drawImageRect(z._tisch!, Rect.fromLTWH(0, 0, z._tisch!.width.toDouble(), z._tisch!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..save()
      ..translate(z._mitte.dx, z._mitte.dy)
      ..scale(z._mass);
    Schnittbild.unten(c, spiel.was, auf);
    Schnittbild.oben(c, spiel, auf);
    z._satz?.male(c);
    if (!spiel.durch) Schnittbild.linie(c, spiel, z.zeit.value);
    // Die Schere liegt am Ende neben dem Ding und tut nichts mehr.
    final weg = Curves.easeInOut.transform((auf * 1.4).clamp(0, 1)), o = spiel.ort, ziel = z._ruhe, liegt = !z._angesetzt;
    c
      ..save()
      ..translate(liegt ? z._liegt.dx : ui.lerpDouble(o.dx, ziel.dx, weg)!, liegt ? z._liegt.dy : ui.lerpDouble(o.dy, ziel.dy, weg)!)
      ..rotate(liegt ? 0.12 : ui.lerpDouble(spiel.richtung, 0.12, weg)!);
    Schnittbild.schere(c, spiel.durch || liegt && !z._haelt ? 0 : 0.35 + 0.35 * math.cos(z._klapp));
    c
      ..restore()
      ..restore();
    maleEffekte(c, z.effekte, z.zeit.value);
    if (tasten && !spiel.durch) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
