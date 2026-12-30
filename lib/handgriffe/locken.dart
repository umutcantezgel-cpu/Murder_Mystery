import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/pfade.dart';
import 'aufgabe.dart';
import 'bild/ferkel.dart';
import 'bild/pfauenhof.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'locken_spiel.dart';
import 'rahmen.dart';

/// Eine Schildkröte mit Löwenzahn ans Ziel locken ([LockenSpiel]). Man tippt auf
/// eine freie Stelle und legt ein Blatt hin; sieht sie es, läuft sie los. Sie
/// läuft langsam. Das gehört dazu.
class Locken extends StatefulWidget {
  const Locken({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Locken> createState() => _LockenState();
}

enum _Tun { sitzt, laeuft, frisst, getragen }

class _LockenState extends AufgabeZustand<Locken> {
  late final LockenSpiel _spiel = LockenSpiel(widget.szene)..uebernimm(widget.vorher);
  late final String _name = szene.text('name', 'Albert'), _tier = szene.text('tier', 'schildkroete');
  late final bool _schwein = _tier == 'schwein', _pfau = _tier == 'pfau';
  _Feldbild? _bild;

  _Tun _tut = _Tun.sitzt;

  /// Unterwegs: alle Felder vom Start an und wie viele davon geschafft sind.
  List<int> _weg = const [];
  double _weit = 0, _uhr = 0, _band = 0;
  int? _beere, _hin;

  /// Wohin sie schaut, in Richtungen von [LockenSpiel.richtungen]; gedreht wird in Ruhe.
  double _winkel = 0;
  int _marke = -1;
  bool _tastatur = false;
  VoidCallback? _danach;

  static const _biss = 1.1, _trage = 0.9;

  /// Ein Schwein hat es eiliger. Ein Pfau hat es auch eilig, zeigt es aber nicht.
  double get _tempo => _schwein ? 4.2 : (_pfau ? 3.2 : 2.3);

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get richtig => _spiel.amZiel;
  @override
  bool get beschaeftigt => _tut != _Tun.sitzt;
  @override
  String anleitung(L l) => l.handgriff_locken_hilfe(_tier, _name);
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  @override
  void feiere(VoidCallback danach) {
    _danach = danach;
    Haptics.heavy();
    Klang.instanz.spiele(_schwein ? 'hand_tuch' : (_pfau ? 'regung_seide' : 'faden_reisst'), laut: _pfau ? 1 : 0.6);
    lebe();
  }

  @override
  String? hilf(L l) {
    if (_tut != _Tun.sitzt) return null;
    final weg = _spiel.weg();
    // Von hier geht es nicht mehr, oder es reicht nicht: noch einmal von vorn.
    if (weg == null || weg.length > _spiel.hand + _spiel.liegt.length) {
      setState(_spiel.vonVorn);
      return l.handgriff_locken_neu(_name);
    }
    for (final f in [..._spiel.liegt]) {
      _spiel.nimm(f);
    }
    _spiel.lege(weg.first);
    _los();
    return l.handgriff_locken_tipp(_tier, _name);
  }

  void _los() {
    final hin = _spiel.lockt;
    if (hin == null) return;
    final (weg, beere) = _spiel.lauf(_spiel.platz, hin);
    _weg = [_spiel.platz, ...weg];
    _weit = 0;
    _hin = hin;
    _beere = beere;
    _tut = _Tun.laeuft;
    if (ruhig) _weit = _weg.length - 1.0;
    lebe();
  }

  static double _dreh(double von, double nach) {
    final d = (nach - von + math.pi) % (2 * math.pi) - math.pi;
    return von + d;
  }

  @override
  bool takt(double dt) {
    if (ende) {
      if (_band == 1) return false;
      _band = ruhig ? 1 : math.min(1, _band + dt / (_pfau ? 1.7 : 0.9));
      if (_band == 1) _danach?.call();
      return true;
    }
    switch (_tut) {
      case _Tun.sitzt:
        return false;
      case _Tun.laeuft:
        final i = _weit.floor().clamp(0, _weg.length - 2);
        final (ax, ay) = _spiel.ort(_weg[i]);
        final (bx, by) = _spiel.ort(_weg[i + 1]);
        final ziel = _dreh(_winkel, math.atan2((by - ay).toDouble(), (bx - ax).toDouble()));
        final rest = ziel - _winkel;
        if (rest.abs() > 0.5 && !ruhig) {
          // Erst drehen, dann gehen.
          _winkel += rest.sign * math.min(rest.abs(), dt * 4.6);
          _uhr += dt;
          return true;
        }
        _winkel = ruhig ? ziel : _winkel + rest * math.min(1, dt * 9);
        final vor = _weit.floor();
        _weit = math.min(_weg.length - 1.0, _weit + dt * _tempo);
        _uhr += dt;
        if (_weit.floor() != vor) Klang.instanz.spiele(_schwein || _pfau ? 'schritt_stein' : 'schritt_gras', laut: 0.16);
        if (_weit < _weg.length - 1) return true;
        _angekommen();
        return true;
      case _Tun.frisst:
        _uhr += dt;
        if (_uhr < _biss && !ruhig) return true;
        if (_beere != null) {
          _tut = _Tun.getragen;
          _uhr = 0;
          return true;
        }
        _tut = _Tun.sitzt;
        _nachher();
        return true;
      case _Tun.getragen:
        _uhr += dt;
        if (_uhr < _trage && !ruhig) return true;
        _tut = _Tun.sitzt;
        // Das Blatt hat sie nicht angerührt.
        if (_hin case final h?) _spiel.nimm(h);
        _beere = null;
        merke();
        return true;
    }
  }

  void _angekommen() {
    if (_beere != null) {
      fehler++;
      _tut = _Tun.frisst;
      _uhr = 0;
      Klang.instanz.spiele('pech', laut: 0.5);
      melde(L.of(context).handgriff_locken_beere(_tier, _name), sekunden: 7);
      return;
    }
    _spiel
      ..platz = _weg.last
      ..liegt.remove(_weg.last);
    if (_spiel.amZiel) {
      _tut = _Tun.sitzt;
      merke();
      return pruefe();
    }
    _tut = _Tun.frisst;
    _uhr = 0;
    Klang.instanz.spiele('hand_schmatzt', laut: 0.8);
    Haptics.light();
    merke();
  }

  /// Nach dem Bissen: Liegt noch etwas in Sicht, geht es weiter. Ist alles verbraucht, von vorn.
  void _nachher() {
    if (_spiel.lockt != null) return _los();
    if (_spiel.hand > 0 || _spiel.liegt.isNotEmpty) return;
    fehler++;
    _spiel.vonVorn();
    merke();
    melde(L.of(context).handgriff_locken_neu(_name), sekunden: 8);
  }

  void _tippe(int f) {
    if (ende) return;
    final l = L.of(context);
    if (_tut != _Tun.sitzt) return melde(l.handgriff_locken_eilt(_name), sekunden: 3);
    if (_spiel.liegt.contains(f)) {
      setState(() => _spiel.nimm(f));
      Klang.instanz.spiele('hand_loewenzahn', laut: 0.6, tonhoehe: 1.15);
      melde(null);
      return merke();
    }
    if (!_spiel.darf(f)) return;
    setState(() => _spiel.lege(f));
    Klang.instanz.spiele('hand_loewenzahn', laut: 0.9);
    Haptics.medium();
    melde(_spiel.lockt == null ? l.handgriff_locken_blind(_tier, _name) : null);
    merke();
    _los();
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey, b = _bild;
    if (b == null) return false;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      var (x, y) = _spiel.ort(_marke < 0 ? _spiel.platz : _marke);
      final d = switch (k) { LogicalKeyboardKey.arrowRight => (1, 0), LogicalKeyboardKey.arrowLeft => (-1, 0), LogicalKeyboardKey.arrowDown => (0, 1), _ => (0, -1) };
      x = (x + (b.quer ? d.$2 : d.$1)).clamp(0, _spiel.breite - 1);
      y = (y + (b.quer ? d.$1 : d.$2)).clamp(0, _spiel.hoehe - 1);
      setState(() {
        _tastatur = true;
        _marke = _spiel.feld(x, y);
      });
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent && _marke >= 0) _tippe(_marke);
      return true;
    }
    return false;
  }

  /// Wo sie gerade ist, in Feldern.
  Offset _wo() {
    Offset o(int f) {
      final (x, y) = _spiel.ort(f);
      return Offset(x.toDouble(), y.toDouble());
    }

    switch (_tut) {
      case _Tun.sitzt:
        return o(_spiel.platz);
      case _Tun.frisst when _beere == null:
        return o(_spiel.platz);
      case _Tun.getragen:
        return Offset.lerp(o(_weg.last), o(_spiel.platz), Curves.easeInOut.transform((_uhr / _trage).clamp(0, 1)))!;
      case _:
        final i = _weit.floor().clamp(0, _weg.length - 2);
        return Offset.lerp(o(_weg[i]), o(_weg[i + 1]), _weit - i)!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_locken_rest(_tier, _spiel.hand),
      onZurueck: onZurueck,
      onTipp: ende || _tut != _Tun.sitzt ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      werkzeuge: [
        HandgriffWerkzeug(l.handgriff_locken_vorn, Icons.replay_rounded, gewaehlt: false, onTap: () {
          if (ende || _tut != _Tun.sitzt) return;
          setState(_spiel.vonVorn);
          merke();
        }),
      ],
      meldung: meldung ?? (_spiel.platz == _spiel.start && _spiel.liegt.isEmpty && _tut == _Tun.sitzt ? l.handgriff_locken_hilfe(_tier, _name) : null),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context);
          final frei = Rect.fromLTRB(10, polster.top + HandgriffRahmen.oben, s.width - 10, math.max(polster.top + HandgriffRahmen.oben + 200, s.height - polster.bottom - HandgriffRahmen.unten - 38));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = _Feldbild(_spiel, s, frei, math.min(MediaQuery.devicePixelRatioOf(context), 2), schwein: _schwein, pfau: _pfau);
          }
          final b = _bild!;
          final sicht = {if (_tut == _Tun.sitzt && !ende) for (var r = 0; r < 4; r++) ..._spiel.blick(_spiel.platz, r)};
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (d) {
                  final f = b.feldBei(d.localPosition);
                  if (_tastatur) setState(() => _tastatur = false);
                  if (f != null) _tippe(f);
                },
                child: CustomPaint(
                  painter: _LockMaler(
                    b,
                    wo: _wo(),
                    winkel: _winkel,
                    phase: _tut == _Tun.laeuft ? _uhr * (_schwein ? 2.6 : (_pfau ? 1.8 : 1.5)) : 0,
                    // Vor einer Taube schlägt er ein Rad, vor dem Spiegel erst recht.
                    rad: !_pfau ? 0 : (ende ? ((_band - 0.4) / 0.6).clamp(0.0, 1.0) : (_beere != null && _tut == _Tun.frisst ? (_uhr / 0.6).clamp(0.0, 1.0) : (_tut == _Tun.getragen ? 1 - (_uhr / _trage).clamp(0.0, 1.0) : 0.0))),
                    kopf: switch (_tut) { _Tun.frisst => 0.75 + 0.25 * math.sin(_uhr * 14), _Tun.getragen => 0.1, _ => 1 },
                    hoch: _tut == _Tun.getragen ? math.sin((_uhr / _trage).clamp(0, 1) * math.pi) : 0,
                    sicht: sicht,
                    liegt: [..._spiel.liegt],
                    marke: _tastatur ? _marke : -1,
                    band: _band,
                  ),
                ),
              ),
              // Für Bildschirmleser: nur die Stellen, die sie von hier aus sieht.
              for (final f in sicht)
                if (_spiel.frei(f))
                  Positioned.fromRect(
                    key: ValueKey('feld-$f'),
                    rect: b.kachel(f),
                    child: Semantics(
                      container: true,
                      button: true,
                      label: l.handgriff_locken_feld(_tier, _spiel.ort(f).$2 + 1, _spiel.ort(f).$1 + 1),
                      onTap: () => _tippe(f),
                      child: const IgnorePointer(child: SizedBox.expand()),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Maße des Feldes und alles, was stehen bleibt, einmal gerastert.
class _Feldbild {
  _Feldbild(this.spiel, this.pixel, this.frei, double dichte, {this.schwein = false, this.pfau = false}) {
    // Auf breiten Bildschirmen liegt das Feld auf der Seite.
    quer = (frei.width > frei.height) == (spiel.hoehe > spiel.breite);
    final b = quer ? spiel.hoehe : spiel.breite, h = quer ? spiel.breite : spiel.hoehe;
    k = math.min(math.min(frei.width / b, frei.height / h), 78);
    feld = Rect.fromCenter(center: frei.center, width: k * b, height: k * h);
    grund = rastere(pixel * dichte, (c) {
      c.scale(dichte);
      if (schwein) {
        maleKesselboden(c, Offset.zero & pixel, k, 31);
        _maleKesselhaus(c);
        return;
      }
      if (pfau) {
        maleHofboden(c, Offset.zero & pixel, k, 37);
        _maleHof(c);
        return;
      }
      const u = 6.0;
      c
        ..save()
        ..scale(u);
      Untergrund(c, pixel / u, 23, farbe: const Color(0xFF46652E)).male('gras');
      c.restore();
      _male(c);
      c.drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(feld.center, pixel.longestSide * 0.7, const [Color(0x00000000), Color(0x22060A04), Color(0xCC040602)], const [0, 0.52, 1]));
    });
  }

  final LockenSpiel spiel;
  final Size pixel;
  final Rect frei;

  /// Trüffel hinter den Kohlen statt der Schildkröte im Gras.
  final bool schwein;

  /// Ein Pfau im nächtlichen Hof: Kübel, Dornen, Wasser, und die Tauben lenken ab.
  final bool pfau;
  late final bool quer;
  late final double k;
  late final Rect feld;
  late final ui.Image grund;

  /// Mitte eines Feldes, auch zwischen zweien.
  Offset punkt(double x, double y) => feld.topLeft + (quer ? Offset(y + 0.5, x + 0.5) : Offset(x + 0.5, y + 0.5)) * k;
  Offset mitte(int f) {
    final (x, y) = spiel.ort(f);
    return punkt(x.toDouble(), y.toDouble());
  }

  Rect kachel(int f) => Rect.fromCenter(center: mitte(f), width: k, height: k);
  int? feldBei(Offset o) {
    if (!feld.contains(o)) return null;
    final d = (o - feld.topLeft) / k, a = d.dx.floor(), b = d.dy.floor();
    final (x, y) = quer ? (b, a) : (a, b);
    return x < 0 || y < 0 || x >= spiel.breite || y >= spiel.hoehe ? null : spiel.feld(x, y);
  }

  /// Malt um die Mitte eines Feldes, das dabei zehn Einheiten breit ist.
  void bei(Canvas c, Offset m, int samen, void Function(Stift s) male, {double gross = 1, double winkel = 0}) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(winkel)
      ..scale(k / 10 * gross);
    male(Stift(c, samen));
    c.restore();
  }

  void _maleKesselhaus(Canvas c) {
    for (var f = 0; f < spiel.felder; f++) {
      final (x, y) = spiel.ort(f);
      if ((x + y).isEven) c.drawRect(kachel(f), Paint()..color = const Color(0x0EFFE0B0));
      if (spiel.ziel(f)) bei(c, mitte(f), 5, maleKissen, gross: 1.06);
    }
    c.drawRect(feld.inflate(1), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x44E8C49A));
    for (var f = 0; f < spiel.felder; f++) {
      final samen = f * 7 + 3;
      switch (spiel.was(f)) {
        case 'n':
          bei(c, mitte(f), samen, maleGlut);
        case 's':
          bei(c, mitte(f), samen, maleKohlen);
        case 'b' || 'w':
          bei(c, mitte(f), samen, maleBretterstapel);
        case 'e':
          bei(c, mitte(f), samen, maleKartoffelschuessel, gross: 1.04);
      }
    }
    // Beim Kissen ist es warm und hell, hinter den Kohlen dunkel.
    final z = mitte([for (var f = 0; f < spiel.felder; f++) if (spiel.ziel(f)) f].first);
    c
      ..drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(z, pixel.longestSide * 0.62, const [Color(0x55FFA048), Color(0x22FF8A3A), Color(0x00FF8A3A)], const [0, 0.45, 1]))
      ..drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(Offset.lerp(z, feld.center, 0.7)!, pixel.longestSide * 0.72, const [Color(0x00000000), Color(0x33100804), Color(0xDD080402)], const [0, 0.5, 1]));
  }

  void _maleHof(Canvas c) {
    for (var f = 0; f < spiel.felder; f++) {
      final (x, y) = spiel.ort(f);
      if ((x + y).isEven) c.drawRect(kachel(f), Paint()..color = const Color(0x12D8E6FF));
      if (spiel.ziel(f)) bei(c, mitte(f), 5, maleHofspiegel, gross: 1.04);
    }
    c.drawRect(feld.inflate(1), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x44C8D8F0));
    final wasser = [for (var f = 0; f < spiel.felder; f++) if (spiel.was(f) == 'w') f];
    if (wasser.isNotEmpty) {
      var p = Path();
      for (final f in wasser) {
        p = verschneide(PathOperation.union, p, Path()..addRRect(RRect.fromRectAndRadius(kachel(f).inflate(k * 0.02), Radius.circular(k * 0.36))));
      }
      maleHoflache(c, p, k);
    }
    for (var f = 0; f < spiel.felder; f++) {
      final samen = f * 7 + 3;
      switch (spiel.was(f)) {
        case 'n':
          bei(c, mitte(f), samen, maleDornen);
        case 's':
          bei(c, mitte(f), samen, maleOrangenkuebel, gross: 1.02);
        case 'b':
          bei(c, mitte(f), samen, maleHofbank);
        case 'e':
          bei(c, mitte(f), samen, maleHoftaube, gross: 1.15, winkel: (f % 4) * 1.57);
      }
    }
    // Aus den Fenstern fällt warmes Licht, beim Spiegel am meisten.
    final z = mitte([for (var f = 0; f < spiel.felder; f++) if (spiel.ziel(f)) f].first);
    c
      ..drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(z, pixel.longestSide * 0.5, const [Color(0x4AFFC26A), Color(0x1EFFB050), Color(0x00FFB050)], const [0, 0.45, 1]))
      ..drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(feld.center, pixel.longestSide * 0.72, const [Color(0x00000000), Color(0x33060A18), Color(0xDD04060E)], const [0, 0.5, 1]));
  }

  void _male(Canvas c) {
    // Gemäht wie auf einem Sportplatz: jede zweite Bahn etwas heller.
    for (var f = 0; f < spiel.felder; f++) {
      final (x, y) = spiel.ort(f);
      c.drawRect(kachel(f), Paint()..color = (x + y).isEven ? const Color(0x14FFFFE0) : const Color(0x12000000));
    }
    c.drawRect(feld.inflate(1), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x55E9E4C8));
    // Wasser hängt zusammen.
    final wasser = [for (var f = 0; f < spiel.felder; f++) if (spiel.was(f) == 'w') f];
    if (wasser.isNotEmpty) {
      var p = Path();
      for (final f in wasser) {
        p = verschneide(PathOperation.union, p, Path()..addRRect(RRect.fromRectAndRadius(kachel(f).inflate(k * 0.02), Radius.circular(k * 0.36))));
      }
      final r = p.getBounds();
      c
        ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = k * 0.2..color = const Color(0xFF8D897D))
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF6FA6AB), Color(0xFF2D5A64)]))
        ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = k * 0.05..color = const Color(0x66203A3C));
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCenter(center: r.center, width: r.width * (0.3 + i * 0.2), height: r.height * (0.3 + i * 0.2)), 3.4, 1.4, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = const Color(0x77FFFFFF));
      }
    }
    for (var f = 0; f < spiel.felder; f++) {
      final m = mitte(f), samen = f * 7 + 3;
      switch (spiel.was(f)) {
        case 'n':
          bei(c, m, samen, _nesseln);
        case 's':
          bei(c, m, samen, (s) {
            final grau = ton(const Color(0xFF8E8A7F), s.z.zwischen(-0.14, 0.12));
            s
              ..koerper(s.klecks(Offset(s.z.zwischen(-0.6, 0.6), s.z.zwischen(-0.4, 0.4)), 3.7, 3.1, ecken: 9, unruhe: 0.14), grau, h: 0.7, glanz: 0.24, tief: 0.34)
              ..koerper(s.klecks(Offset(s.z.zwischen(1.6, 2.6), s.z.zwischen(1.7, 2.7)), 1.3, 1, ecken: 8), ton(grau, -0.1), h: 0.35);
          });
        case 'b':
          bei(c, m, samen, (s) {
            s
              ..koerper(eckPfad(Offset.zero, 9.6, 9.2, 0.6), const Color(0xFF7A5836), h: 0.5)
              ..koerper(eckPfad(Offset.zero, 8.2, 7.8, 0.3), const Color(0xFF3B281A), h: 0.1);
            s.koernung(eckPfad(Offset.zero, 8, 7.6), 70, const Color(0xFF6A4C32), const Color(0xFF20140C), r: 0.16);
            for (final (x, y) in const [(-2.3, -2.0), (0.4, -2.2), (2.7, -1.9), (-2.4, 1.6), (0.2, 1.9), (2.6, 1.7)]) {
              for (final w in const [-2.4, -0.7, 0.8, 2.3]) {
                s.koerper(gedreht(ovalPfad(const Offset(0.7, 0), 1.5, 0.8), w, Offset(x, y)), const Color(0xFF6FA04A), h: 0.12, kante: 0.04);
              }
            }
          });
        case 'e':
          bei(c, m, samen, fundstuecke['erdbeere']!.male, gross: 1.1);
      }
    }
  }

  static void _nesseln(Stift s) {
    for (var i = 0; i < 8; i++) {
      final m = Offset(-3.4 + (i % 3) * 3.3 + s.z.zwischen(-0.9, 0.9), -3.2 + (i ~/ 3) * 3.2 + s.z.zwischen(-0.8, 0.8)), f = ton(const Color(0xFF3F6B34), s.z.zwischen(-0.2, 0.12)), w0 = s.z.zwischen(0, 1.5);
      for (final (lang, breit, dreh, hell) in const [(2.7, 1.5, 0.0, -0.1), (2.0, 1.2, 0.785, 0.06), (1.2, 0.8, 0.3, 0.22)]) {
        for (var q = 0; q < 4; q++) {
          final w = w0 + dreh + q * math.pi / 2;
          s.koerper(gedreht(Path()..moveTo(0, 0)..quadraticBezierTo(lang * 0.35, -breit * 0.62, lang, 0)..quadraticBezierTo(lang * 0.35, breit * 0.62, 0, 0)..close(), w, m), ton(f, hell), h: 0.2, kante: 0.05);
        }
      }
      s.kreis(m, 0.3, const Color(0xFFB4C27E));
    }
  }

  void dispose() => grund.dispose();
}

class _LockMaler extends CustomPainter {
  _LockMaler(this.b, {required this.wo, required this.winkel, required this.phase, required this.kopf, required this.hoch, required this.sicht, required this.liegt, required this.marke, required this.band, this.rad = 0});

  final _Feldbild b;
  final Offset wo;
  final double winkel, phase, kopf, hoch, band, rad;
  final Set<int> sicht;
  final List<int> liegt;
  final int marke;

  @override
  void paint(Canvas c, Size size) {
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    final k = b.k;
    // Wohin sie schaut.
    for (final f in sicht) {
      if (b.spiel.frei(f) && !liegt.contains(f)) c.drawCircle(b.mitte(f), k * 0.09, Paint()..color = const Color(0x99FFF3B0));
    }
    if (!b.schwein && !b.pfau) _zielband(c);
    for (final f in liegt) {
      b.bei(c, b.mitte(f), f, b.schwein ? maleSchiefePraline : b.pfau ? maleKrapfenstueck : fundstuecke['loewenzahn']!.male, gross: 0.95);
    }
    if (marke >= 0) {
      c.drawRRect(RRect.fromRectAndRadius(b.kachel(marke).deflate(2), Radius.circular(k * 0.16)), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFF3EAD6));
    }
    final w = b.quer ? math.pi / 2 - winkel : winkel;
    b.bei(c, b.punkt(wo.dx, wo.dy).translate(0, -hoch * k * 0.7), 5, (s) => b.schwein ? maleFerkel(s, phase: phase, kopf: kopf) : b.pfau ? malePfau(s, phase: phase, kopf: kopf, rad: rad) : maleSchildkroete(s, phase: phase, kopf: kopf), gross: (b.schwein ? 1.3 : (b.pfau ? 1.6 + 0.3 * rad : 1.22)) + hoch * 0.25, winkel: b.pfau && band > 0 ? ui.lerpDouble((w + math.pi) % (2 * math.pi) - math.pi, -math.pi / 2, Curves.easeInOut.transform((band * 2).clamp(0.0, 1.0)))! : w);
  }

  /// Zwei Pfosten und ein rot-weißes Band, das reißt, wenn sie da ist.
  void _zielband(Canvas c) {
    final k = b.k;
    for (var f = 0; f < b.spiel.felder; f++) {
      if (!b.spiel.ziel(f)) continue;
      final r = b.kachel(f), links = r.topLeft + Offset(k * 0.08, k * 0.12), rechts = r.topRight + Offset(-k * 0.08, k * 0.12), unten = Offset(0, k * 0.78);
      c.drawRRect(RRect.fromRectAndRadius(r.deflate(k * 0.04), Radius.circular(k * 0.1)), Paint()..color = const Color(0x33FFF3B0));
      const n = 8;
      for (final seite in const [0.0, 1.0]) {
        // Nach dem Riss klappt jede Hälfte an ihrem Pfosten herunter.
        final fest = seite == 0 ? links : rechts, w = band * 1.35 * (seite == 0 ? 1 : -1);
        c
          ..save()
          ..translate(fest.dx, fest.dy)
          ..rotate(w);
        for (var i = 0; i < n / 2; i++) {
          final b0 = (rechts.dx - links.dx) / n, x = seite == 0 ? i * b0 : -(i + 1) * b0;
          c.drawRect(Rect.fromLTWH(x, -k * 0.06, b0 + 0.5, k * 0.13), Paint()..color = (i + (seite == 0 ? 0 : 1)).isEven ? const Color(0xFFC8242C) : const Color(0xFFF6F0E4));
        }
        c.restore();
      }
      for (final p in [links, rechts, links + unten, rechts + unten]) {
        c
          ..drawCircle(p + const Offset(1.5, 2), k * 0.09, Paint()..color = const Color(0x66000000))
          ..drawCircle(p, k * 0.085, Paint()..color = const Color(0xFF8A6238))
          ..drawCircle(p, k * 0.045, Paint()..color = const Color(0xFFC79A62));
      }
    }
  }

  @override
  bool shouldRepaint(_LockMaler alt) =>
      alt.b != b || alt.wo != wo || alt.winkel != winkel || alt.phase != phase || alt.kopf != kopf || alt.hoch != hoch || alt.band != band || alt.rad != rad || alt.marke != marke || alt.liegt.length != liegt.length || alt.sicht.length != sicht.length || !sicht.containsAll(alt.sicht) || !liegt.every(alt.liegt.contains);
}
