import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kerbzettel.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'kerbzettel_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine zerschnittene Urkunde zusammenlegen, und dann an der Farbe des Papiers ablesen, seit wann jedes Stück am Licht ist ([KerbSpiel]).
class Kerbzettel extends StatefulWidget {
  const Kerbzettel({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kerbzettel> createState() => _KerbzettelState();
}

class _KerbzettelState extends HandgriffZustand<Kerbzettel> {
  late final _spiel = KerbSpiel(widget.szene);

  /// Für Tests.
  KerbSpiel get spiel => _spiel;
  Kerbplan get plan => _plan!;

  Kerbplan? _plan;
  Size? _groesse;
  ui.Image? _tisch;
  final _bilder = <ui.Image>[];
  final _pfade = <Path>[];

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Was gesagt wird, sobald die letzte Meldung verschwunden ist.
  String? _danach;

  // Wo jedes Stück gerade ist, wie es liegt und wie groß es ist.
  late final _ort = List.filled(_spiel.stuecke.length, Offset.zero), _winkel = [for (final s in _spiel.stuecke) s.dreh * math.pi / 2], _mal = List.filled(_spiel.stuecke.length, 1.0);
  late final _naht = List.filled(_spiel.stuecke.length, 0.0), _schild = List.filled(_spiel.stuecke.length, 0.0), _hell = List.filled(_spiel.stuecke.length, 0.0);

  /// Welches Stück man hält, und wo man es angefasst hat.
  int? _haelt;
  Offset _griff = Offset.zero;
  bool _bewegt = false;

  // Der Fächer: wie weit er offen ist, welches Blatt man hält oder ausgesucht hat, und wo sein Loch gerade ist.
  double _offen = 0;
  int? _blatt, _gewaehlt;
  late final _loch = List.filled(_spiel.jahre.length, Offset.zero), _neigung = List.filled(_spiel.jahre.length, 0.0);

  /// Welches Blatt gerade über welchem Stück liegt, und wie lange schon.
  ({int blatt, int stueck})? _prueft;
  double _pruefzeit = 0;
  bool _geprueft = false;

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    _tisch?.dispose();
    for (final b in _bilder) {
      b.dispose();
    }
    _bilder.clear();
    _pfade.clear();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => switch (_spiel.phase) {
    Kerbphase.legen => _stueckBei(p, lose: true),
    Kerbphase.farbe when _prueft == null => _blattBei(p) ?? (_gewaehlt == null ? null : _stueckBei(p, lose: false)),
    _ => null,
  };

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final s = _spiel, p = _plan = Kerbplan(frei, flaeche, s), k = einheit * math.min(dichte, 2.5);
    _tisch = rastere(flaeche * math.min(k, einheit * 2), (c) {
      c.scale(math.min(k, einheit * 2));
      Kerbmaler.tisch(c, p);
    });
    for (var i = 0; i < s.stuecke.length; i++) {
      _pfade.add(p.stueck(i));
      _bilder.add(
        rastere(Size(p.breit * 1.6, p.hoehe + p.breit * 0.6) * k, (c) {
          c
            ..scale(k)
            ..translate(p.breit * 0.3, p.breit * 0.3);
          c.drawPath(
            _pfade[i].shift(Offset(0.3, 0.45) * p.k),
            Paint()
              ..color = const Color(0x5A14100C)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.4 * p.k),
          );
          Kerbmaler.stueck(c, p, i);
        }),
      );
      _ort[i] = _ziel(i);
      _mal[i] = s.stuecke[i].liegt ? 1 : p.klein;
    }
    for (var b = 0; b < s.jahre.length; b++) {
      _loch[b] = p.loch(b);
      _neigung[b] = p.winkel(b);
    }
    if (!_begonnen) _zeiger = _ort[s.lose.first];
  }

  Offset _ziel(int i) => _spiel.stuecke[i].liegt ? _plan!.zu(_spiel.stuecke[i].platz) : _plan!.lose[i];

  /// Welches Stück an dieser Stelle liegt, das oberste zuerst.
  int? _stueckBei(Offset p, {required bool lose}) {
    int? wer;
    var am = double.infinity;
    for (var i = 0; i < _spiel.stuecke.length; i++) {
      if (_spiel.stuecke[i].liegt == lose) continue;
      final d = p - _ort[i], q = (_spiel.stuecke[i].dreh.isOdd ? Offset(d.dy, d.dx) : d) / _mal[i], z = math.max(q.dx.abs() / (_plan!.breit / 2), q.dy.abs() / (_plan!.hoehe / 2));
      if (z < (lose ? 1.25 : 1.02) && z < am) (am, wer) = (z, i);
    }
    return wer;
  }

  int? _blattBei(Offset p) {
    if (_offen < 0.7) return null;
    final d = p - _plan!.niet, l = d.distance;
    if (l > _plan!.blatt + 3 || l < 3 || d.dy > 3) return null;
    int? wer;
    var am = 0.3;
    for (var b = 0; b < _spiel.jahre.length; b++) {
      final w = (math.atan2(d.dx, -d.dy) - _plan!.winkel(b)).abs();
      if (w < am) (am, wer) = (w, b);
    }
    return wer;
  }

  /// Wo das Loch ist, wenn man ein Blatt hält: ein Stück über dem Finger, damit man etwas sieht.
  Offset get _lochHand => _zeiger - Offset(0, (finger ? 10 : 6) * _plan!.k);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    switch (_spiel.phase) {
      case Kerbphase.legen:
        if (_stueckBei(p, lose: true) case final i?) {
          _haelt = i;
          _griff = p - _ort[i];
          _bewegt = false;
          Haptics.selection();
        }
      case Kerbphase.farbe when _prueft == null:
        if (_blattBei(p) case final b?) {
          _blatt = b;
          _bewegt = false;
          Haptics.selection();
          Klang.instanz.spiele('hand_blatt', laut: 0.35, tonhoehe: 1 + 0.05 * b, spuerbar: false);
        }
      case _:
        break;
    }
  }

  @override
  void bewege(Offset p) {
    if ((p - _zeiger).distance > 0.01 && gedrueckt) _bewegt = true;
    _zeiger = p;
    if (gedrueckt) lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    if (_haelt case final i?) {
      _haelt = null;
      _hoere(kurz ? _spiel.drehe(i) : _spiel.lege(i, _plan!.von(p - _griff)), i);
      return;
    }
    if (_spiel.phase != Kerbphase.farbe || _prueft != null) return;
    final b = _blatt;
    _blatt = null;
    if (b != null && !kurz) {
      if (_stueckBei(_lochHand, lose: false) case final i?) _pruefe(b, i);
      return;
    }
    if (b != null) {
      setState(() => _gewaehlt = _gewaehlt == b ? null : b);
      return;
    }
    if (!kurz) return;
    if (_stueckBei(p, lose: false) case final i?) {
      if (_gewaehlt case final g?) {
        _pruefe(g, i);
      } else {
        melde(L.of(context).handgriff_kerbzettel_faecher);
      }
    }
  }

  @override
  void verwerfe() {
    _haelt = null;
    _blatt = null;
  }

  void _pruefe(int b, int i) {
    if (_spiel.stuecke[i].datiert || _spiel.stuecke[i].jahr == null) return;
    _gewaehlt = null;
    _prueft = (blatt: b, stueck: i);
    _pruefzeit = 0;
    _geprueft = false;
  }

  void _hoere(Kerbding? was, [int? i]) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Kerbding.gedreht:
        Haptics.selection();
        klinge('hand_blatt', 0.4, 1.1);
      case Kerbding.gelegt:
      case Kerbding.beisammen:
        Haptics.medium();
        klinge('hand_blatt', 0.6, 0.9);
        klinge('knopf', 0.35, 1.1);
        _naht[i!] = 1;
        zeigeEffekt(_plan!.zu(s.stuecke[i].platz), funkeln: true);
        final sagt = s.stuecke[i].sagt;
        if (was == Kerbding.beisammen) {
          k.spiele('erfolg', laut: 0.3, nach: const Duration(milliseconds: 250), spuerbar: false);
          _naht.fillRange(0, _naht.length, 1);
          _danach = s.mitJahren ? szene.text('faecher', l.handgriff_kerbzettel_faecher) : szene.text('ganz', l.handgriff_kerbzettel_ganz);
          if (!s.mitJahren) ruheTasten();
        }
        melde(sagt.isEmpty ? null : sagt);
      case Kerbding.passtnicht:
        klinge('stufe', 0.4, 0.7);
        melde(s.stuecke[i!].dreh != 0 ? l.handgriff_kerbzettel_verdreht : l.handgriff_kerbzettel_passtnicht);
      case Kerbding.hell:
      case Kerbding.dunkel:
        klinge('stufe', 0.4, 0.75);
        melde(was == Kerbding.hell ? l.handgriff_kerbzettel_hell : l.handgriff_kerbzettel_dunkel);
      case Kerbding.jahr:
      case Kerbding.allejahre:
        Haptics.medium();
        klinge('stempel', 0.35, 1.2);
        klinge('stift', 0.4);
        zeigeEffekt(_plan!.zu(s.stuecke[i!].platz + const Offset(0, 0.25)), funkeln: true);
        final dazu = s.stuecke[i].dazu;
        melde(dazu.isEmpty ? null : dazu);
        if (was == Kerbding.allejahre) {
          klinge('erfolg', 0.3);
          ruheTasten();
        }
      case Kerbding.licht:
        klinge('lampen_an', 0.5, 0.9 + 0.1 * s.stufe);
        k.taste(60 + const [0, 4, 7, 12, 16][math.min(4, s.stufe)], art: 'klavier', laut: 0.35);
        final letzte = s.stufe == s.stationen.length - 1;
        if (s.stufe == 0 && s.stationen.length > 1) melde(szene.text('zuerst'));
        if (letzte) {
          melde(szene.text('zuletzt', l.handgriff_kerbzettel_ganz));
          k.spiele('erfolg', laut: 0.35, nach: const Duration(milliseconds: 500), spuerbar: false);
        }
      case Kerbding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), i = _spiel.glimmt, legen = _spiel.phase == Kerbphase.legen, was = _spiel.tipp();
    if (was == null) {
      melde(legen ? l.handgriff_kerbzettel_tipp : l.handgriff_kerbzettel_tippfarbe);
    } else {
      _hoere(was, i);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final zu = s.fertig;
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    Offset wo(Offset von, Offset bis, double je) => Offset.lerp(von, bis, 1 - math.exp(-dt * je))!;
    for (final (i, st) in s.stuecke.indexed) {
      final inHand = _haelt == i;
      _ort[i] = wo(_ort[i], inHand ? _zeiger - _griff : _ziel(i), inHand ? 30 : 12);
      _mal[i] = hin(_mal[i], st.liegt || inHand && _bewegt ? 1 : p.klein, 12);
      // Immer weiter im Uhrzeigersinn, nie zurück.
      final soll = st.dreh * math.pi / 2, d = (soll - _winkel[i]) % (2 * math.pi);
      _winkel[i] += (d > 2 * math.pi - 0.01 ? d - 2 * math.pi : d) * (1 - math.exp(-dt * 11));
      _naht[i] = math.max(0, _naht[i] - dt / 1.3);
      _schild[i] = hin(_schild[i], st.datiert ? 1 : 0, 8);
      final an = s.stufe >= 0 && s.stationen.indexOf(st.jahr ?? 0) <= s.stufe;
      _hell[i] = hin(_hell[i], an ? 1 : 0, 3.2);
    }
    _offen = hin(_offen, s.phase == Kerbphase.farbe ? 1 : 0, 5);
    for (var b = 0; b < _loch.length; b++) {
      final hand = _blatt == b && _bewegt, prueft = _prueft?.blatt == b;
      final ziel = prueft ? p.zu(s.stuecke[_prueft!.stueck].platz + const Offset(0.06, 0.36)) : (hand ? _lochHand : p.loch(b) + (_gewaehlt == b ? Offset(math.sin(p.winkel(b)), -math.cos(p.winkel(b))) * 3 * p.k : Offset.zero));
      _loch[b] = wo(_loch[b], ziel, hand ? 26 : 11);
      _neigung[b] = hin(_neigung[b], prueft || hand ? 0 : p.winkel(b), 12);
    }
    if (_prueft case (:final blatt, :final stueck)) {
      _pruefzeit += dt;
      if (_pruefzeit > 0.55 && !_geprueft) {
        _geprueft = true;
        _hoere(s.halte(blatt, stueck), stueck);
      }
      if (_pruefzeit > 1.05) _prueft = null;
    }
    // Erst wenn man gelesen hat, was auf dem letzten Stück steht, vergehen die Jahre.
    if (!s.geschafft || s.seit > 0 || (s.mitJahren ? meldung == null : _danach == null)) s.schritt(dt, _hoere);
    if (meldung == null && _danach != null) {
      final t = _danach!;
      _danach = null;
      if (t.isNotEmpty) melde(t);
    }
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt.
  String _zeile(L l) => switch (_spiel.phase) {
    _ when !_begonnen => widget.szene.text('anfang', l.handgriff_kerbzettel_los),
    Kerbphase.legen => l.handgriff_kerbzettel_los,
    Kerbphase.farbe => l.handgriff_kerbzettel_faecher,
    Kerbphase.zeit => '',
  };

  /// Was auf einem Blatt oder einem Schild steht.
  String _jahr(L l, int j) => j == 0 ? l.handgriff_kerbzettel_jetzt : '$j';

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kerbzettel_auftrag),
      stand: switch (s.phase) {
        Kerbphase.legen => '${s.liegen} / ${s.stuecke.length}',
        Kerbphase.farbe => '${s.datiert} / ${s.stuecke.length}',
        Kerbphase.zeit => null,
      },
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Kerbplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kerbzettel-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kerbzettel-flaeche'), maler: () => _Maler(this, [for (final j in s.jahre) _jahr(l, j)], l.handgriff_kerbzettel_jetzt)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.jahre, this.jetzt) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KerbzettelState z;
  final List<String> jahre;
  final String jetzt;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, k = p.k, voll = Offset.zero & p.g, glatt = Paint()..filterQuality = FilterQuality.medium;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    c.drawImageRect(z._tisch!, Rect.fromLTWH(0, 0, z._tisch!.width.toDouble(), z._tisch!.height.toDouble()), voll, glatt);

    void stueck(int i, {double deckt = 1, double hebt = 0}) {
      final b = z._bilder[i];
      c
        ..save()
        ..translate(z._ort[i].dx, z._ort[i].dy)
        ..rotate(z._winkel[i])
        ..scale(z._mal[i] * (1 + 0.04 * hebt))
        ..translate(-p.breit / 2, -p.hoehe / 2);
      if (hebt > 0) {
        c.drawPath(
          z._pfade[i].shift(Offset(1.2 * k, 2 * k)),
          Paint()
            ..color = const Color(0x66100C08)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.2 * k),
        );
      }
      c.drawImageRect(
        b,
        Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
        Rect.fromLTWH(-p.breit * 0.3, -p.breit * 0.3, p.breit * 1.6, p.hoehe + p.breit * 0.6),
        deckt >= 1 ? glatt : (Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, deckt)),
      );
      if (z._naht[i] > 0) {
        c.drawPath(
          z._pfade[i],
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7 * k
            ..color = Kerbmaler.golden.withValues(alpha: 0.9 * Curves.easeOut.transform(z._naht[i]))
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.4 * k),
        );
      }
      c.restore();
    }

    // Beim Tipp leuchtet, wohin es gehört, mit genau dem Rand, den es hat.
    if (s.glimmt case final i? when s.phase == Kerbphase.legen) {
      c
        ..save()
        ..translate(p.feld(i).left, p.feld(i).top)
        ..drawPath(z._pfade[i], Paint()..color = Color.fromRGBO(255, 217, 138, 0.28 + 0.14 * math.sin(t * 4)))
        ..restore();
    }
    for (var i = 0; i < s.stuecke.length; i++) {
      if (s.stuecke[i].liegt) stueck(i);
    }
    for (var i = 0; i < s.stuecke.length; i++) {
      if (!s.stuecke[i].liegt && z._haelt != i) stueck(i);
    }
    Offset schildOrt(int i) => p.zu(s.stuecke[i].platz + const Offset(0, 0.5)) - Offset(0, s.zeilen > 1 ? 3.2 * k : 0.6 * k);
    void schilder(bool Function(int) wer, {bool hell = false}) {
      for (final (i, st) in s.stuecke.indexed) {
        if (wer(i) && st.jahr != null) Kerbmaler.schild(c, schildOrt(i), st.jahr == 0 ? jetzt : '${st.jahr}', z._schild[i], k, i, hell: hell);
      }
    }

    schilder((_) => true);
    if (!z._begonnen || s.phase == Kerbphase.legen && s.glimmt != null) maleTippRing(c, z._ort[s.glimmt ?? s.lose.first], t, r: 7 * k);
    if (s.glimmt case final i? when s.phase == Kerbphase.farbe) maleTippRing(c, p.zu(s.stuecke[i].platz), t, r: 6 * k);
    if (z._haelt case final i?) stueck(i, hebt: z._bewegt ? 1 : 0.3);

    // Der Fächer
    if (z._offen > 0.01) {
      final fort = (1 - z._offen) * (p.hoch ? p.blatt * 1.7 : p.blatt * 1.9);
      c
        ..save()
        ..translate(p.hoch ? 0 : -fort, p.hoch ? fort : 0);
      void blatt(int b, {double hebt = 0}) {
        final o = z._loch[b], w = z._neigung[b];
        // Über Papier von genau dieser Farbe sieht man das Loch nicht mehr.
        var weg = 0.0;
        if (hebt > 0 && z._stueckBei(o, lose: false) != null) {
          final st = s.stuecke[z._stueckBei(o, lose: false)!];
          if ((s.ton(st.jahr) - s.ton(s.jahre[b])).abs() < 0.001) weg = 1;
        }
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(w)
          ..translate(0, p.lochHoehe);
        Kerbmaler.blatt(c, p, b, jahre[b], weg: weg, hebt: hebt);
        c.restore();
      }

      final vorn = z._prueft?.blatt ?? (z._bewegt ? z._blatt : null);
      for (var b = 0; b < s.jahre.length; b++) {
        if (b != vorn) blatt(b, hebt: z._gewaehlt == b ? 0.4 : 0);
      }
      Kerbmaler.niete(c, p);
      if (s.glimmtBlatt case final b?) maleTippRing(c, z._loch[b], t, r: 4.6 * k);
      if (z._gewaehlt case final b?) maleTippRing(c, z._loch[b], t, r: 4 * k);
      if (vorn != null) blatt(vorn, hebt: 1);
      c.restore();
    }

    // Am Ende geht das Licht aus, und die Jahre vergehen. Was schon gefunden war, leuchtet.
    if (s.geschafft && s.mitJahren) {
      final alle = s.stufe == s.stationen.length - 1 ? ((s.seit - (s.stufe * KerbSpiel.je + 1.2)) / 1.6).clamp(0.0, 1.0) : 0.0, dunkel = 0.76 * (s.seit / 0.9).clamp(0.0, 1.0) * (1 - 0.45 * alle);
      c.drawRect(voll, Paint()..color = Color.fromRGBO(8, 9, 18, dunkel));
      for (var i = 0; i < s.stuecke.length; i++) {
        final h = z._hell[i];
        if (h < 0.01) continue;
        c.drawPath(
          z._pfade[i].shift(p.feld(i).topLeft),
          Paint()
            ..color = Color.fromRGBO(255, 214, 130, 0.5 * h)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.4 * k),
        );
      }
      for (var i = 0; i < s.stuecke.length; i++) {
        if (z._hell[i] > 0.01) stueck(i, deckt: z._hell[i]);
      }
      schilder((i) => z._hell[i] > 0.3, hell: true);
      Kerbmaler.zaehler(c, p.hoch ? Offset(p.g.width / 2, p.ablage.center.dy) : p.ablage.center, _uhr(s), k * (p.hoch ? 1.25 : 1.1), (s.seit / 0.9).clamp(0.0, 1.0));
      if (alle > 0 && alle < 1) _schein(c, p, alle);
    } else if (s.geschafft && s.seit < 1.7) {
      _schein(c, p, s.seit / 1.7);
    }
    if (z.zeigerSichtbar && !s.geschafft && z._haelt == null && z._blatt == null) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Zwischen zwei Jahren laufen die Zahlen, und zuletzt steht dort nur noch: jetzt.
  String _uhr(KerbSpiel s) {
    final n = math.min(s.stufe + 1, s.stationen.length - 1), ziel = s.stationen[n], da = s.stufe >= n, rollt = ((s.seit - (n * KerbSpiel.je + 0.1)) / 1.1).clamp(0.0, 1.0);
    if (da) return ziel == 0 ? jetzt : '$ziel';
    if (n == 0) return ziel == 0 ? '' : '$ziel';
    final von = s.stationen[n - 1];
    return '${von + ((ziel == 0 ? 61 : ziel - von) * Curves.easeInOut.transform(rollt)).round()}';
  }

  /// Ein Streifen Licht läuft einmal über alles, was zusammenliegt.
  void _schein(Canvas c, Kerbplan p, double a) {
    final r = p.ecke & Size(p.breit * z._spiel.spalten, p.hoehe * z._spiel.zeilen), x = r.left - 14 * p.k + (r.width + 28 * p.k) * a, breit = 9 * p.k;
    final farbe = Paint()..shader = ui.Gradient.linear(Offset(x - breit, r.top), Offset(x + breit, r.top + breit), const [Color(0x00FFE9B0), Color(0xA6FFF3CC), Color(0x00FFE9B0)], const [0, 0.5, 1]);
    for (var i = 0; i < z._pfade.length; i++) {
      final o = p.feld(i).topLeft;
      c.drawPath(z._pfade[i].shift(o), farbe);
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
