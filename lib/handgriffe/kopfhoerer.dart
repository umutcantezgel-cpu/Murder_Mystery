import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kopfhoerer.dart';
import 'handgriff.dart';
import 'kopfhoerer_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

enum _Griff { nichts, stecker, knopf, schild, zug }

/// Den Kopfhörer einstecken, hineinhören und das richtige Schild an den Regler kleben ([KopfhoererSpiel]).
class Kopfhoerer extends StatefulWidget {
  const Kopfhoerer({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kopfhoerer> createState() => _KopfhoererState();
}

class _KopfhoererState extends HandgriffZustand<Kopfhoerer> {
  late final _spiel = KopfhoererSpiel(widget.szene);

  /// Für Tests.
  KopfhoererSpiel get spiel => _spiel;
  Hoerplan get plan => _plan!;

  Hoerplan? _plan;
  Hoermaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero, _stecker = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _erklaert = false, _leise = false, _wackelt = false, _gewarnt = false;
  _Griff _griff = _Griff.nichts;

  /// Welches Schild man trägt, und welches man nur angetippt hat.
  Hoerbildplatz? _traegt, _gewaehlt;
  double _drehwinkel = 0, _drin = 0, _nadel = 0, _zuLaut = 0, _stille = 0;
  final _lagen = <Schildlage>[], _hebt = <double>[];
  String _laut = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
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
    final p = _plan = Hoerplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Hoermaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _stecker = p.stecker;
    _lagen
      ..clear()
      ..addAll([for (final b in _spiel.bilder) p.platz(b)]);
    _hebt
      ..clear()
      ..addAll([for (final _ in _spiel.bilder) 0]);
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => _plan!.buchsen[(_spiel.kanaele.where((k) => !k.fest).firstOrNull ?? _spiel.kanaele.first).nr];

  // ------------------------------------------------------------------- Finger

  Kanal? _kanalBei(Offset p) {
    for (final (i, r) in _plan!.zuege.indexed) {
      if (r.inflate(0.3).contains(p)) return _spiel.kanaele[i];
    }
    return null;
  }

  Hoerbildplatz? _bildBei(Offset p) {
    for (final (i, r) in _plan!.zellen.indexed) {
      if (r.inflate(0.3).contains(p)) return _spiel.bilder[i];
    }
    return null;
  }

  bool _amStecker(Offset p) {
    final d = p - _stecker;
    return _spiel.steckt == null ? d.dx.abs() < 2.8 && d.dy > -7 && d.dy < 4.6 : d.distance < _plan!.radius + 1.3;
  }

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    final pl = _plan!;
    _zieht = false;
    _traegt = null;
    _griff = _Griff.nichts;
    if ((p - pl.knopf).distance < pl.knopfradius * 1.35) {
      _griff = _Griff.knopf;
      _drehwinkel = (p - pl.knopf).direction;
    } else if (_gewaehlt == null && _amStecker(p)) {
      _griff = _Griff.stecker;
      _drehwinkel = (p - _stecker).direction;
    } else if (_bildBei(p) case final b?) {
      _griff = _Griff.schild;
      if (!(b.kanal?.fest ?? false)) _traegt = b;
    } else if (_kanalBei(p) != null || pl.kopf.contains(p)) {
      _griff = _Griff.zug;
    }
  }

  static double _um(double d) => d > math.pi ? d - 2 * math.pi : (d < -math.pi ? d + 2 * math.pi : d);

  @override
  void bewege(Offset p) {
    final alt = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    final weit = (p - _von).distance, s = _spiel;
    switch (_griff) {
      case _Griff.knopf:
        final v = p - _plan!.knopf;
        if (weit > 0.8) _zieht = true;
        if (!_zieht) return;
        // Im Kreis oder einfach nach oben und unten.
        final d = v.distance > _plan!.knopfradius * 2.2 ? (p - alt).dx * 0.09 - (p - alt).dy * 0.09 : _um(v.direction - _drehwinkel);
        _drehwinkel = v.direction;
        if (v.distance > 0.8 && d.abs() < 1.6) _lauter(d / (1.5 * math.pi));
      case _Griff.stecker:
        final k = s.steckt, v = p - _stecker;
        if (k != null && k.wackelt && v.distance < _plan!.radius + 3.6) {
          final d = _um(v.direction - _drehwinkel);
          _drehwinkel = v.direction;
          if (weit > 0.8) _zieht = true;
          if (_zieht && v.distance > 0.7 && d.abs() < 1.6) {
            final vorher = s.winkel;
            s.drehe(d);
            if ((vorher * 4).floor() != (s.winkel * 4).floor()) _klinge('rasten', 0.25, 1.3);
          }
          return;
        }
        if (weit < 1.4) return;
        _zieht = true;
        if (k != null) _hoere(s.stecke(null), k);
      case _Griff.schild:
        if (_traegt == null || _zieht || weit < 1.4) return;
        _zieht = true;
        _gewaehlt = null;
        Haptics.selection();
        _klinge('zettel', 0.35, 1.4);
      case _:
    }
  }

  void _lauter(double d) {
    final s = _spiel, vorher = s.laut;
    s.stelle(s.laut + d);
    if ((vorher * 12).floor() == (s.laut * 12).floor()) return;
    Haptics.selection();
    _klinge('rasten', 0.25, 0.9 + 0.5 * s.laut);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final g = _griff, b = _traegt, zog = _zieht, s = _spiel;
    _griff = _Griff.nichts;
    _traegt = null;
    _zieht = false;
    if (s.geschafft) return;
    final k = _kanalBei(p) ?? _kanalBei(p - Offset(0, finger ? 3 : 0));
    switch (g) {
      case _Griff.knopf:
        // Wer nur tippt, dreht ein Stück auf, und ganz oben fängt es wieder leise an.
        if (!zog) s.laut > 0.95 ? s.stelle(0.1) : _lauter(0.2);
      case _Griff.stecker:
        if (zog && s.steckt == null) {
          if (k != null) _hoere(s.stecke(k), k);
        } else if (!zog && s.steckt != null) {
          if (s.steckt!.wackelt && s.klar(s.steckt!) < 0.9) {
            _klinge('rasten', 0.25, 1.3);
            s.winkel > 2.6 ? s.drehe(-s.winkel) : s.drehe(0.45);
          }
        }
      case _Griff.schild:
        if (b == null) return;
        if (zog) return k == null ? null : _klebe(b, k);
        if (s.steckt case final an? when !an.fest) return _klebe(b, an);
        Haptics.selection();
        _klinge('zettel', 0.3, 1.4);
        setState(() => _gewaehlt = _gewaehlt == b ? null : b);
      case _Griff.zug:
        if (k == null) {
          if (s.steckt case final an? when _plan!.kopf.contains(p)) _hoere(s.stecke(null), an);
        } else if (_gewaehlt case final b?) {
          _klebe(b, k);
        } else {
          _hoere(s.stecke(k), k);
        }
      case _Griff.nichts:
    }
  }

  void _klebe(Hoerbildplatz b, Kanal k) {
    setState(() => _gewaehlt = null);
    _hoere(_spiel.klebe(b, k), k, b);
  }

  @override
  void verwerfe() {
    _griff = _Griff.nichts;
    _traegt = null;
    _zieht = false;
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

  void _hoere(Hoerding? was, Kanal k, [Hoerbildplatz? b]) {
    final t = L.of(context), s = _spiel;
    switch (was) {
      case null:
        return;
      case Hoerding.steckt:
        Haptics.light();
        _klinge('stift', 0.5, 0.8);
        _stille = 0;
        if (s.klar(k) < 0.7) {
          _klinge('regung_taste', 0.4, 1.5, 120);
          if (!_wackelt) melde(t.handgriff_kopfhoerer_wackelt);
          _wackelt = true;
        }
      case Hoerding.zieht:
        Haptics.selection();
        _klinge('ding_korken', 0.35, 1.3);
      case Hoerding.klar:
        Haptics.medium();
        _klinge('stift', 0.4, 1.1);
      case Hoerding.gehoert:
        if (k.text.isNotEmpty) {
          melde(k.text);
        } else if (!_erklaert) {
          melde(t.handgriff_kopfhoerer_kleben);
        }
        _erklaert = true;
      case Hoerding.zuerst:
        Haptics.selection();
        melde(s.steckt == k ? t.handgriff_kopfhoerer_zuerst : t.handgriff_kopfhoerer_hilfe);
      case Hoerding.nein:
        Haptics.light();
        _klinge('zettel', 0.45, 0.7);
        melde(t.handgriff_kopfhoerer_nein);
      case Hoerding.passt || Hoerding.geschafft:
        Haptics.medium();
        _klinge('stempel', 0.35, 1.4);
        Klang.instanz.taste(const [60, 64, 67, 72, 76, 79, 84][math.min(s.gefunden - 1, 6)], art: 'klavier', laut: 0.34, nach: const Duration(milliseconds: 200));
        zeigeEffekt(_plan!.felder[k.nr].mitte, funkeln: true);
        _erklaert = true;
        if (k.dazu.isNotEmpty) {
          melde(k.dazu, wer: k.wer.isEmpty ? null : k.wer);
        } else if (k.text.isNotEmpty) {
          melde(k.text);
        }
        if (was == Hoerding.geschafft) {
          ruheTasten();
          _klinge('erfolg', 0.45, 1, 500);
          final g = widget.szene.text('ganz');
          if (g.isNotEmpty) melde(g);
        }
    }
    setState(() {});
    lebe();
  }

  /// Was gerade im Kopfhörer ist: die Schleife des Ortes, und alles, was dort ab und zu geschieht.
  void _toene(double vorher) {
    final s = _spiel, k = s.steckt, an = <String, ({double laut, double tonhoehe})>{};
    if (k != null && !s.fertig) {
      final o = s.ortVon(k), t = s.uhr, klar = s.klar(k), v = s.staerke(k) * (klar > 0.9 ? 1 : 0.6 * klar);
      if (klar < 0.9) an['quelle_rauschen'] = (laut: 0.16 * (1 - klar), tonhoehe: 1);
      if (o.nurSchlag) {
        for (var i = 0; i < o.schlaege.length; i++) {
          if (o.stand(i, t) >= 0) an[o.schleife] = (laut: o.laut * v, tonhoehe: o.schlaege[i].hoehe);
        }
      } else if (o.schleife.isNotEmpty) {
        an[o.schleife] = (laut: o.laut * v, tonhoehe: o.hoehe);
      }
      for (final e in o.schlaege) {
        if (e.klang.isNotEmpty && t > e.ab && ((vorher - e.ab) / o.takt).floor() != ((t - e.ab) / o.takt).floor() && v > 0.03) _klinge(e.klang, (e.laut * v).clamp(0.0, 1.0), e.hoehe);
      }
    }
    final n = [for (final MapEntry(:key, value: w) in an.entries) '$key${(w.laut * 25).round()}${w.tonhoehe}'].join(' ');
    if (n == _laut) return;
    _laut = n;
    Klang.instanz.dauertoene(an);
  }

  void _tipp() {
    _begonnen = true;
    _gewaehlt = null;
    final s = _spiel, vorher = s.steckt, fest = s.gefunden, was = s.tipp();
    final k = was == Hoerding.steckt ? s.steckt : (s.gefunden > fest ? s.kanaele.reduce((a, b) => a.seitFest < b.seitFest ? a : b) : vorher);
    if (k != null) _hoere(was, k);
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig, uhr = s.uhr;
    s.schritt(dt, _hoere);
    _toene(uhr);
    double nah(double v) => 1 - math.exp(-dt * v);
    final haelt = _griff == _Griff.stecker && _zieht && s.steckt == null, ziel = haelt ? _zeiger - Offset(0, finger ? 1.5 : 0) : p.stecker;
    _stecker = Offset.lerp(_stecker, ziel, nah(haelt ? 34 : 16))!;
    final sitzt = s.steckt != null && (_stecker - p.stecker).distance < 1.6;
    _drin += ((sitzt ? 1 : 0) - _drin) * nah(18);
    final soll = s.pegel;
    _nadel += (soll - _nadel) * nah(soll > _nadel ? 24 : 7);
    for (final b in s.bilder) {
      final i = b.nr, traegt = _traegt == b && _zieht, d = p.daheim[i];
      final Schildlage ort = traegt ? (mitte: _zeiger - Offset(0, finger ? 3.4 : 0), lang: math.min(d.lang, 15), dreh: _kanalBei(_zeiger) == null ? 0 : -math.pi / 2) : p.platz(b);
      final k = nah(traegt ? 26 : 10);
      _lagen[i] = mischeLage(_lagen[i], ort, k);
      _hebt[i] += ((traegt || _gewaehlt == b ? 1 : 0) - _hebt[i]) * nah(12);
    }
    _achte(dt);
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  /// Zu leise, zu laut: Beides sagt man einmal.
  void _achte(double dt) {
    final s = _spiel, k = s.steckt, t = L.of(context);
    if (k == null || s.geschafft) return;
    _zuLaut = _nadel > 1.05 ? _zuLaut + dt : math.max(0, _zuLaut - dt * 0.3);
    if (_zuLaut > 0.8 && !_gewarnt) {
      _gewarnt = true;
      melde(t.handgriff_kopfhoerer_laut);
    }
    if (!k.leise || _leise || s.klar(k) < 0.7) return;
    _stille = s.staerke(k) < 0.5 ? _stille + dt : 0;
    if (_stille > 1.6) {
      _leise = true;
      melde(t.handgriff_kopfhoerer_leise);
    }
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = _begonnen ? '' : widget.szene.text('anfang', l.handgriff_kopfhoerer_hilfe);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kopfhoerer_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.gefunden}/${s.kanaele.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Hoerplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kopfhoerer-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kopfhoerer-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KopfhoererState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4), k = s.steckt;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Hoermaler.bild(c, m.grund, Offset.zero & p.g);
    // Man hat etwas gehört und noch nichts gesagt: Jedes Bild könnte es sein.
    final fragt = k != null && !k.fest && k.gehoert > KopfhoererSpiel.sagzeit && !z._zieht;
    for (final b in s.bilder) {
      final offen = !(b.kanal?.fest ?? false);
      m.ort(c, b.nr, hell: z._gewaehlt == b ? 0.95 : (offen && fragt ? 0.15 + 0.3 * puls : 0));
    }
    m.nadel(c, z._nadel);
    m.knopf(c, s.laut, gefasst: z._griff == _Griff.knopf, glueht: k != null && k.leise && s.klar(k) > 0.7 && s.staerke(k) < 0.7 ? puls : 0);
    // Wohin das Schild kann, das man gerade hat, und wo der Stecker hinkann.
    final hat = z._zieht ? z._traegt : z._gewaehlt, frei = z._griff == _Griff.stecker && z._zieht && k == null, davor = z._zieht ? z._kanalBei(z._zeiger) : null;
    for (final x in s.kanaele) {
      final r = p.zuege[x.nr];
      if (hat != null && !x.fest || frei) {
        c.drawRRect(
          RRect.fromRectAndRadius(r.deflate(0.3), const Radius.circular(0.7)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = davor == x ? 0.5 : 0.25
            ..color = Color.fromRGBO(255, 214, 130, davor == x ? 0.95 : 0.25 + 0.25 * puls),
        );
      } else if (!z._begonnen) {
        c.drawCircle(
          p.buchsen[x.nr],
          p.radius + 0.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.3
            ..color = Color.fromRGBO(255, 214, 130, 0.6 * puls),
        );
      }
      // Ein Lämpchen zeigt, wo man gerade ist.
      final o = p.zahlen[x.nr].centerRight + const Offset(1.3, 0), an = k == x;
      c
        ..drawCircle(o, 0.55, Paint()..color = const Color(0xFF0B0C0C))
        ..drawCircle(o, 0.4, Paint()..color = an ? const Color(0xFF9AE86A) : const Color(0xFF2E3A2A));
      if (an) {
        c.drawCircle(
          o,
          1.7,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = const RadialGradient(colors: [Color(0x809AE86A), Color(0x009AE86A)]).createShader(Rect.fromCircle(center: o, radius: 1.7)),
        );
      }
    }
    for (final b in s.bilder) {
      if (b != z._traegt && b != z._gewaehlt) _schild(c, b, t);
    }
    m
      ..kopfhoerer(c, t, z._nadel)
      ..kabel(c, z._stecker, z._drin, t, z._nadel)
      ..stecker(
        c,
        z._stecker,
        z._drin,
        s.winkel,
        gefasst: z._griff == _Griff.stecker,
        glueht: z._begonnen ? 0 : 0.7 * puls,
        wackelt: k != null && s.klar(k) < 0.9 && z._drin > 0.8,
        t: t,
      );
    if (k != null && s.klar(k) < 0.7 && z._drin > 0.8) m.pfeil(c, z._stecker, p.radius + 1.5, t, 0.5 + 0.5 * puls);
    for (final b in [z._gewaehlt, z._traegt]) {
      if (b != null) _schild(c, b, t);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  void _schild(Canvas c, Hoerbildplatz b, double t) {
    final n = b.seitNein, f = b.kanal?.fest ?? false ? b.kanal!.seitFest : 99.0;
    Hoermaler.schild(c, z._lagen[b.nr], b.name, hebt: z._hebt[b.nr], wackelt: n < 0.9 ? 0.3 * math.sin(n * 18) * (1 - n / 0.9) : 0, glueht: f < 1 ? 1 - f : 0);
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
