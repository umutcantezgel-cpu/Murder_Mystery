import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/palette.dart' show parseHex;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/handyfoto.dart';
import 'handgriff.dart';
import 'handyfoto_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein bewegtes Foto auf einem Handy: vor und zurück spulen, heranholen und einkreisen, was seltsam ist ([HandyfotoSpiel]).
class Handyfoto extends StatefulWidget {
  const Handyfoto({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Handyfoto> createState() => _HandyfotoState();
}

enum _Griff { nichts, zeit, bild, knopf }

class _HandyfotoState extends HandgriffZustand<Handyfoto> {
  late final _spiel = HandyfotoSpiel(widget.szene);

  /// Für Tests.
  HandyfotoSpiel get spiel => _spiel;
  Handyplan get plan => _plan!;

  Handyplan? _plan;
  Handymaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  _Griff _griff = _Griff.nichts;
  int _knopf = -1;
  final _pfad = <Offset>[];
  bool _begonnen = false, _gespult = false, _ende = false;

  @override
  void initState() {
    super.initState();
    // Einmal läuft es von selbst, damit man sieht, dass es sich bewegt.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _begonnen) return;
      _spiel.spiele();
      lebe();
    });
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  LookDef? _look(String? id) => id == null || id.isEmpty ? null : widget.leute?.call(id)?.look;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    final p = _plan = Handyplan(frei, flaeche, _spiel), vorn = widget.szene.worte('vorn');
    _spiel.schiebe(Offset.zero);
    _maler = Handymaler(
      p,
      _spiel,
      math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide),
      links: _look(vorn.firstOrNull),
      rechts: _look(vorn.elementAtOrNull(1)),
      hinten: _look(widget.szene.text('hinten')),
      mantel: parseHex(widget.szene.text('mantel')),
      uhrzeit: widget.szene.text('uhrzeit', '23:51'),
    );
    if (!_begonnen) _zeiger = p.bild.center;
  }

  void _beginne() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (!_spiel.geschafft) _spiel.spielt = false;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    final plan = _plan!, s = _spiel, lief = s.spielt;
    _beginne();
    lebe();
    _griff = _Griff.nichts;
    if (s.geschafft) return;
    _knopf = plan.knoepfe.indexWhere((r) => r.inflate(0.7).contains(p));
    if (_knopf >= 0) {
      _griff = _Griff.knopf;
      Haptics.selection();
      if (_knopf == 0) {
        if (!lief) s.spiele();
      } else {
        s.stufe(naeher: _knopf == 2);
      }
    } else if (plan.streifen.inflate(1.2).contains(p)) {
      _griff = _Griff.zeit;
      _gespult = true;
      s.spule(plan.anZeit(p), _hoere);
    } else if (plan.bild.contains(p)) {
      _griff = _Griff.bild;
      _pfad
        ..clear()
        ..add(plan.imFoto(p));
    }
    setState(() {});
  }

  @override
  void bewege(Offset p) {
    final um = p - _zeiger;
    _zeiger = p;
    if (!gedrueckt) {
      if (zeigerSichtbar) _folge(p, um);
      return;
    }
    lebe();
    switch (_griff) {
      case _Griff.zeit:
        _spiel.spule(_plan!.anZeit(p), _hoere);
      case _Griff.bild:
        final q = _plan!.imFoto(Offset(p.dx.clamp(_plan!.bild.left, _plan!.bild.right), p.dy.clamp(_plan!.bild.top, _plan!.bild.bottom)));
        if (_pfad.isEmpty || (q - _pfad.last).distance * _plan!.m * _spiel.nah > 0.5) {
          _pfad.add(q);
          if (_pfad.length % 7 == 0) _klinge('buntstift', 0.18, 1.3);
        }
      case _:
        break;
    }
  }

  /// Mit Tasten am Rand des vergrößerten Bildes schiebt sich der Ausschnitt mit.
  void _folge(Offset p, Offset um) {
    final b = _plan!.bild;
    if (_spiel.nah < 1.05 || !b.contains(p)) return;
    final k = b.deflate(b.shortestSide * 0.2);
    final weg = Offset((um.dx > 0 && p.dx > k.right) || (um.dx < 0 && p.dx < k.left) ? um.dx : 0, (um.dy > 0 && p.dy > k.bottom) || (um.dy < 0 && p.dy < k.top) ? um.dy : 0);
    if (weg != Offset.zero) _spiel.schiebe(weg / (_plan!.m * _spiel.nah));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    final s = _spiel, was = _griff;
    _griff = _Griff.nichts;
    _knopf = -1;
    if (was == _Griff.bild) {
      final q = _plan!.imFoto(p);
      if (zeigerSichtbar && !gezogen) {
        // Wer keinen Finger hat, dem malt das Handy den Kreis.
        _kreis(HandyfotoSpiel.ring(q, 5.4 / (_plan!.m * s.nah)));
      } else if (kurz) {
        s.tippe(q);
        Haptics.selection();
        _klinge('hand_blatt', 0.2, 1.6);
      } else {
        _kreis([..._pfad]);
      }
    }
    _pfad.clear();
    setState(() {});
    lebe();
  }

  void _kreis(List<Offset> pfad) {
    final (was, d) = _spiel.kreise(pfad);
    _hoere(was, d);
  }

  @override
  void verwerfe() {
    _griff = _Griff.nichts;
    _pfad.clear();
  }

  void _zwei(double weiter, Offset vorher, Offset nachher) {
    if (_spiel.geschafft) return;
    _beginne();
    final p = _plan!;
    _spiel
      ..zoome(weiter, p.imFoto(vorher), sofort: true)
      ..schiebe((vorher - nachher) / (p.m * _spiel.nah));
    lebe();
  }

  void _rad(double d) {
    if (_spiel.geschafft) return;
    _beginne();
    final p = _plan!;
    if (p.streifen.inflate(2).contains(_zeiger)) {
      _spiel.spule(_spiel.zeit + d.sign * 0.03, _hoere);
    } else {
      _spiel.zoome(d < 0 ? 1.25 : 0.8, p.bild.contains(_zeiger) ? p.imFoto(_zeiger) : _spiel.mitteZiel);
    }
    lebe();
  }

  @override
  bool taste(KeyEvent e) {
    final d = switch (e.logicalKey) {
      LogicalKeyboardKey.pageUp => -0.035,
      LogicalKeyboardKey.pageDown => 0.035,
      _ => null,
    };
    if (d == null) return false;
    if (e is! KeyUpEvent && !_spiel.geschafft) {
      _beginne();
      setState(() => _gespult = true);
      _spiel.spule(_spiel.zeit + d, _hoere);
      lebe();
    }
    return true;
  }

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Handyklang was, Handyding? d) {
    final l = L.of(context);
    switch (was) {
      case Handyklang.regt:
        // Auch zwei Sekunden Bild haben einen Ton.
        final (n, laut, hoehe) = switch (d!.art) {
          'glitzer' => ('foto', 0.32, 1.1),
          'tasche' => ('hand_kiste', 0.24, 0.7),
          'uhr' => ('rasten', 0.26, 1.3),
          'teller' => ('regung_glas', 0.18, 1.2),
          'fenster' => ('regung_glas', 0.16, 0.7),
          'vorhang' => ('regung_stoff', 0.3, 0.9),
          _ => ('diele', 0.2, 1.4),
        };
        _klinge(n, laut, hoehe);
        return;
      case Handyklang.richtig || Handyklang.gefunden:
        ruheTasten();
        Haptics.medium();
        _klinge('foto', 0.4);
        Klang.instanz.taste(67 + _spiel.gefunden * 4, art: 'klavier', laut: 0.34);
        if (was == Handyklang.gefunden) _klinge('erfolg', 0.35, 1, 900);
        melde(d!.text.isEmpty ? l.handgriff_handyfoto_richtig : d.text);
      case Handyklang.falsch:
        Haptics.light();
        _klinge('regung_glas', 0.26, 0.8);
        melde(d!.text.isEmpty ? l.handgriff_handyfoto_nichts : d.text);
      case Handyklang.nichts:
        Haptics.light();
        _klinge('regung_glas', 0.26, 0.8);
        melde(l.handgriff_handyfoto_nichts);
      case Handyklang.leer:
        melde(l.handgriff_handyfoto_leer);
      case Handyklang.gross:
        melde(l.handgriff_handyfoto_gross);
      case Handyklang.offen:
        melde(l.handgriff_handyfoto_offen);
      case Handyklang.schon:
        melde(l.handgriff_handyfoto_schon);
      case Handyklang.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _beginne();
    final l = L.of(context);
    final (was, d) = _spiel.tipp();
    if (was != null) {
      _hoere(was, d);
    } else if (d != null) {
      melde(_spiel.hilfe == 1 ? l.handgriff_handyfoto_tippzeit : l.handgriff_handyfoto_tippstelle);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final zu = _spiel.fertig, lief = _spiel.spielt, lebt = _spiel.schritt(dt, _hoere);
    if (zu != _spiel.fertig || lief != _spiel.spielt) setState(() {});
    return lebt;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_handyfoto_los)
        : !_gespult
        ? l.handgriff_handyfoto_los
        : s.gefunden == 0
        ? (zeigerSichtbar ? l.handgriff_handyfoto_tasten : l.handgriff_handyfoto_kreis)
        : '';
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_handyfoto_auftrag),
      stand: s.geschafft ? null : '${s.gefunden} / ${s.gesucht.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Handyplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('handyfoto-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('handyfoto-flaeche'), maler: () => _Maler(this), onRad: _rad, onZwei: _zwei),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _HandyfotoState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m.schirm(c, pfad: z._griff == _Griff.bild ? z._pfad : const [], wackel: s.seitFalsch < 0.4 ? math.sin(s.seitFalsch * 46) * (0.4 - s.seitFalsch) : 0);
    final x = s.hilfe > 0 ? s.naechstes : null;
    m
      ..zeitstreifen(c, hier: x == null ? null : (x.von, x.bis), zeit: t)
      ..knoepfe(c, gedrueckt: z._knopf)
      ..funde(c);
    if (x != null && s.hilfe > 1) {
      final (o, g) = HandyfotoSpiel.ort(x.art, s.zeit);
      final q = p.aufSchirm(o);
      if (p.bild.contains(q)) maleTippRing(c, q, t, r: math.max(4, g * p.m * s.nah * 1.3));
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler oldDelegate) => true;
}
