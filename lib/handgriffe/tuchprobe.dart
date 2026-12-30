import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/tuchprobe.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tuchprobe_spiel.dart';
import 'zustand.dart';

/// Tücher langsam über eine Hand ziehen, deren Besitzer die Augen zu hat ([TuchSpiel]).
class Tuchprobe extends StatefulWidget {
  const Tuchprobe({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tuchprobe> createState() => _TuchprobeState();
}

class _TuchprobeState extends HandgriffZustand<Tuchprobe> {
  late final _spiel = TuchSpiel(widget.szene);

  /// Für Tests.
  TuchSpiel get spiel => _spiel;
  Tuchplan get plan => _plan!;

  Tuchplan? _plan;
  Tuchmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;

  /// So weit liegt der Finger neben der vorderen Kante.
  Offset? _griff;
  int? _fach;
  bool _gezeigt = false, _ende = false;
  double _raschelt = 0;
  Timer? _anfang;

  String? get _wer => widget.szene.text('wer').isEmpty ? null : widget.szene.text('wer');

  @override
  void initState() {
    super.initState();
    final t = widget.szene.text('anfang');
    if (t.isNotEmpty) _anfang = Timer(const Duration(milliseconds: 500), () => mounted && _spiel.da == null ? melde(t, wer: _wer) : null);
  }

  @override
  void dispose() {
    _anfang?.cancel();
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  /// Wer mit Tasten zieht, zieht langsam.
  @override
  double get tastenTempo => gedrueckt ? 15 * (_plan?.k ?? 1) : 46;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    final p = _plan = Tuchplan(frei, flaeche, _spiel);
    _maler = Tuchmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), palazzo: widget.szene.text('stil') == 'palazzo');
    _spiel.hand = p.hand;
    if (_spiel.da == null) _zeiger = p.faecher.first.center;
  }

  String wort(Tuchgefuehl g, String wie) {
    final l = L.of(context);
    return switch (wie) {
      'warm' => l.handgriff_tuch_warm,
      'kuehl' => l.handgriff_tuch_kuehl,
      'leicht' => l.handgriff_tuch_leicht,
      'schwer' => l.handgriff_tuch_schwer,
      'federn' => l.handgriff_tuch_federn,
      'glatt' => l.handgriff_tuch_glatt,
      'grob' => l.handgriff_tuch_grob,
      'gedreht' => l.handgriff_tuch_gedreht,
      'rippen' => l.handgriff_tuch_rippen,
      'loecher' => l.handgriff_tuch_loecher,
      'flor' => l.handgriff_tuch_flor,
      'flaum' => l.handgriff_tuch_flaum,
      'saum' => l.handgriff_tuch_saum,
      'quaste' => l.handgriff_tuch_quaste,
      'knoten' => l.handgriff_tuch_knoten,
      'bommel' => l.handgriff_tuch_bommel,
      _ => l.handgriff_tuch_bogen,
    };
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final plan = _plan!, s = _spiel;
    _griff = null;
    _fach = null;
    if (s.geschafft) return;
    final i = plan.faecher.indexWhere((f) => f.contains(p));
    if (i >= 0) {
      _fach = i;
    } else if (plan.tisch.contains(p)) {
      if (s.da == null) {
        melde(L.of(context).handgriff_tuch_los);
      } else if (!s.gefuehrt) {
        _griff = s.vorn - plan.lokal(p);
        Haptics.selection();
      }
    } else if (plan.zettel.any((z) => z.contains(p)) && widget.szene.text('anfang').isNotEmpty) {
      melde(widget.szene.text('anfang'), wer: _wer);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    final plan = _plan!, s = _spiel;
    if (_fach case final i? when plan.tisch.contains(p)) {
      // Aus dem Fach auf den Tisch gezogen: Das Tuch hängt schon an der Hand.
      _fach = null;
      _hoere(s.nimm(i, plan.anfang));
      _griff = plan.anfang - plan.lokal(p);
      return;
    }
    if (_griff case final g?) {
      // Am Rand rutscht der Griff mit, sonst müsste man den Weg zurück umsonst gehen.
      final q = plan.lokal(p), o = q + g, z = Offset(o.dx.clamp(plan.anfang.dx - 2, plan.breit + 4), o.dy.clamp(2, plan.tief - 2));
      _griff = z - q;
      s.ziehe(z);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final plan = _plan!;
    if (_fach case final i? when plan.faecher[i].contains(p)) {
      _hoere(_spiel.nimm(i, plan.anfang));
      if (zeigerSichtbar) _zeiger = plan.welt(plan.anfang);
    }
    _griff = null;
    _fach = null;
    setState(() {});
  }

  @override
  void verwerfe() {
    _griff = null;
    _fach = null;
  }

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Tuchding? was) {
    if (was == null) return;
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Tuchding.nimmt:
        Haptics.selection();
        _klinge('hand_tuch', 0.5, s.da!.art.gewicht == 'schwer' ? 0.8 : 1.2);
        if (!_gezeigt) {
          melde(l.handgriff_tuch_zieh);
        } else {
          melde(null);
        }
      case Tuchding.beruehrt:
        _gezeigt = true;
        Haptics.light();
        _klinge('regung_stoff', 0.4, 1.1);
      case Tuchding.gespuert:
        Haptics.light();
        final satz = s.saetze.where((x) => x.gefuehl == s.zuletzt).firstOrNull;
        if (satz != null) Klang.instanz.taste(s.da!.passt(satz) ? 72 + satz.gefuehl.index * 2 : 58, art: 'klavier', laut: 0.3);
      case Tuchding.zuSchnell:
        Haptics.light();
        _klinge('hand_tuch', 0.4, 1.7);
        melde(l.handgriff_tuch_schnell);
      case Tuchding.ganz:
        melde(s.da!.text.isEmpty ? l.handgriff_tuch_weiter : s.da!.text, wer: _wer);
      case Tuchding.gefunden:
        ruheTasten();
        Haptics.medium();
        _klinge('erfolg', 0.4, 1, 300);
        zeigeEffekt(_plan!.welt(_plan!.hand), funkeln: true);
        melde(widget.szene.text('ganz', l.handgriff_tuch_ganz), wer: _wer);
      case Tuchding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    final s = _spiel, l = L.of(context), was = s.tipp(_plan!.anfang);
    if (was != null) {
      _hoere(was);
    } else if (s.hilfe == 1) {
      melde(s.da == s.gesucht ? l.handgriff_tuch_zieh : l.handgriff_tuch_tipp);
    }
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    if (s.liegtAuf && s.tempo > 2 && !s.geschafft) {
      _raschelt -= dt * math.min(2, 0.5 + s.tempo / 16);
      if (_raschelt < 0) {
        _raschelt = 0.42;
        _klinge('regung_stoff', 0.2, s.da!.art.gewicht == 'schwer' ? 0.75 : 1.15);
      }
    }
    final zu = s.fertig;
    s.schritt(dt, _hoere);
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : s.da == null
        ? l.handgriff_tuch_los
        : (_gezeigt ? '' : l.handgriff_tuch_zieh);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_tuch_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Tuchplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tuchprobe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tuchprobe-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TuchprobeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m.tisch(c, t, zuck: s.seitGefuehl < 0.35 && s.da != null ? 1 - s.seitGefuehl / 0.35 : 0);
    if (s.da != null && s.auf < 0 && !z._gezeigt && s.seitDa > 0.6 && !s.gefuehrt) m.bahn(c, t);
    if (s.zuletzt case final g? when s.da != null) m.wort(c, z.wort(g, s.da!.art.wie(g)), s.seitGefuehl);
    for (final x in s.saetze) {
      m.zettel(c, p.zettel[x.nr], x.text, stand: s.da == null ? null : s.stand(s.da!, x), dreh: 0.012 * math.sin(x.nr * 2.7 + 1), neu: s.zuletzt == x.gefuehl ? s.seitGefuehl : 9);
    }
    m.faecher(c, t, (x) => x.name);
    if (s.hilfe == 1) maleTippRing(c, s.da == s.gesucht ? p.welt(s.vorn) : p.faecher[s.gesucht.nr].center, t, r: 7 * p.m);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler oldDelegate) => true;
}
