import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kerzen.dart';
import 'handgriff.dart';
import 'kerzen_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Die Zeit zurückdrehen, bis jede Kerze wieder ganz ist ([KerzenSpiel]).
class Kerzen extends StatefulWidget {
  const Kerzen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kerzen> createState() => _KerzenState();
}

class _KerzenState extends HandgriffZustand<Kerzen> {
  late final _spiel = KerzenSpiel(widget.szene);

  /// Für Tests.
  KerzenSpiel get spiel => _spiel;
  Kerzenplan get plan => _plan!;

  Kerzenplan? _plan;
  Kerzenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false, _blaettert = false;

  /// Was gehalten wird: das Zifferblatt oder einer der beiden Knöpfe.
  int? _knopf;
  double? _winkel;
  double _gehalten = 0, _hell = 0, _blitz = 0, _tick = 0;
  late final _flamme = List.filled(_spiel.kerzen.length, 1.0), _hut = List.filled(_spiel.kerzen.length, 0.0), _zeit = List.filled(_spiel.kerzen.length, 0.0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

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
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Kerzenplan(frei, flaeche, _spiel.kerzen.length, _spiel.kerben);
    _maler?.dispose();
    _maler = Kerzenmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), neu: L.of(context).handgriff_kerzen_neu);
    if (erst) _zeiger = p.knoepfe.first;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    if (_spiel.lage != Kerzenlage.dreht || _spiel.geschafft) return;
    final plan = _plan!, k = plan.knoepfe.indexWhere((o) => (o - p).distance < plan.knopf + 1.4);
    setState(() {
      _gehalten = 0;
      _knopf = k >= 0 ? k : null;
      _winkel = k < 0 && (p - plan.uhr).distance < plan.radius * 1.25 ? (p - plan.uhr).direction : null;
    });
    if (k >= 0) {
      Haptics.selection();
      _klinge('knopf', 0.4);
      _wegMitHilfe();
      _spiel.schritt5(k == 0 ? 1 : -1, _hoere);
    }
  }

  /// Wer selbst dreht, braucht die erste Erklärung nicht mehr.
  void _wegMitHilfe() {
    if (_blaettert) return;
    _blaettert = true;
    melde(null);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    final w = _winkel, plan = _plan!;
    if (w == null || !gezogen || (p - plan.uhr).distance < plan.radius * 0.16) return;
    final neu = (p - plan.uhr).direction;
    var d = neu - w;
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    _winkel = neu;
    _wegMitHilfe();
    // Einmal herum ist eine Stunde, gegen den Uhrzeigersinn geht es zurück.
    _spiel.drehe(-d / (2 * math.pi) * 60, _hoere);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final plan = _plan!, frei = _knopf == null && _winkel == null;
    _los();
    if (!kurz || !frei || _spiel.geschafft) return;
    for (var i = 0; i <= _spiel.kerzen.length; i++) {
      if (!plan.feld(i).contains(p)) continue;
      if (i == 0) {
        _klinge('stiftsitz', 0.3);
        melde(L.of(context).handgriff_kerzen_ganz(_spiel.kerben));
      } else {
        _spiel.loesche(i - 1, _hoere);
      }
      break;
    }
    setState(() {});
  }

  void _los() => setState(() {
    _knopf = null;
    _winkel = null;
  });

  @override
  void verwerfe() => _los();

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _plan!.knoepfe.first;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Kerzensagt was, Nachtkerze? k) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Kerzensagt.tick:
        if (zeit.value - _tick < 0.07) return;
        _tick = zeit.value;
        _klinge('ticken', 0.22, 1.1 + 0.1 * math.sin(zeit.value * 9));
      case Kerzensagt.ganz:
        ruheTasten();
        _los();
        Haptics.medium();
        _hut[k!.nr] = 0.001;
        _klinge('tisch_glocke', 0.25, 1.4, 260);
        for (final (i, t) in const [0, 4, 7].indexed) {
          Klang.instanz.taste(57 + s.ganze * 2 + t, art: 'spieluhr', laut: 0.22, nach: Duration(milliseconds: 320 + 90 * i));
        }
        zeigeEffekt(Offset(_plan!.x[k.nr + 1], _maler!.spitze(k.nr + 1)), funkeln: true);
        melde(k.danach.isEmpty ? '${k.name}: ${k.zeit}' : k.danach);
      case Kerzensagt.frueh:
        _daneben(l.handgriff_kerzen_kurz);
      case Kerzensagt.spaet:
        _daneben(l.handgriff_kerzen_lang);
      case Kerzensagt.licht:
        _klinge('schalter', 0.5);
        _klinge('licht', 0.4, 1, 60);
      case Kerzensagt.dunkel:
        if (s.lage == Kerzenlage.vorwaerts && widget.szene.ja('gewitter')) {
          _blitz = 1;
          Haptics.medium();
          _klinge('donner', 0.6, 1, 120);
        } else {
          _klinge('schalter', 0.5, 0.8);
        }
      case Kerzensagt.brennt:
        Haptics.light();
        _klinge('kino_brennt', 0.35, 1.2);
        zeigeEffekt(Offset(_plan!.x[k!.nr + 1], _maler!.spitze(k.nr + 1) - 2), funkeln: true);
      case Kerzensagt.vorwaerts:
        melde(l.handgriff_kerzen_vorwaerts);
      case Kerzensagt.geschafft:
        melde(null);
        _klinge('eigen_seufzt', 0.35);
    }
  }

  void _daneben(String text) {
    ruheTasten();
    Haptics.light();
    _klinge('eigen_raeusper', 0.4);
    melde(text);
  }

  void _tipp() {
    _wegMitHilfe();
    _spiel.tipp(_hoere);
    if (!_spiel.vonSelbst) melde(L.of(context).handgriff_kerzen_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null) return true;
    final vorher = (s.lage, s.ganze, s.seitEnde > 0.4);
    // Gehalten läuft die Uhr von selbst, erst langsam, dann schneller.
    if (gedrueckt && _knopf != null) {
      _gehalten += dt;
      if (_gehalten > 0.35) s.drehe((_knopf == 0 ? 1 : -1) * dt * math.min(48, 14 + _gehalten * 16) * s.kerbe / 60, _hoere);
    }
    s.schritt(dt, _hoere);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    _hell = zu(_hell, s.hell ? 1 : 0, s.hell ? 9 : 14);
    _blitz = math.max(0, _blitz - dt * 1.9);
    for (final k in s.kerzen) {
      final i = k.nr;
      if (_hut[i] > 0) _hut[i] = math.min(1, _hut[i] + dt * 1.1);
      final an = s.brenntGerade(k) || (s.lage == Kerzenlage.dreht && _hut[i] < 0.35);
      _flamme[i] = zu(_flamme[i], an ? 1 : 0, 12);
      if (s.lage != Kerzenlage.dreht || _hut[i] > 0.6) _zeit[i] = zu(_zeit[i], s.lage == Kerzenlage.vorwaerts && !s.brenntGerade(k) ? 0 : 1, 9);
    }
    if (vorher != (s.lage, s.ganze, s.seitEnde > 0.4)) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kerzen_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.ganze}/${s.kerzen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Kerzenplan.teil,
      meldung: meldung ?? (_blaettert || s.geschafft ? null : l.handgriff_kerzen_anfang),
      fertig: s.fertig && s.seitEnde > 0.4 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kerzen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kerzen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KerzenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Kerzenmaler.bild(c, m.grund, Offset.zero & p.g);
    m.dunkel(c, z._hell, z._blitz);
    for (var i = 1; i <= p.n; i++) {
      if (z._flamme[i - 1] > 0.02) m.schein(c, i, z._flamme[i - 1], t);
    }
    Kerzenmaler.bild(c, m.davor, Offset.zero & p.g);
    for (var i = 0; i <= p.n; i++) {
      final f = i == 0 ? 0.0 : z._flamme[i - 1];
      m.kerze(c, i, t, flamme: f < 0.02 ? 0 : f, glimmt: i > 0 && s.glimmt == i - 1 ? 0.6 + 0.4 * math.sin(t * 5) : 0);
      if (i > 0) {
        m
          ..hut(c, i, z._hut[i - 1])
          ..zeit(c, i, z._zeit[i - 1]);
      }
    }
    m.uhr(c, s.uhr, z._winkel != null ? 0.9 : (z._blaettert || s.geschafft ? 0 : 0.35 + 0.25 * math.sin(t * 4)));
    if (z._knopf case final k?) c.drawCircle(p.knoepfe[k], p.knopf, Paint()..color = const Color(0x44FFE3A0));
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
