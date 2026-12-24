import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/taschenuhr.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'taschenuhr_spiel.dart';
import 'zustand.dart';

/// Eine alte Taschenuhr öffnen: ziehen, heben, drehen, schrauben, herausnehmen ([TaschenuhrSpiel]).
class UhrOeffnen extends StatefulWidget {
  const UhrOeffnen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<UhrOeffnen> createState() => _UhrOeffnenState();
}

class _UhrOeffnenState extends HandgriffZustand<UhrOeffnen> {
  late final _spiel = TaschenuhrSpiel(widget.szene);

  /// Für Tests.
  TaschenuhrSpiel get spiel => _spiel;
  Uhrplan get plan => _plan;
  late final _schritte = {for (final s in widget.szene.liste('schritte')) s.text('id'): s};
  late final _frueh = switch (widget.szene['zufrueh']) {final Map<String, Object?> m => m, _ => const <String, Object?>{}};
  late Uhrplan _plan;
  ui.Image? _tisch;
  final _blaetter = <String, ui.Image>{};
  Size? _groesse;
  double _dichte = 1, _winkel = 0, _um = 0, _naechstesTicken = 0;
  bool _begonnen = false, _ende = false, _getragen = false;
  Offset _maus = Offset.zero, _letzte = Offset.zero, _tragen = Offset.zero;
  (Uhrschritt, int)? _griff;
  final _schraubeUm = [-1.0, -1.0, -1.0];
  double _werkUm = -1, _deckelUm = -1;

  @override
  void dispose() {
    _raeumeAuf();
    _spiel.dispose();
    super.dispose();
  }

  void _raeumeAuf() {
    _tisch?.dispose();
    for (final b in _blaetter.values) {
      b.dispose();
    }
    _blaetter.clear();
  }

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Uhrplan(frei, flaeche);
    _maus = _plan.uhr;
    _dichte = math.min(dichte, 2);
    _raeumeAuf();
    _tisch = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Uhrbild.tisch(c, flaeche, _plan);
    });
  }

  ui.Image _blatt(String name, Rect r, void Function(Canvas c) male) => _blaetter[name] ??= () {
    final s = _plan.m * einheit * _dichte * 1.1;
    return rastere(r.size * s, (c) {
      c
        ..scale(s)
        ..translate(-r.left, -r.top);
      male(c);
    });
  }();

  /// Was unter dem Finger liegt.
  (Uhrschritt, int)? _bei(Offset p) {
    final m = _plan.m, luft = math.max(3.6 * m, rand * 0.8);
    if (_spiel.gehoben) return null;
    if (_spiel.krone < 1 && (p - _plan.krone).distance < math.max(5 * m, rand)) return (Uhrschritt.krone, 0);
    final d = (p - _plan.uhr).distance;
    if (d > 21 * m) return null;
    if (_spiel.deckel < 1) return (Uhrschritt.deckel, 0);
    for (var i = 0; i < 3; i++) {
      if (_spiel.schrauben[i] < 1 && (p - _plan.schraube(i)).distance < luft) return (Uhrschritt.schrauben, i);
    }
    if (_spiel.feder > 0 && (p - _plan.sperrrad).distance < 8 * m) return (Uhrschritt.feder, 0);
    return (Uhrschritt.werk, 0);
  }

  void _beginne() {
    if (_begonnen) return;
    setState(() => _begonnen = true);
    final t = widget.szene.text('anfang');
    if (t.isNotEmpty) melde(t);
  }

  @override
  void druecke(Offset p) {
    _maus = _letzte = p;
    final erstes = !_begonnen;
    _beginne();
    lebe();
    _griff = _bei(p);
    _um = zeit.value;
    if (_griff case (final was, final i)) {
      _winkel = (p - _achse(was, i)).direction;
      switch (was) {
        case Uhrschritt.deckel:
          _melde(_spiel.hebeDeckel(0, neu: !erstes), was);
        case Uhrschritt.schrauben:
          _melde(_spiel.dreheSchraube(i, 0, neu: true), was);
        case Uhrschritt.werk:
          final e = _spiel.fasseWerk();
          _getragen = e == Uhrereignis.nichts;
          _tragen = Offset.zero;
          _melde(e, was);
        case Uhrschritt.krone || Uhrschritt.feder:
      }
    }
  }

  Offset _achse(Uhrschritt was, int i) => was == Uhrschritt.schrauben ? _plan.schraube(i) : _plan.sperrrad;

  @override
  void bewege(Offset p) {
    _maus = p;
    if (!gedrueckt) return;
    final d = p - _letzte, m = _plan.m, dt = math.max(zeit.value - _um, 1 / 60);
    _letzte = p;
    if (_griff case (final was, final i)) {
      switch (was) {
        case Uhrschritt.krone:
          _melde(_spiel.zieheKrone(-d.dy / (6 * m)), was);
        case Uhrschritt.deckel:
          // Egal wohin man ihn hebelt, Hauptsache weg von der Kerbe.
          _melde(_spiel.hebeDeckel(d.distance / (14 * m)), was);
        case Uhrschritt.feder || Uhrschritt.schrauben:
          final w = (p - _achse(was, i)).direction;
          var dw = w - _winkel;
          if (dw > math.pi) dw -= 2 * math.pi;
          if (dw < -math.pi) dw += 2 * math.pi;
          _winkel = w;
          // Lösen heißt: gegen den Uhrzeiger.
          _melde(was == Uhrschritt.feder ? _spiel.dreheFeder(-dw, dt) : _spiel.dreheSchraube(i, -dw), was, i);
        case Uhrschritt.werk:
          if (_getragen) _tragen += d;
      }
    }
    _um = zeit.value;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final g = _griff;
    _griff = null;
    if (g == null || _spiel.gehoben) return;
    final (was, i) = g;
    if (was == Uhrschritt.werk) {
      final ort = _plan.uhr + _tragen;
      if (_getragen && (kurz || _plan.tuch.inflate(5 * _plan.m).contains(ort) || _plan.tuch.contains(p))) {
        _werkUm = zeit.value;
        _melde(_spiel.legeWerk(), was);
      } else {
        _tragen = Offset.zero;
      }
      _getragen = false;
      return;
    }
    if (!kurz) return;
    // Wer nur tippt, kommt auch voran, ein Stück nach dem anderen.
    _melde(switch (was) {
      Uhrschritt.krone => _spiel.zieheKrone(0.5),
      Uhrschritt.deckel => _spiel.hebeDeckel(0.4),
      Uhrschritt.feder => _spiel.dreheFeder(3.05 * TaschenuhrSpiel.zahn, 0.2),
      Uhrschritt.schrauben => _spiel.dreheSchraube(i, 2.8),
      Uhrschritt.werk => Uhrereignis.nichts,
    }, was, i);
  }

  void _melde(Uhrereignis e, Uhrschritt was, [int i = 0]) {
    switch (e) {
      case Uhrereignis.nichts:
      case Uhrereignis.klick:
        Haptics.light();
        Klang.instanz.spiele('rasten', laut: 0.45);
      case Uhrereignis.schraube:
        _schraubeUm[i] = zeit.value;
        Haptics.light();
        Klang.instanz.spiele('hand_schraube', laut: 0.6);
      case Uhrereignis.zufrueh:
        Haptics.medium();
        zeigeEffekt(_maus);
        melde(_frueh.text(was.name).isEmpty ? L.of(context).handgriff_taschenuhr_zufrueh : _frueh.text(was.name));
      case Uhrereignis.zuschnell:
        Haptics.heavy();
        Klang.instanz.spiele('ruettel', laut: 0.6);
        melde(_frueh.text('eile').isEmpty ? L.of(context).handgriff_taschenuhr_eile : _frueh.text('eile'));
      case Uhrereignis.geschafft:
        Haptics.medium();
        if (was == Uhrschritt.schrauben) _schraubeUm[i] = zeit.value;
        if (was == Uhrschritt.deckel) _deckelUm = zeit.value;
        Klang.instanz.spiele(switch (was) {
          Uhrschritt.krone => 'hand_krone',
          Uhrschritt.deckel => 'hand_uhrdeckel',
          Uhrschritt.feder => 'hand_feder',
          Uhrschritt.schrauben => 'hand_schraube',
          Uhrschritt.werk => 'hand_blatt',
        }, laut: 0.6);
        zeigeEffekt(switch (was) {
          Uhrschritt.krone => _plan.krone,
          Uhrschritt.deckel => _plan.kerbe,
          Uhrschritt.feder => _plan.sperrrad,
          Uhrschritt.schrauben => _plan.schraube(i),
          Uhrschritt.werk => _plan.werkplatz,
        }, funkeln: true);
        if (was == Uhrschritt.werk) ruheTasten();
        final t = _schritte[was.name]?.text('gut') ?? '';
        if (t.isNotEmpty) melde(t);
        setState(() {});
    }
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    _spiel.schritt(dt);
    if (_begonnen && _spiel.tickt) {
      _naechstesTicken -= dt;
      if (_naechstesTicken <= 0) {
        _naechstesTicken = 0.4;
        Klang.instanz.spiele('ticken', laut: 0.3);
      }
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return _begonnen && !_spiel.fertig;
  }

  void _tipp() {
    _beginne();
    _spiel.tipp();
    final t = _schritte[_spiel.jetzt.name]?.text('text') ?? '';
    melde(t.isEmpty ? L.of(context).handgriff_taschenuhr_hilfe : t);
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
      stand: '${_spiel.gehoben ? 5 : _spiel.jetzt.index}/5',
      meldung: meldung ?? (_begonnen ? null : l.handgriff_taschenuhr_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('taschenuhr-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('taschenuhr-flaeche'), cursor: SystemMouseCursors.grab, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _UhrOeffnenState z;
  final bool ruhig;

  static void _lege(Canvas c, ui.Image b, Rect r) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  /// Null bis eins, seit [um], in [dauer] Sekunden.
  double _seit(double um, double dauer) => um < 0 ? 0 : Curves.easeInOutCubic.transform(((z.zeit.value - um) / dauer).clamp(0.0, 1.0));

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan, m = p.m, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _lege(c, z._tisch!, Offset.zero & z.flaeche);
    void bei(Offset o, double gross, void Function() male, [double dreh = 0]) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(gross)
        ..rotate(dreh);
      male();
      c.restore();
    }

    bei(p.uhr, m, () {
      _lege(c, z._blatt('gehaeuse', Uhrbild.blatt, Uhrbild.gehaeuse), Uhrbild.blatt);
      Uhrbild.krone(c, spiel.krone);
    });
    final offen = spiel.deckel >= 1, abgelegt = _seit(z._werkUm, 0.6);
    // Wer es trägt, trägt es über allem anderen.
    final oben = z._getragen || abgelegt > 0;
    if (spiel.deckel > 0 && !oben) _werk(c, spiel, p, t, 0, bei);
    // Der Deckel: erst sitzt er, dann klafft er, dann liegt er auf dem Taschentuch.
    final weg = _seit(z._deckelUm, 0.7), d = spiel.deckel, ort = Offset.lerp(p.uhr, p.deckelplatz, weg)! + Offset(0, -5 * m * math.sin(weg * math.pi));
    bei(ort, m * (1 - 0.6 * weg), () {
      final blatt = z._blatt('deckel', Uhrbild.blatt, Uhrbild.deckel);
      if (!offen && d > 0) {
        c.drawCircle(Offset(1.6 * d, 2 * d), 18.6, Paint()..color = Color.fromRGBO(0, 0, 0, 0.35 * d));
        // Er hebt sich an der Kerbe, gegenüber bleibt er hängen.
        const w = Uhrplan.kerbwinkel;
        c
          ..rotate(w)
          ..translate(-18 * (1 - math.cos(d * 0.7)), 0)
          ..scale(math.cos(d * 0.7), 1)
          ..rotate(-w);
      } else if (weg > 0) {
        c.drawCircle(const Offset(1.2, 1.8), 18.6, Paint()..color = const Color(0x55000000));
      }
      _lege(c, blatt, Uhrbild.blatt);
    }, 0.5 * weg);
    for (var i = 0; i < 3; i++) {
      final k = _seit(z._schraubeUm[i], 0.5);
      if (spiel.schrauben[i] < 1) continue;
      final o = Offset.lerp(p.schraube(i), p.schraubenplatz(i), k)! - Offset(0, 6 * m * math.sin(k * math.pi));
      bei(o, m, () => Uhrbild.schraube(c, Offset.zero, 1 - k, gross: 0.86));
    }
    if (oben) _werk(c, spiel, p, t, abgelegt, bei);
    final g = spiel.gezeigt;
    if (g != null) {
      switch (g) {
        case Uhrschritt.krone:
          maleTippRing(c, p.krone, t, r: 7 * m);
        case Uhrschritt.deckel:
          maleTippRing(c, p.kerbe, t, r: 7 * m);
        case Uhrschritt.feder:
          Uhrbild.pfeil(c, p.sperrrad, 8.4 * m, t, m);
        case Uhrschritt.schrauben:
          for (var i = 0; i < 3; i++) {
            if (spiel.schrauben[i] < 1) Uhrbild.pfeil(c, p.schraube(i), 4.2 * m, t, m);
          }
        case Uhrschritt.werk:
          maleTippRing(c, p.uhr, t, r: 18 * m);
      }
    }
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._maus);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _werk(Canvas c, TaschenuhrSpiel spiel, Uhrplan p, double t, double abgelegt, void Function(Offset, double, void Function(), [double]) bei) {
    final m = p.m, traegt = z._getragen || abgelegt > 0, von = p.uhr + z._tragen, ort = Offset.lerp(von, p.werkplatz, abgelegt)!;
    bei(ort, m * (traegt ? 1.04 - 0.4 * abgelegt : 1), () {
      if (traegt) c.drawCircle(const Offset(1.6, 2.6), 16.4, Paint()..color = const Color(0x44000000));
      _lege(c, z._blatt('werk', Uhrbild.blatt, Uhrbild.werk), Uhrbild.blatt);
      // Solange sie tickt, schwingt die Unruh.
      final w = spiel.tickt && z._begonnen && !ruhig ? 1.2 * math.sin(t * 2 * math.pi * 1.25) : 0.0;
      c
        ..save()
        ..translate(Uhrbild.unruh.dx, Uhrbild.unruh.dy)
        ..rotate(0.6 + w);
      _lege(c, z._blatt('unruh', Uhrbild.unruhblatt, Uhrbild.unruhrad), Uhrbild.unruhblatt);
      c.restore();
      Uhrbild.kloben(c, w * 0.6);
      c
        ..save()
        ..translate(Uhrbild.sperrrad.dx, Uhrbild.sperrrad.dy)
        ..rotate(-spiel.winkel);
      _lege(c, z._blatt('rad', Uhrbild.radblatt, Uhrbild.rad), Uhrbild.radblatt);
      c.restore();
      // Wie viel Kraft noch in der Feder steckt, sieht man am hellen Bogen um das Rad.
      if (spiel.deckel >= 1 && spiel.feder > 0) {
        c.drawArc(Rect.fromCircle(center: Uhrbild.sperrrad, radius: 6.9), -math.pi / 2, 2 * math.pi * spiel.feder, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..strokeCap = StrokeCap.round..color = const Color(0xDDFFD27A));
      }
      for (var i = 0; i < 3; i++) {
        if (spiel.schrauben[i] < 1) Uhrbild.schraube(c, Uhrbild.schrauben[i], spiel.schrauben[i]);
      }
    });
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
