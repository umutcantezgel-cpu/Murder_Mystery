import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kleiderstange.dart';
import 'handgriff.dart';
import 'kleiderstange_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Bügel an einer Stange durchgehen, Schildchen lesen und an die Quittung stecken ([StangenSpiel]).
class Kleiderstange extends StatefulWidget {
  const Kleiderstange({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kleiderstange> createState() => _KleiderstangeState();
}

class _KleiderstangeState extends HandgriffZustand<Kleiderstange> {
  late final _spiel = StangenSpiel(widget.szene);

  /// Für Tests.
  StangenSpiel get spiel => _spiel;
  Stangenplan get plan => _plan!;

  Stangenplan? _plan;
  Stangenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _ab = Offset.zero;
  bool _begonnen = false, _schiebt = false, _zieht = false, _ende = false, _gewusst = false;

  String? get _wer => widget.szene.text('wer').isEmpty ? null : widget.szene.text('wer');

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    final p = _plan = Stangenplan(frei, flaeche, _spiel);
    _maler = Stangenmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), kopf: widget.szene.text('kopf', L.of(context).handgriff_stange_kopf), palazzo: widget.szene.text('stil') == 'palazzo');
    if (!_begonnen) _zeiger = p.haken(0) + Offset(0, 8 * p.m);
  }

  int? _zeile(Offset p) {
    final i = _plan!.zeilen.indexWhere((z) => z.contains(p));
    return i < 0 ? null : i;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final plan = _plan!, s = _spiel;
    _schiebt = _zieht = false;
    if (s.geschafft) return;
    if (plan.raum.contains(p)) {
      final unten = s.schilder.where((h) => h.boden && h.sitzt == null && h != s.offen).firstOrNull;
      if (unten != null && Rect.fromCenter(center: plan.amBoden + Offset(-4 * plan.m, 0), width: 22 * plan.m, height: 9 * plan.m).contains(p)) {
        _hoere(s.zeige(unten));
        return;
      }
      _schiebt = true;
      // Was unter dem Finger hängt. Der offene Bügel liegt vorn.
      Schildchen? nah;
      var d = double.infinity;
      for (final (i, h) in s.haengen.indexed) {
        if (h.sitzt != null) continue;
        final q = (plan.haken(s.lage[i]).dx - p.dx).abs() - (h == s.offen ? 3 * plan.m : 0);
        if (q < d) {
          d = q;
          nah = h;
        }
      }
      if (nah != null) _hoere(s.zeige(nah));
      return;
    }
    if (s.offen != null && plan.karte.inflate(plan.m).contains(p)) {
      _zieht = true;
      _ab = p;
      Haptics.selection();
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    final plan = _plan!, s = _spiel;
    if (!_schiebt) return;
    if (!plan.raum.contains(p)) {
      // Vom Bügel weg gezogen: Das Schildchen kommt gleich mit.
      if (s.offen != null) {
        _schiebt = false;
        _zieht = true;
        _ab = plan.karte.center;
      }
      return;
    }
    if (!gezogen) return;
    final n = s.haengen.length, i = ((p.dx - plan.links) / (plan.rechts - plan.links) * (n - 1)).round().clamp(0, n - 1);
    _hoere(s.zeige(s.haengen[i]));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, z = _zeile(p);
    if (s.offen != null && !s.geschafft) {
      if (_zieht && kurz) {
        Vorleser.lies(context, s.offen!.text, wer: _wer);
      } else if (z != null && (_zieht || !_schiebt)) {
        _hoere(s.stecke(z));
      }
    } else if (z != null) {
      melde(L.of(context).handgriff_stange_los);
    }
    _schiebt = _zieht = false;
    setState(() {});
  }

  @override
  void verwerfe() => _schiebt = _zieht = false;

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Stangending? was) {
    if (was == null) return;
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Stangending.zeigt:
        Haptics.selection();
        final h = s.offen!;
        if (h.boden) {
          _klinge('zettel', 0.4, 1.1);
        } else {
          _klinge('hand_buegel', 0.65, 0.94 + 0.04 * (h.nr % 4));
        }
        melde(null);
        Vorleser.lies(context, h.text, wer: _wer);
      case Stangending.steckt:
        Haptics.light();
        _gewusst = true;
        _klinge('hand_blatt', 0.45, 1.2);
        _klinge('stiftfall', 0.3, 1.5, 160);
        Klang.instanz.taste(67 + s.erledigt * 2, art: 'klavier', laut: 0.3);
      case Stangending.falsch || Stangending.voll:
        Haptics.light();
        _klinge('hand_buegel', 0.7, 0.8);
        melde(was == Stangending.voll ? l.handgriff_stange_voll : l.handgriff_stange_falsch);
      case Stangending.gefunden:
        ruheTasten();
        Haptics.medium();
        _klinge('hand_blatt', 0.5, 1.1);
        _klinge('stempel', 0.5, 1, 800);
        _klinge('erfolg', 0.35, 1, 1100);
        melde(widget.szene.text('ganz', l.handgriff_stange_ganz));
      case Stangending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final s = _spiel, l = L.of(context), was = s.tipp();
    if (was != null) {
      _hoere(was);
    } else if (s.hilfe == 1) {
      melde(s.offen?.zu == null ? l.handgriff_stange_tippbuegel : l.handgriff_stange_tippzeile);
    }
    lebe();
  }

  @override
  bool schritt(double dt) {
    final zu = _spiel.fertig;
    _spiel.schritt(dt, _hoere);
    if (zu != _spiel.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_stange_los)
        : s.offen == null
        ? (_gewusst ? '' : l.handgriff_stange_los)
        : (_gewusst ? '' : l.handgriff_stange_zieh);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_stange_auftrag),
      stand: s.geschafft ? null : '${s.erledigt} / ${s.gesamt}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Stangenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kleiderstange-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kleiderstange-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KleiderstangeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value, zieht = z._zieht && z.gedrueckt && z.gezogen;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m.leer(c);
    m.stange(c, t);
    m.gesteckt(c, ueber: zieht ? z._zeile(z._zeiger) : null, zeit: t);
    if (s.offen case final h?) {
      final auf = Curves.easeOutCubic.transform((s.seitOffen / 0.35).clamp(0.0, 1.0)), um = s.geschafft ? Curves.easeInOut.transform(((s.seitGanz - 0.45) / 0.6).clamp(0.0, 1.0)) : 0.0;
      m.karte(c, h, zug: zieht ? z._zeiger - z._ab : Offset.zero, finger: zieht ? z._zeiger : null, auf: auf, um: um, wackel: s.seitFalsch < 0.5 ? math.sin(s.seitFalsch * 40) * (1 - s.seitFalsch * 2) : 0);
    }
    if (s.hilfe == 1) {
      final h = s.offen;
      if (h?.zu case final zu?) {
        maleTippRing(c, p.zeilen[zu].center, t, r: 6 * p.m);
      } else {
        final n = s.naechstes;
        maleTippRing(c, n.boden ? p.amBoden : m.fadenAn(n) + Offset(0, 5 * p.m), t, r: 6 * p.m);
      }
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler oldDelegate) => true;
}
