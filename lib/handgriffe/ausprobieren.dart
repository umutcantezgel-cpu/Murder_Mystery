import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'ausprobieren_spiel.dart';
import 'bild/ausprobieren.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Wofür war das gut? Man nimmt ein altes Ding und versucht es damit, bis es passt ([AusprobierenSpiel]).
class Ausprobieren extends StatefulWidget {
  const Ausprobieren({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Ausprobieren> createState() => _AusprobierenState();
}

class _AusprobierenState extends HandgriffZustand<Ausprobieren> {
  late final _spiel = AusprobierenSpiel(widget.szene);

  /// Für Tests.
  AusprobierenSpiel get spiel => _spiel;
  Probierplan get plan => _plan!;

  Probierplan? _plan;
  Probiermaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _los = Offset.zero;
  bool _ende = false, _tut = false;

  /// Das Ding am Finger.
  int? _zieht;
  final _lage = <int, (Offset, double)>{};
  late final _zettel = List.filled(_spiel.dinge.length, 0.0);
  double _blende = 0, _ton = 0;
  String? _spaeter;
  double _bisSpaeter = 0;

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
    final p = _plan = Probierplan(frei, flaeche, _spiel.dinge.length);
    _maler?.dispose();
    _maler = Probiermaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    _lage.clear();
    if (erst) _zeiger = _weiter;
  }

  Offset get _weiter => _plan!.bild.center;

  int? _dingBei(Offset p) {
    for (final (i, r) in _plan!.plaetze.indexed) {
      if (r.contains(p)) return i;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _los = p;
    lebe();
    final s = _spiel;
    if (s.geschafft) return;
    if (s.lage == Probelage.benutzt && _plan!.rahmen.contains(p)) {
      _tut = true;
      s.halte(true);
      Haptics.selection();
      return;
    }
    if (s.lage != Probelage.sucht) return;
    if (_dingBei(p) case final i? when !s.dinge[i].benannt) {
      Haptics.selection();
      _klinge('hand_kiste', 0.25, 1.4);
      setState(() => _zieht = i);
    }
  }

  @override
  void bewege(Offset p) {
    final weg = p - _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt || !_tut) return;
    final s = _spiel, n = s.jetzt.art, voll = _plan!.weg;
    if (n.geste == Probiergeste.ziehen) {
      s.zieh((p.dy - _los.dy) * (n == Notlage.socke ? 1 : -1) / voll);
    } else if (n.geste == Probiergeste.reiben) {
      s.zieh(weg.distance / voll / 4);
      _ton += weg.distance;
      if (_ton > voll * 0.6) {
        _ton = 0;
        _klinge('hand_kratzen', 0.3, 1.1);
      }
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (_tut) {
      _tut = false;
      s.halte(false);
      return;
    }
    final z = _zieht;
    if (z == null) return;
    setState(() => _zieht = null);
    if (kurz) {
      if (s.dinge[z].text.isNotEmpty) melde(s.dinge[z].text);
    } else if (_plan!.rahmen.contains(p)) {
      s.nimm(z, _hoere);
    }
  }

  @override
  void verwerfe() {
    _zieht = null;
    _tut = false;
    _spiel.halte(false);
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Probesagt was, {Probeding? ding}) {
    final l = L.of(context), s = _spiel, n = s.jetzt.art;
    switch (was) {
      case Probesagt.fall:
        _blende = 1;
        if (s.fall > 0) _klinge('blatt', 0.4);
        if (s.fall == 0) {
          melde(widget.szene.text('anfang', l.handgriff_ausprobieren_anfang));
          _sagSpaeter(s.jetzt.text, 3.6);
        } else {
          melde(s.jetzt.text);
        }
      case Probesagt.liegt:
        _spaeter = null;
        Haptics.medium();
        ruheTasten();
        _klinge('knopf', 0.4);
        if (zeigerSichtbar) _zeiger = _plan!.aussen(Probierplan.griff(n));
        melde(switch (n.geste) {
          Probiergeste.ziehen => n == Notlage.socke ? l.handgriff_ausprobieren_runter : l.handgriff_ausprobieren_hoch,
          Probiergeste.tippen => l.handgriff_ausprobieren_tippen,
          Probiergeste.halten => l.handgriff_ausprobieren_halten,
          Probiergeste.reiben => l.handgriff_ausprobieren_reiben,
        });
      case Probesagt.falsch:
        _spaeter = null;
        Haptics.light();
        ruheTasten();
        _unfug(n, ding!.id);
        final t = s.unfug(ding.nr);
        melde(t.isEmpty ? l.handgriff_ausprobieren_falsch : t);
      case Probesagt.gelingt:
        Haptics.medium();
        ruheTasten();
        _tut = false;
        _gelingt(n);
        for (final (i, t) in const [0, 4, 7, 12].indexed) {
          Klang.instanz.taste(60 + s.fall * 2 + t, art: 'spieluhr', laut: 0.2, nach: Duration(milliseconds: 90 * i));
        }
        zeigeEffekt(_plan!.plaetze[ding!.nr].center, funkeln: true);
        melde(s.jetzt.gut.isEmpty ? l.handgriff_ausprobieren_gut(ding.name) : s.jetzt.gut);
      case Probesagt.geschafft:
        Haptics.medium();
        melde(null);
        _klinge('tisch_glocke', 0.4);
    }
    setState(() {});
  }

  void _sagSpaeter(String t, double sek) {
    _spaeter = t;
    _bisSpaeter = sek;
  }

  void _unfug(Notlage n, String ding) {
    _klinge(switch (ding) {
      'tasse' => 'regung_geschirr',
      'dochtschere' => 'ding_schnitt',
      'pilz' => 'hand_kastanie',
      'weiter' => 'hand_knarz',
      'knecht' => 'scheppern',
      'rohr' => 'tisch_blech',
      'kratzer' => 'hand_kratzen',
      _ => 'hand_eisen',
    }, 0.4);
    if (n == Notlage.stiefel) _klinge('hand_platsch', 0.4, 1, 200);
    if (n == Notlage.ruecken || n == Notlage.ohr || n == Notlage.tee) _klinge('eigen_raeusper', 0.35, 1, 500);
  }

  void _gelingt(Notlage n) {
    switch (n) {
      case Notlage.tee:
        _klinge('hand_schluerf', 0.7);
      case Notlage.kerze:
        _klinge('ding_schnitt', 0.5);
      case Notlage.socke:
        _klinge('regung_stoff', 0.4);
        _klinge('nadel', 0.3, 1, 500);
      case Notlage.handschuh:
        _klinge('hand_knarz', 0.6);
        _klinge('regung_stoff', 0.35, 1, 700);
      case Notlage.stiefel:
        _klinge('hand_stiefelaus', 0.8);
      case Notlage.ohr:
        _klinge('kino_staunt', 0.35);
      case Notlage.ruecken:
        _klinge('hand_kratzen', 0.5);
        _klinge('eigen_seufzt', 0.45, 0.8, 350);
      case Notlage.nuss:
        _klinge('hand_nuss', 0.9);
    }
  }

  void _tipp() {
    _zieht = null;
    _tut = false;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.fall);
    s.schritt(dt, _hoere);
    if (_spaeter case final t?) {
      _bisSpaeter -= dt;
      if (_bisSpaeter <= 0) {
        _spaeter = null;
        melde(t);
      }
    }
    _blende = math.max(0, _blende - dt * 2.4);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    for (var i = 0; i < s.dinge.length; i++) {
      if (s.dinge[i].benannt) _zettel[i] = math.min(1, _zettel[i] + dt * 3);
      final r = p.plaetze[i], hoch = _zieht == i && !gezogen || !finger && !gedrueckt && s.lage == Probelage.sucht && !s.dinge[i].benannt && r.contains(_zeiger);
      final traegt = _zieht == i && gezogen && gedrueckt;
      final ziel = traegt ? _zeiger - Offset(0, finger ? 4.5 : 0) : r.center - Offset(0, 0.9 + (hoch ? 0.8 : 0)), g = traegt ? p.k * 15 : p.dingGross, alt = _lage[i];
      if (alt == null) {
        _lage[i] = (ziel, g);
      } else {
        _lage[i] = (Offset(zu(alt.$1.dx, ziel.dx, traegt ? 26 : 9), zu(alt.$1.dy, ziel.dy, traegt ? 26 : 9)), zu(alt.$2, g, 10));
      }
      // Liegt es im Bild, kommt es von dort zurück.
      if (s.ding == i) _lage[i] = (p.bild.center, p.k * 14);
    }
    if (vorher != (s.fertig, s.lage, s.fall)) setState(() {});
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
      auftrag: widget.szene.text('auftrag', l.handgriff_ausprobieren_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.fall}/${s.faelle.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Probierplan.teil,
      meldung: meldung ?? (s.geschafft ? null : s.jetzt.text),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('ausprobieren-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('ausprobieren-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _AusprobierenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, n = s.jetzt.art;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m.notlage(
      c,
      n,
      zeit: t,
      da: s.lage == Probelage.benutzt || s.lage == Probelage.gelingt || s.geschafft,
      u: s.geschafft ? 1 : s.tat,
      froh: s.lage == Probelage.gelingt ? s.seit : (s.geschafft ? AusprobierenSpiel.freude + s.seitEnde : null),
      falsch: s.lage == Probelage.unfug ? s.dinge[s.ding!].id : null,
      unfug: s.lage == Probelage.unfug ? s.seit : 0,
    );
    if (z._blende > 0) c.drawRRect(RRect.fromRectAndRadius(p.bild, const Radius.circular(0.6)), Paint()..color = Color.fromRGBO(20, 14, 10, z._blende));
    if (s.lage == Probelage.benutzt && s.tat < 0.97) m.zeigeGeste(c, n, s.tat, t);
    if (z._zieht != null && z.gezogen && s.lage == Probelage.sucht) {
      c.drawRRect(
        RRect.fromRectAndRadius(p.bild.deflate(0.5), const Radius.circular(0.6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(255, 230, 150, 0.6 + 0.3 * math.sin(t * 5)),
      );
    }
    for (final d in s.dinge) {
      if (d.benannt) {
        m.lose(c, d.nr, p.plaetze[d.nr].center - const Offset(0, 1.4), p.dingGross * 0.86, alpha: s.ding == d.nr ? 0.35 : 0.9);
        m.zettel(c, d.nr, d.name, Curves.easeOutBack.transform(z._zettel[d.nr]));
      } else if (d.nr != z._zieht && d.nr != s.ding) {
        if (z._lage[d.nr] case (final o, final g)?) m.lose(c, d.nr, o, g);
      }
    }
    if (z._zieht case final i? when z._lage[i] != null) m.lose(c, i, z._lage[i]!.$1, z._lage[i]!.$2, schatten: z.gezogen ? 1.4 : 0.4, w: z.gezogen ? -0.06 : 0);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
