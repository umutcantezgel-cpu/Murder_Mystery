import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/fotoleute.dart';
import 'bild/stofflupe.dart';
import 'bild/stoffe.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'stofflupe_spiel.dart';
import 'zustand.dart';

enum _Zug { lupe, glas, bild }

/// Auf einem vergilbten Gruppenbild mit Lupe und blauem Glas die richtigen Leute finden ([StofflupeSpiel]).
class Stofflupe extends StatefulWidget {
  const Stofflupe({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Stofflupe> createState() => _StofflupeState();
}

class _StofflupeState extends HandgriffZustand<Stofflupe> {
  late final _spiel = StofflupeSpiel(widget.szene);

  /// Für Tests.
  StofflupeSpiel get spiel => _spiel;
  Fotoplan get plan => _plan!;

  /// Dorthin sieht die Lupe bei Person [i].
  Offset blick(int i) => _plan!.frei(i, _personen[i].blick);

  Fotoplan? _plan;
  Fotomaler? _maler;
  Stoffe? _stoffe;
  List<Fotoperson> _personen = const [];
  Size? _groesse;

  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  _Zug? _zug;
  bool _begonnen = false, _geschaut = false, _ende = false;
  double _klar = 0, _wieder = 0;
  int? _unter;

  Sprecher? _sprecher(Fotomensch m) => m.wer.isEmpty ? null : widget.leute?.call(m.wer);
  String _name(Fotomensch m) => m.name.isNotEmpty ? m.name : (_sprecher(m)?.name ?? '');

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    _maler?.dispose();
    _stoffe?.dispose();
    for (final p in _personen) {
      p.dispose();
    }
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final p = _plan = Fotoplan(frei, flaeche, _spiel), px = einheit * math.min(dichte, 2.6), st = _stoffe = Stoffe((p.mass * Fotoplan.zoom * px).clamp(5, 11));
    _personen = [for (final m in _spiel.leute) Fotoperson(m, m.look != null ? LookDef.fromJson(m.look!) : _sprecher(m)?.look ?? const LookDef(), st)];
    _maler = Fotomaler(p, _spiel, _personen, st, zettel: widget.szene.text('zettel'), dichte: px);
    _spiel.lege(lupe: p.lupenplatz, glas: p.glasplatz);
    if (!_begonnen) _zeiger = p.lupenplatz;
    if (_spiel.geschafft) _klar = 1;
  }

  Offset _halte(Offset p) {
    final r = Rect.fromLTRB(3, _plan!.bild.top - 2, flaeche.width - 3, _plan!.hoch ? flaeche.height - 6 : flaeche.height - _plan!.r + 1.5);
    return Offset(p.dx.clamp(r.left, r.right), p.dy.clamp(r.top, r.bottom));
  }

  bool anDerLupe(Offset p) {
    final d = p - _spiel.lupe;
    if (d.distance < _plan!.r + 0.8) return true;
    // Der Griff.
    final l = d.dx * math.cos(0.78) + d.dy * math.sin(0.78), q = -d.dx * math.sin(0.78) + d.dy * math.cos(0.78);
    return l > 0 && l < _plan!.r + 15 && q.abs() < 3.2;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    if (anDerLupe(p)) {
      _zug = _Zug.lupe;
      _griff = _spiel.lupe - p;
    } else if (_maler!.glasfeld(_spiel.glas).inflate(1.4).contains(p)) {
      _zug = _Zug.glas;
      _griff = _spiel.glas - p;
    } else {
      _zug = _Zug.bild;
      // Unter dem Finger sieht man nichts, also bleibt die Lupe darüber.
      _griff = finger ? Offset(0, -_plan!.r - 1) : Offset.zero;
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt || !gezogen || _zug == null || _spiel.geschafft) return;
    lebe();
    if (_zug == _Zug.glas) {
      _spiel.glasNach(_halte(p + _griff), gleich: true);
    } else {
      _spiel.lupeNach(_halte(p + _griff), gleich: _zug == _Zug.lupe);
      _schau();
    }
  }

  void _schau() {
    if (_geschaut) return;
    setState(() => _geschaut = true);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final z = _zug, s = _spiel, plan = _plan!;
    _zug = null;
    if (!kurz || z == null || s.geschafft) return;
    switch (z) {
      case _Zug.glas:
        _hoere(s.glasTippen());
      case _Zug.lupe:
        if ((p - s.lupe).distance > plan.r) return;
        final i = plan.bei(Fotoplan.durch(p, s.lupe));
        if (i != null) _hoere(s.kreiseEin(s.leute[i]));
      case _Zug.bild:
        final i = plan.bei(p);
        s.lupeNach(_halte(i == null ? p : blick(i)));
        _schau();
        _hoere(Lupending.gleitet);
    }
    setState(() {});
  }

  @override
  void verwerfe() => _zug = null;

  void _hoere(Lupending? was) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel, m = s.zuletzt;
    void klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => k.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);
    switch (was) {
      case Lupending.gleitet:
        klinge('regung_glas', 0.25, 1.1);
        return;
      case Lupending.glasDrunter:
        Haptics.selection();
        klinge('regung_glas', 0.5, 1.3);
        klinge('rasten', 0.25, 1.4, 160);
      case Lupending.glasWeg:
        klinge('regung_glas', 0.35, 0.95);
      case Lupending.richtig || Lupending.alle:
        Haptics.medium();
        klinge('buntstift', 0.6);
        k.taste(was == Lupending.alle ? 76 : 71, art: 'klavier', laut: 0.4, nach: const Duration(milliseconds: 620));
        if (was == Lupending.alle) {
          klinge('erfolg', 0.35, 1, 1300);
          ruheTasten();
          s
            ..lupeNach(_plan!.lupenplatz)
            ..glasNach(_plan!.glasplatz);
        }
        final eigen = m?.text ?? '';
        melde(eigen.isNotEmpty ? eigen : (was == Lupending.alle ? szene.text('ganz', l.handgriff_stofflupe_ganz) : l.handgriff_stofflupe_richtig));
      case Lupending.falsch:
        Haptics.light();
        klinge('buntstift', 0.5, 0.92);
        klinge('hand_tuch', 0.35, 1.2, 1250);
        final ziel = s.ziele.firstOrNull;
        melde(m!.text.isNotEmpty ? m.text : (ziel != null && m.stoff != ziel.stoff ? l.handgriff_stofflupe_stoff : l.handgriff_stofflupe_farbe));
      case Lupending.schon:
        melde(l.handgriff_stofflupe_schon);
      case Lupending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final s = _spiel, was = s.tipp(), n = s.naechster;
    if (was != null) {
      _hoere(was);
    } else if (n != null && s.kreis == null) {
      if (!s.drunter) _hoere(s.glasTippen());
      if (s.hilfe == 1) {
        melde(L.of(context).handgriff_stofflupe_tipp);
      } else {
        final i = s.leute.indexOf(n);
        s.lupeNach(_halte(blick(i)));
        melde(L.of(context).handgriff_stofflupe_hier);
      }
      _schau();
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final zu = s.fertig;
    s.schritt(dt, _hoere);
    if (s.geschafft && s.seit > StofflupeSpiel.zieht) _klar = math.min(1, _klar + dt / 1.1);
    final i = (s.lupe - s.lupeHin).distance < 4 && !s.geschafft ? p.bei(s.lupe) : null;
    if (i != _unter) {
      _unter = i;
      _wieder = 0;
    }
    _wieder += dt;
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft ? '' : (!_begonnen ? widget.szene.text('anfang', l.handgriff_stofflupe_los) : (s.gefunden == 0 && s.tipps == 0 ? (_geschaut ? l.handgriff_stofflupe_kreis : l.handgriff_stofflupe_los) : ''));
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_stofflupe_auftrag),
      stand: s.geschafft || s.ziele.length == 1 ? null : '${s.gefunden} / ${s.ziele.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Fotoplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('stofflupe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('stofflupe-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _StofflupeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    void kringel(Canvas c) {
      for (final (i, w) in s.leute.indexed) {
        if (w == s.kreis) {
          m.kringel(c, i, s.seitKreis / StofflupeSpiel.zieht, blass: w.gesucht ? 1 : ((StofflupeSpiel.bleibt - s.seitKreis) / 0.5).clamp(0, 1));
        } else if (w.eingekreist) {
          m.kringel(c, i, 1);
        }
      }
    }

    final tisch = m.tischbild;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(tisch, Rect.fromLTWH(0, 0, tisch.width.toDouble(), tisch.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = ui.FilterQuality.medium);
    m.bild(c, klar: Curves.easeInOut.transform(z._klar), von: s.zuletzt == null ? p.bild.center : p.umriss(math.max(0, s.leute.indexOf(s.zuletzt!))).center);
    kringel(c);
    m.glas(c, s.glas);
    m.lupe(c, s.lupe, s.glas, klar: z._klar, dazu: kringel);
    if (z._unter case final i? when z._wieder > 0.12) m.schild(c, s.lupe, z._name(s.leute[i]));
    if (!s.geschafft) {
      if (!z._begonnen) maleTippRing(c, s.lupe, t, r: p.r + 1);
      if (s.hilfe == 2 && s.naechster != null) maleTippRing(c, s.lupe, t, r: p.r * 0.6);
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
