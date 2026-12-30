import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/schreiber.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'kurve_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Den Streifen eines Temperaturschreibers zurückwickeln und Fähnchen an die Stellen stecken,
/// von denen die Zettel erzählen ([KurvenSpiel]).
class KurveLesen extends StatefulWidget {
  const KurveLesen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<KurveLesen> createState() => _KurveLesenState();
}

class _KurveLesenState extends HandgriffZustand<KurveLesen> {
  late final _spiel = KurvenSpiel(widget.szene);

  /// Für Tests.
  KurvenSpiel get spiel => _spiel;
  Schreiberplan get plan => _plan;
  late final _falsch = [for (final f in widget.szene['falsch'] as List? ?? const []) '$f'];
  late Schreiberplan _plan;
  ui.Image? _wand;
  final _zettel = <int, ui.Image>{};
  Size? _groesse;
  double _dichte = 1, _letztes = 0, _gezogenUm = 0, _tempo = 0, _raste = 0;
  bool _begonnen = false, _ende = false;
  int _irrtum = 0;
  Offset _maus = Offset.zero;

  @override
  void dispose() {
    _raeumeAuf();
    _spiel.dispose();
    super.dispose();
  }

  void _raeumeAuf() {
    _wand?.dispose();
    for (final z in _zettel.values) {
      z.dispose();
    }
    _zettel.clear();
  }

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Schreiberplan(frei, flaeche);
    _maus = _plan.papier.center;
    _dichte = math.min(dichte, 2);
    _raeumeAuf();
    _wand = _raster((c) => _spiel.laerm ? Schreiberbild.tisch(c, flaeche, _plan) : Schreiberbild.wand(c, flaeche, _plan));
  }

  ui.Image _raster(void Function(Canvas c) male) => rastere(_groesse! * _dichte, (c) {
    c.scale(einheit * _dichte);
    male(c);
  });

  ui.Image _zettelbild() {
    final i = math.min(_spiel.nummer, _spiel.gesucht.length - 1), nr = _spiel.nummer;
    return _zettel[nr] ??= _raster((c) => Schreiberbild.zettel(c, _plan, _spiel.gesucht[i].text, nr, _spiel.gesucht.length));
  }

  void _beginne() {
    if (!_begonnen) setState(() => _begonnen = true);
  }

  @override
  void druecke(Offset p) {
    _maus = p;
    _letztes = p.dy;
    _gezogenUm = zeit.value;
    _tempo = 0;
    _spiel.halte();
    lebe();
  }

  @override
  void bewege(Offset p) {
    if (zeigerSichtbar && !gedrueckt) {
      // Die Pfeile führen den Zeiger, am Rand läuft das Papier weiter.
      final r = _plan.papier.deflate(9 * _plan.m), y = p.dy.clamp(r.top, r.bottom);
      if (y != p.dy) {
        _beginne();
        _wickle((p.dy - y) / _plan.stunde * 1.4);
      }
      _maus = Offset(p.dx.clamp(_plan.papier.left, _plan.papier.right), y);
      return;
    }
    if (!gedrueckt) {
      _maus = p;
      return;
    }
    final d = (_letztes - p.dy) / _plan.stunde, dt = math.max(zeit.value - _gezogenUm, 1 / 120);
    if (gezogen) {
      _beginne();
      _wickle(d);
      _tempo += (d / dt - _tempo) * 0.5;
      _letztes = p.dy;
      _gezogenUm = zeit.value;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (!kurz) {
      if (zeit.value - _gezogenUm < 0.09) _spiel.stosse(_tempo);
      lebe();
      return;
    }
    if (_spiel.geschafft) return;
    if (_plan.rad.inflate(1.5 * _plan.m).contains(p)) {
      _beginne();
      _spiel.stosse(p.dy < _plan.rad.center.dy ? -3.4 : 3.4);
      lebe();
    } else if (_plan.papier.contains(p)) {
      _stecke(p);
    }
  }

  void _wickle(double stunden) {
    _spiel.ziehe(stunden);
    lebe();
  }

  void _stecke(Offset p) {
    _beginne();
    final h = _plan.h(p.dy, _spiel);
    switch (_spiel.stecke(h)) {
      case Kurvenereignis.gefunden:
        final m = _spiel.zuletzt!;
        Haptics.medium();
        Klang.instanz.spiele('stufe', laut: 0.7);
        zeigeEffekt(Offset(_plan.x(_spiel.wert(m.mitte)), _plan.y(m.mitte, _spiel)), funkeln: true);
        if (_spiel.geschafft) ruheTasten();
        m.gut.isEmpty ? setState(() => meldung = null) : melde(m.gut);
      case Kurvenereignis.anders:
        final m = _spiel.zuletzt!;
        Haptics.light();
        Klang.instanz.spiele('blatt', laut: 0.5);
        zeigeEffekt(p);
        melde(m.text.isEmpty && m.gut.isNotEmpty ? m.gut : L.of(context).handgriff_kurve_anders);
      case Kurvenereignis.daneben:
        Haptics.light();
        Klang.instanz.spiele('blatt', laut: 0.4);
        zeigeEffekt(p);
        melde(_falsch.isEmpty ? L.of(context).handgriff_kurve_anders : _falsch[_irrtum++ % _falsch.length]);
      case Kurvenereignis.nichts:
    }
    lebe();
  }

  @override
  bool taste(KeyEvent e) {
    final d = switch (e.logicalKey) {
      LogicalKeyboardKey.pageDown => 3.0,
      LogicalKeyboardKey.pageUp => -3.0,
      _ => null,
    };
    if (d == null) return false;
    if (e is! KeyUpEvent) {
      _beginne();
      _spiel.stosse(d * 2.6);
      lebe();
    }
    return true;
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig, lebt = _spiel.schritt(dt);
    // Jede Viertelstunde klickt das Rad.
    if ((_spiel.rolle - _raste).abs() > 0.25) {
      _raste = _spiel.rolle;
      Klang.instanz.spiele('rasten', laut: 0.25);
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return lebt || gedrueckt;
  }

  void _tipp() {
    _beginne();
    _spiel.tipp((_plan.papier.center.dy - _plan.nadel) / _plan.stunde);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), j = _spiel.jetzt;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: flaeche.height > flaeche.width * 0.9 ? null : 0.47,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_kurve_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kurve-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: Semantics(
        label: j?.text,
        value: '${_spiel.nummer} / ${_spiel.gesucht.length}',
        child: spielflaeche(
          flaechenKey: const Key('kurve-flaeche'),
          cursor: SystemMouseCursors.click,
          onRad: (d) {
            _beginne();
            _wickle(d / 260);
          },
          maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context)),
        ),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KurveLesenState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    for (final b in [z._wand!, z._zettelbild()]) {
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    }
    Schreiberbild.papier(c, p, spiel, ruhig ? 0.3 : t);
    Schreiberbild.nadel(c, p, spiel, ruhig ? 0 : t);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._maus);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
