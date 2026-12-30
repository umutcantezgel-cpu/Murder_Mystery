import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/theke.dart';
import 'einschenken_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Kaffee oder Tee einschenken, eine Tasse für sich und eine für den, der reden soll ([EinschenkSpiel]).
class Einschenken extends StatefulWidget {
  const Einschenken({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Einschenken> createState() => _EinschenkState();
}

class _EinschenkState extends HandgriffZustand<Einschenken> {
  late final _spiel = EinschenkSpiel(widget.szene);

  /// Für Tests.
  EinschenkSpiel get spiel => _spiel;
  Thekenplan? _plan;
  ui.Image? _raum, _kanne;
  Size? _groesse;
  Paint _rand = Paint();

  /// Wie weit der Blick nach rechts gefahren ist.
  double _blick = 0;
  Offset _zeiger = Offset.zero;
  double _ab = 0;

  /// Wo die Tülle gerade ist, und wo es danebenging.
  double _x = 0;
  final _pfuetzen = <({double x, double menge})>[];
  bool _begonnen = false, _ende = false, _haelt = false;

  /// Die Tasse, die ein Tipp gerade füllt.
  int? _hilft;
  double _klang = -1;

  Gefaess get _art => switch (widget.szene.text('gefaess')) { 'glas' => Gefaess.teeglas, 'glaeschen' => Gefaess.glaeschen, _ => Gefaess.becher };
  bool get _tee => widget.szene.text('was') == 'tee';
  bool get _kalt => widget.szene['kalt'] == true;
  Color get _nass => widget.szene.text('was') == 'kakao' ? Theke.kakao : !_tee ? Theke.kaffee : _kalt ? Theke.kalterTee : Theke.tee;
  bool get _glaskanne => widget.szene.text('kanne') == 'glas';
  Color get _farbe => Theke.farben[widget.szene.text('farbe')] ?? Theke.farben['creme']!;
  double get _drehung => -_spiel.neigung * 0.95;

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _raum?.dispose();
    _kanne?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 30;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final alt = _plan;
    _groesse = pixel;
    final p = _plan = Thekenplan(frei, _spiel.tassen.length, _art), d = math.min(dichte, 2.0);
    _x = alt == null ? p.tassen.first.center.dx + 6 * p.m : _x.clamp(p.links, p.rechts);
    _blick = p.blick(_x);
    _zeiger = Offset(_x, p.tuelle);
    _raum?.dispose();
    _kanne?.dispose();
    _rand = Theke.rand(Offset.zero & flaeche, p.platte);
    _raum = rastere(Size((pixel.width + p.ueber * einheit) * d, pixel.height * d), (c) {
      c.scale(einheit * d);
      Theke.raum(c, Size(flaeche.width + p.ueber, flaeche.height), p, ort: widget.szene.text('ort'), tassen: _spiel.tassen, art: _art, farbe: Theke.farben[widget.szene.text('tassen_farbe')] ?? Theke.farben['creme']!, uhr: widget.szene.text('uhr'));
    });
    final m = p.m * einheit * d;
    _kanne = rastere(Size(32 * m, 25 * m), (c) {
      c.translate(1 * m, 7 * m);
      Theke.kanne(c, m, _farbe, glas: _glaskanne);
    });
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _ab = p.dy;
    if (_spiel.geschafft) return;
    _haelt = true;
    _hilft = null;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
  }

  @override
  void bewege(Offset p) {
    final d = p - _zeiger;
    _zeiger = p;
    if (_haelt || zeigerSichtbar) {
      _x = (_x + d.dx * (_plan!.ueber > 0 ? 1.5 : 1)).clamp(_plan!.links, _plan!.rechts);
      if (!zeigerSichtbar) {
        _ab = math.min(_ab, p.dy);
        _spiel.neige((p.dy - _ab) / (15 * _plan!.m));
      }
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    verwerfe();
    final i = kurz && !zeigerSichtbar ? _plan!.bei(p + Offset(_blick, 0), rand * 0.3) : zeigerSichtbar && kurz ? _plan!.unter(_x) : null;
    if (i != null && _spiel.schluck(i)) _schluck();
    lebe();
  }

  @override
  void verwerfe() {
    _haelt = false;
    _spiel.neige(0);
  }

  void _schluck() {
    Haptics.light();
    Klang.instanz.spiele('stock', laut: 0.25, tonhoehe: 1.7);
  }

  @override
  bool schritt(double dt) {
    final l = L.of(context), p = _plan!, fertig = _spiel.fertig;
    // Mit Tasten neigt sie sich, solange man gedrückt hält.
    if (gedrueckt && zeigerSichtbar && _haelt) _spiel.neige(_spiel.neigung + dt * 0.7);
    if (_hilft case final i?) _helfe(i, dt);
    _blick += (p.blick(_x) - _blick) * math.min(1, dt * 7);
    final unter = p.unter(_x - 0.5 * p.m), vorher = _spiel.daneben;
    for (final was in _spiel.schritt(dt, unter: unter)) {
      switch (was) {
        case Einschenkereignis.verschuettet:
          Haptics.medium();
          melde(widget.szene.text('verschuettet', l.handgriff_einschenken_daneben));
        case Einschenkereignis.zuVoll:
          Haptics.medium();
          melde(l.handgriff_einschenken_voll);
        case Einschenkereignis.gut:
          Haptics.light();
          Klang.instanz.spiele('stock', laut: 0.3, tonhoehe: 1.4);
          final t = _spiel.tassen.where((t) => t.gut).reduce((a, b) => a.seit < b.seit ? a : b);
          zeigeEffekt(p.tassen[_spiel.tassen.indexOf(t)].topCenter, funkeln: true);
          melde(t.text.isEmpty ? null : t.text);
        case Einschenkereignis.geschafft:
          _hilft = null;
          ruheTasten();
      }
    }
    if (_spiel.daneben > vorher) _tropft(_spiel.daneben - vorher);
    // Je voller, desto heller klingt es.
    final laut = _spiel.strom < 0.03 ? 0.0 : 0.25 + 0.5 * _spiel.strom, hell = unter == null ? 0.9 : 1.1 + 0.9 * _spiel.tassen[unter].stand;
    if ((laut + hell - _klang).abs() > 0.05) {
      _klang = laut + hell;
      Klang.instanz.dauertoene({if (laut > 0) 'quelle_brunnen': (laut: laut, tonhoehe: hell)});
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return _haelt || _hilft != null || _spiel.strom > 0 || !_spiel.fertig && _spiel.tassen.any((t) => t.stand > 0) || _spiel.fertig && zeit.value < 1e9;
  }

  void _tropft(double menge) {
    final i = _pfuetzen.indexWhere((q) => (q.x - _x).abs() < 5 * _plan!.m);
    if (i < 0) {
      _pfuetzen.add((x: _x, menge: menge));
    } else {
      _pfuetzen[i] = (x: _pfuetzen[i].x, menge: _pfuetzen[i].menge + menge);
    }
  }

  void _helfe(int i, double dt) {
    final t = _spiel.tassen[i], weit = _plan!.tassen[i].center.dx + 0.5 * _plan!.m - _x;
    if (t.gut) {
      _hilft = null;
      return;
    }
    if (t.zuVoll) {
      if (_spiel.schluck(i)) _schluck();
      return;
    }
    if (weit.abs() > 0.4 * _plan!.m) {
      _spiel.neige(0);
      if (_spiel.strom == 0) _x += weit.clamp(-40 * _plan!.m * dt, 40 * _plan!.m * dt);
      return;
    }
    _spiel.neige(t.stand < t.ziel - 0.05 ? 0.66 : 0);
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final i = _spiel.naechste;
    if (i == null || _hilft != null) return;
    _spiel.tipps++;
    _hilft = i;
    melde(L.of(context).handgriff_einschenken_tipp);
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
      meldung: meldung ?? (_begonnen ? null : l.handgriff_einschenken_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('einschenken-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('einschenken-flaeche'), cursor: _haelt ? SystemMouseCursors.grabbing : SystemMouseCursors.grab, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _EinschenkState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value, k = z._kanne!, glatt = Paint()..filterQuality = FilterQuality.medium;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..translate(-z._blick, 0)
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), Rect.fromLTWH(0, 0, z.flaeche.width + p.ueber, z.flaeche.height), glatt);
    for (final q in z._pfuetzen) {
      Theke.pfuetze(c, Offset(q.x, p.platte + 1.2 * m), q.menge, m, z._nass);
    }
    final unter = p.unter(z._x - 0.5 * m), tuelle = Offset(z._x, p.tuelle);
    if (spiel.strom > 0) {
      final unten = unter == null ? p.platte + 1 * m : Theke.hoehe(p.tassen[unter], spiel.tassen[unter].stand);
      Theke.strahl(c, tuelle, unten, spiel.strom, m, z._nass, t);
    }
    for (final (i, r) in p.tassen.indexed) {
      Theke.inhalt(c, r, spiel.tassen[i], z._nass, t, z._art, strom: unter == i ? spiel.strom : 0, kalt: z._kalt);
    }
    c
      ..save()
      ..translate(tuelle.dx, tuelle.dy)
      ..rotate(z._drehung)
      ..drawImageRect(k, Rect.fromLTWH(0, 0, k.width.toDouble(), k.height.toDouble()), Rect.fromLTWH(-1 * m, -7 * m, 32 * m, 25 * m), glatt);
    if (z._glaskanne) Theke.inKanne(c, m, z._drehung, spiel.rest, z._nass);
    c.restore();
    if (!z._begonnen || z.zeigerSichtbar && !spiel.geschafft) {
      // Wo es hinunterlaufen wird.
      final f = Paint()..color = Color.fromRGBO(255, 226, 170, 0.35 + 0.25 * math.sin(t * 4))..strokeWidth = 0.35 * m;
      for (var y = p.tuelle + 2 * m; y < p.platte - 1 * m; y += 2.4 * m) {
        c.drawLine(Offset(z._x - 0.3 * m, y), Offset(z._x - 0.3 * m, y + 1.2 * m), f);
      }
    }
    maleEffekte(c, z.effekte, t);
    c
      ..translate(z._blick, 0)
      ..drawRect(Offset.zero & z.flaeche, z._rand)
      ..restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
