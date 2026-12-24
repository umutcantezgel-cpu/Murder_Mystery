import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/klappenschrank.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'vermittlung_spiel.dart';
import 'zustand.dart';

/// Eine alte Telefonvermittlung: Wer blinkt, den hört man an, dann steckt man ihn dorthin, wo er hinwill ([VermittlungSpiel]).
class Vermittlung extends StatefulWidget {
  const Vermittlung({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Vermittlung> createState() => _VermittlungState();
}

class _VermittlungState extends HandgriffZustand<Vermittlung> {
  late final _spiel = VermittlungSpiel(widget.szene);

  /// Für Tests.
  VermittlungSpiel get spiel => _spiel;
  Schrankplan? _plan;
  ui.Image? _bild;
  Size? _groesse;
  Offset _zeiger = Offset.zero;

  /// Welche Schnur gerade in der Hand ist, und ob die Hand an der Kurbel liegt.
  int? _schnur;
  bool _kurbelt = false, _ende = false, _gehorcht = false, _kurbelGesagt = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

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
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Schrankplan(frei, _spiel.leitungen.length, _spiel.ziele.length, kurbel: _spiel.mitKurbel), d = math.min(dichte, 2.0);
    _zeiger = p.oben.first;
    _bild?.dispose();
    _bild = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Klappenschrank.schrank(c, flaeche, p, [for (final l in _spiel.leitungen) l.name], [for (final z in _spiel.ziele) z.name], kurbel: _spiel.mitKurbel);
    });
  }

  double get _luft => math.max(rand, 5 * _plan!.m);
  bool _anKurbel(Offset p) => _spiel.kurbelDran && (p - _plan!.achse).distance < _plan!.arm + _luft;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (_anKurbel(p)) {
      _kurbelt = true;
      return lebe();
    }
    final l = _plan!.bei(_plan!.oben, p, _luft);
    if (l != null && _spiel.darfZiehen(l)) _schnur = l;
    lebe();
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    if (_kurbelt && !zeigerSichtbar) {
      final a = von - _plan!.achse, b = p - _plan!.achse;
      // Quer über die Achse gerutscht ist nicht gedreht.
      if (a.distance > 1.5 * _plan!.m && b.distance > 1.5 * _plan!.m) {
        var w = b.direction - a.direction;
        if (w > math.pi) w -= math.pi * 2;
        if (w < -math.pi) w += math.pi * 2;
        if (_spiel.drehe(w)) _knarrt();
      }
    }
    lebe();
  }

  void _knarrt() {
    Haptics.selection();
    Klang.instanz.spiele('ticken', laut: 0.7);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final plan = _plan!;
    if (_kurbelt) {
      _kurbelt = false;
      if (kurz || zeigerSichtbar) _spiel.stosse();
      return lebe();
    }
    final oben = plan.bei(plan.oben, p, _luft), unten = plan.bei(plan.unten, p, _luft);
    if (_schnur case final l? when unten != null) {
      _schnur = null;
      return _stecke(l, unten);
    }
    // Daneben losgelassen fällt der Stecker zurück. Angetippt bleibt er in der Hand.
    if (gezogen && !zeigerSichtbar) _schnur = null;
    if (oben != null && (!gezogen || zeigerSichtbar)) _horche(oben);
    lebe();
  }

  @override
  void verwerfe() {
    _schnur = null;
    _kurbelt = false;
  }

  void _horche(int l) {
    final ruf = _spiel.horche(l);
    if (ruf == null) return;
    Haptics.light();
    Klang.instanz.spiele('stock', laut: 0.5, tonhoehe: 1.5);
    _gehorcht = true;
    melde(ruf);
  }

  void _stecke(int l, int z) {
    if (_spiel.stecke(l, z)) {
      Haptics.medium();
      Klang.instanz.spiele('rasten', laut: 0.8);
      zeigeEffekt(_plan!.unten[z], funkeln: true);
      final gut = _spiel.leitungen[l].gut;
      melde(gut.isEmpty ? null : gut);
    } else {
      Haptics.heavy();
      Klang.instanz.spiele('stock', laut: 0.7, tonhoehe: 0.8);
      zeigeEffekt(_plan!.unten[z]);
      melde(_spiel.ziele[z].falsch);
    }
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    final lebt = _spiel.schritt(dt, halb: _knarrt);
    if (_spiel.kurbelDran && !_kurbelGesagt) {
      _kurbelGesagt = true;
      melde(widget.szene.text('kurbel'));
    }
    if (_spiel.geschafft) _kurbelt = false;
    if (_spiel.fertig && !fertig) {
      ruheTasten();
      if (_spiel.mitKurbel) Klang.instanz.einmal('szene_freizeichen', laut: 0.6);
      setState(() {});
    }
    return lebt || _schnur != null;
  }

  void _tipp() {
    _spiel.tipps++;
    if (_spiel.kurbelDran) {
      _spiel.stosse();
      melde(L.of(context).handgriff_vermittlung_kurbel);
      return lebe();
    }
    final n = _spiel.naechstes;
    if (n == null) return;
    final l = _spiel.leitungen[n.leitung];
    _schnur = null;
    if (!l.gehoert) {
      zeigeEffekt(_plan!.oben[n.leitung], funkeln: true);
      _horche(n.leitung);
    } else if (n.ziel >= 0) {
      _stecke(n.leitung, n.ziel);
    }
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
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung:
          meldung ??
          (_spiel.geschafft
              ? null
              : _spiel.kurbelDran
              ? l.handgriff_vermittlung_kurbel
              : _gehorcht
              ? (_spiel.fehler == 0 && _spiel.leitungen.every((x) => x.ziel == null) && _spiel.leitungen.any((x) => x.gehoert && !x.versorgt) ? l.handgriff_vermittlung_stecken : null)
              : l.handgriff_vermittlung_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('vermittlung-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('vermittlung-flaeche'), cursor: _schnur != null || _kurbelt ? SystemMouseCursors.grabbing : SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _VermittlungState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value;
    c
      ..drawImageRect(z._bild!, Rect.fromLTWH(0, 0, z._bild!.width.toDouble(), z._bild!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    for (final (i, l) in spiel.leitungen.indexed) {
      // Wer noch nicht dran war, blinkt. Wer wartet oder spricht, leuchtet ruhig.
      final hell = !l.blinkt
          ? 0.0
          : l.versorgt
          ? 0.62
          : math.sin(t * 6 + i * 1.7) > -0.1
          ? 1.0
          : 0.12;
      Klappenschrank.lampe(c, p.oben[i], m, hell);
    }
    for (final (i, l) in spiel.leitungen.indexed) {
      if (l.ziel case final ziel?) {
        final k = Curves.easeOutBack.transform((l.seit / 0.35).clamp(0, 1));
        Klappenschrank.schnur(c, p.oben[i], p.unten[ziel] + Offset(0, (1 - k) * 1.4 * m), m, Klappenschrank.schnuere[i % 6], schwung: 3 * math.exp(-l.seit * 4) * math.sin(l.seit * 14));
      }
    }
    if (z._schnur case final l?) {
      final f = z._zeiger;
      // Unter dem Finger soll man den Stecker noch sehen.
      final o = z.finger && z.gezogen ? f - Offset(0, 5 * m) : f;
      final nah = p.bei(p.unten, f, z._luft);
      if (nah != null) c.drawCircle(p.unten[nah], 3.6 * m, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5 * m..color = const Color(0xCCFFE2AA));
      if ((f - p.oben[l]).distance > 4 * m) {
        Klappenschrank.schnur(c, p.oben[l], o, m, Klappenschrank.schnuere[l % 6], hoch: 1);
      } else {
        Klappenschrank.stecker(c, p.oben[l] + Offset(0, -1.4 * m), m, Klappenschrank.schnuere[l % 6], hoch: 1);
      }
    }
    if (spiel.mitKurbel) Klappenschrank.kurbel(c, p.achse, p.arm, m, spiel.gedreht, dran: spiel.kurbelDran, t: t);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar && z._schnur == null) c.drawCircle(z._zeiger, 2.4 * m, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.45 * m..color = const Color(0xCCFFE2AA));
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
