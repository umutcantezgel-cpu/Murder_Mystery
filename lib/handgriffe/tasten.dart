import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/tastuhr.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tasten_spiel.dart';
import 'zustand.dart';

/// Augen zu: eine Uhr mit dem Daumen lesen ([TastenSpiel]).
class UhrErtasten extends StatefulWidget {
  const UhrErtasten({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<UhrErtasten> createState() => _UhrErtastenState();
}

enum _Hand { keine, daumen, lang, kurz }

class _UhrErtastenState extends HandgriffZustand<UhrErtasten> {
  late final _spiel = TastenSpiel(widget.szene);

  /// Für Tests.
  TastenSpiel get spiel => _spiel;
  Tastplan get plan => _plan!;
  Tastplan? _plan;
  ui.Image? _licht;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  _Hand _hand = _Hand.keine;
  bool _begonnen = false, _ende = false;
  double _weg = 0, _tempo = 0;

  @override
  void initState() {
    super.initState();
    // Sie tickt, bevor jemand sie anfasst.
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _licht?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 24;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Tastplan(frei, flaeche), d = math.min(dichte, 2.0), b = p.r * 2.4;
    _zeiger = p.uhr + Offset(0, p.r * 0.5);
    _licht?.dispose();
    _licht = rastere(Size.square(b * einheit * d), (c) {
      c
        ..scale(einheit * d)
        ..translate(b / 2, b / 2);
      Tastbild.werk(c, p.r);
    });
  }

  double _winkel(Offset p) => math.atan2(p.dx - _plan!.kopf.dx, _plan!.kopf.dy - p.dy);

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    final q = _plan!;
    _zeiger = p;
    if ((p - q.uhr).distance < q.r * 1.3) {
      _hand = _Hand.daumen;
      _weg = _tempo = 0;
      _fuehle(p, p);
    } else if ((p - q.kopf).distance < math.max(q.kr * 1.5, q.kr + rand)) {
      _hand = (p - q.kopf).distance < q.kr * 0.46 ? _Hand.kurz : _Hand.lang;
      _stelle(p);
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    if (zeigerSichtbar && _hand == _Hand.keine) return _fuehle(von, p);
    if (_hand == _Hand.daumen) _fuehle(von, p);
    if (_hand == _Hand.lang || _hand == _Hand.kurz) _stelle(p);
  }

  @override
  void lasse(Offset p, {required bool kurz}) => verwerfe();

  @override
  void verwerfe() {
    _hand = _Hand.keine;
    _spiel.hebe();
  }

  void _stelle(Offset p) {
    if ((p - _plan!.kopf).distance < _plan!.kr * 0.08) return;
    if (_hand == _Hand.kurz ? _spiel.stelleKurz(_winkel(p)) : _spiel.stelleLang(_winkel(p))) _gerastet();
  }

  void _gerastet() {
    Haptics.selection();
    Klang.instanz.spiele('stock', laut: 0.2, tonhoehe: 2, spuerbar: false);
    if (!_begonnen) _begonnen = true;
    setState(() {});
    lebe();
  }

  void _fuehle(Offset von, Offset bis) {
    final q = _plan!, weg = (bis - von).distance / q.r;
    _weg += weg;
    final n = math.max(1, (weg / 0.08).ceil());
    for (var i = 1; i <= n; i++) {
      final o = (Offset.lerp(von, bis, i / n)! - q.uhr) / q.r;
      if (o.distance > 1.4) continue;
      for (final was in _spiel.fuehle(o.dx, o.dy, _tempo)) {
        switch (was) {
          case Tastereignis.oben:
            Haptics.medium();
            Klang.instanz
              ..spiele('tippen', laut: 0.6, tonhoehe: 1.5)
              ..spiele('nadel', laut: 0.3, tonhoehe: 1.3);
          case Tastereignis.punkt:
            Haptics.light();
            Klang.instanz.spiele('tippen', laut: 0.5, tonhoehe: 1.2);
          case Tastereignis.kurz:
            Haptics.selection();
            Klang.instanz.spiele('stock', laut: 0.3, tonhoehe: 0.9, spuerbar: false);
          case Tastereignis.lang:
            Haptics.selection();
            Klang.instanz.spiele('stock', laut: 0.25, tonhoehe: 1.6, spuerbar: false);
          case Tastereignis.hastig:
            Haptics.heavy();
            Klang.instanz.spiele('ruettel', laut: 0.4);
            melde(widget.szene.text('hastig', L.of(context).handgriff_tasten_hastig));
            return;
          case _:
        }
      }
    }
  }

  @override
  bool schritt(double dt) {
    if (dt > 0) {
      _tempo += (_weg / dt - _tempo) * 0.35;
      _weg = 0;
    }
    final fertig = _spiel.fertig;
    for (final was in _spiel.schritt(dt)) {
      switch (was) {
        case Tastereignis.tick:
          // Je näher der Daumen an der Mitte ist, desto deutlicher spürt man sie gehen.
          final nah = (1 - (_zeiger - _plan!.uhr).distance / _plan!.r).clamp(0.0, 1.0);
          Klang.instanz.spiele('ticken', laut: 0.12 + (_hand == _Hand.daumen ? 0.4 * nah : 0), spuerbar: false);
        case Tastereignis.neu:
          setState(() {});
          if (_spiel.uhr.vor.isNotEmpty) melde(_spiel.uhr.vor);
        case Tastereignis.geschafft:
          ruheTasten();
        case _:
      }
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _pruefe() {
    final l = L.of(context), was = _spiel.pruefe();
    if (was == null) {
      Haptics.medium();
      Klang.instanz.spiele('knopf', laut: 0.6);
      zeigeEffekt(_plan!.kopf, funkeln: true);
      melde(_spiel.uhr.gut.isEmpty ? null : _spiel.uhr.gut);
    } else {
      Haptics.light();
      Klang.instanz.spiele('ruettel', laut: 0.3);
      melde(switch (was) { 'kurz' => l.handgriff_tasten_falsch_kurz, 'lang' => l.handgriff_tasten_falsch_lang, _ => l.handgriff_tasten_falsch });
    }
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context);
    switch (_spiel.tipp()) {
      case 'oben':
        melde(l.handgriff_tasten_tipp_oben);
      case 'lang':
        melde(l.handgriff_tasten_tipp_lang);
      case 'kurz':
        melde(l.handgriff_tasten_tipp_kurz);
    }
    lebe();
  }

  void _dreh(int um) {
    if (_spiel.stelle(um * _spiel.raster)) _gerastet();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), n = _spiel.uhren.length;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      stand: n > 1 ? '${_spiel.geschafft ? n : _spiel.nr}/$n' : null,
      werkzeuge: _spiel.geschafft
          ? const []
          : [
              HandgriffWerkzeug(l.handgriff_tasten_frueher, Icons.remove_rounded, gewaehlt: false, onTap: () => _dreh(-1)),
              HandgriffWerkzeug(l.handgriff_tasten_spaeter, Icons.add_rounded, gewaehlt: false, onTap: () => _dreh(1)),
            ],
      onTipp: _spiel.imLicht ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_tasten_hilfe),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tasten-fertig'))
          : _spiel.beruehrt && !_spiel.imLicht
          ? HandgriffFertig(l.handgriff_tasten_pruefen, _pruefe, schluessel: const Key('tasten-pruefen'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tasten-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _UhrErtastenState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Tastbild.dunkel(c, z.flaeche, ruhig ? 0 : t);
    Tastbild.uhr(c, p, spiel, z._licht!, t);
    Tastbild.kopf(c, p, spiel, ruhig ? 0 : t, wink: !spiel.beruehrt && spiel.stuecke.any((s) => s.was == 'lang' && s.spur > 0) && z._hand == _Hand.keine);
    if (!spiel.imLicht && (z._hand == _Hand.daumen || z.zeigerSichtbar || !z._begonnen)) Tastbild.daumen(c, z._begonnen ? z._zeiger : p.uhr + Offset(math.sin(t * 0.9) * 0.5, 0.5 + 0.1 * math.cos(t * 1.7)) * p.r, p.r * TastenSpiel.daumen * 1.2, fest: z._hand == _Hand.daumen);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
