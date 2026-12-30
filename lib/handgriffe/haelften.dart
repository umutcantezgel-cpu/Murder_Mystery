import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/schriften.dart';
import '../ui/haptics.dart';
import 'bild/haelften.dart';
import 'bild/stift.dart' show rastere;
import 'haelften_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Halbe Sätze Schnitt an Schnitt legen und dann gegen das Licht ansehen ([HaelftenSpiel]).
class Haelften extends StatefulWidget {
  const Haelften({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Haelften> createState() => _HaelftenState();
}

class _HaelftenState extends HandgriffZustand<Haelften> {
  late final _spiel = HaelftenSpiel(widget.szene);

  /// Für Tests.
  HaelftenSpiel get spiel => _spiel;
  Haelftenplan get plan => _plan!;

  Haelftenplan? _plan;
  Size? _groesse;
  ui.Image? _tisch;
  final _links = <ui.Image>[], _rechts = <ui.Image>[];
  final _pfadL = <Path>[], _pfadR = <Path>[];

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  late final _ort = List.filled(_spiel.paare.length, Offset.zero), _mal = List.filled(_spiel.paare.length, 1.0);
  late final _naht = List.filled(_spiel.paare.length, 0.0), _spalt = List.filled(_spiel.paare.length, 0.0);

  /// Welche rechte Hälfte man hält oder ausgesucht hat, und wo man sie angefasst hat.
  int? _haelt, _gewaehlt;
  Offset _griff = Offset.zero;
  bool _bewegt = false;

  /// Das Licht unter dem Glas, die Kette, und wie weit man daran zieht.
  double _licht = 0, _kette = 0, _zug = 0;
  Offset? _ziehtAb;

  int get _n => _spiel.paare.length;

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    _tisch?.dispose();
    for (final b in [..._links, ..._rechts]) {
      b.dispose();
    }
    for (final l in [_links, _rechts, _pfadL, _pfadR]) {
      l.clear();
    }
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _spiel.phase != Haelftenphase.legen ? null : _anDerKette(p) ? _spiel : _haelfteBei(p) ?? (_gewaehlt == null ? null : _zeileBei(p));

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final p = _plan = Haelftenplan(frei, flaeche, _n), k = einheit * math.min(dichte, 2.6), grob = einheit * math.min(dichte, 2);
    final schrift = switch (widget.szene.text('schrift')) {
      'maschine' => MSchriftFamilie.papierMaschine,
      'druck' => MSchriftFamilie.papierLesen,
      _ => MSchriftFamilie.papierHand,
    };
    _tisch = rastere(flaeche * grob, (c) {
      c.scale(grob);
      Haelftenmaler.tisch(c, p);
    });
    ui.Image bild(int i, {required bool links}) => rastere(Size(p.breit + 6 * p.k, p.hoehe + 2 * p.k) * k, (c) {
      c
        ..scale(k)
        ..translate(p.breit / 2 + 3 * p.k, p.hoehe / 2 + 1 * p.k);
      Haelftenmaler.papier(c, p, i, Satzpaar.blank(links ? _spiel.paare[i].links : _spiel.paare[i].rechts), links: links, schrift: schrift);
    });
    for (var i = 0; i < _n; i++) {
      _pfadL.add(p.haelfte(i, links: true));
      _pfadR.add(p.haelfte(i, links: false));
      _links.add(bild(i, links: true));
      _rechts.add(bild(i, links: false));
      _ort[i] = _ziel(i);
      _mal[i] = _spiel.zeileVon(i) == null ? p.klein : 1;
    }
    if (!_begonnen) _zeiger = p.lose.first;
  }

  /// Wo eine rechte Hälfte hingehört, solange niemand sie hält.
  Offset _ziel(int r) {
    final z = _spiel.zeileVon(r);
    return z == null ? _plan!.lose[_spiel.stapel.indexOf(r)] : _plan!.rechts(z, r);
  }

  int? _haelfteBei(Offset p) {
    int? wer;
    var am = 1.12;
    for (var r = 0; r < _n; r++) {
      final z = _spiel.zeileVon(r);
      if (z != null && _spiel.fest[z]) continue;
      final d = (p - _ort[r]) / _mal[r], m = math.max(d.dx.abs() / (_plan!.breit / 2), d.dy.abs() / (_plan!.hoehe / 2));
      if (m < am) (am, wer) = (m, r);
    }
    return wer;
  }

  int? _zeileBei(Offset p) {
    if (!_plan!.kasten.inflate(3 * _plan!.k).contains(p)) return null;
    return ((p.dy - _plan!.y(0)) / _plan!.zeile).round().clamp(0, _n - 1);
  }

  bool _anDerKette(Offset p) => _kette > 0.6 && _spiel.alleDran && Rect.fromLTWH(_plan!.kette.dx - 8 * _plan!.k, _plan!.kette.dy - 2 * _plan!.k, 16 * _plan!.k, 22 * _plan!.k).contains(p);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.phase != Haelftenphase.legen) return;
    if (_anDerKette(p)) {
      _ziehtAb = p;
      return;
    }
    if (_haelfteBei(p) case final r?) {
      _haelt = r;
      _griff = p - _ort[r];
      _bewegt = false;
      Haptics.selection();
      Klang.instanz.spiele('hand_blatt', laut: 0.4, tonhoehe: 1 + 0.04 * r, spuerbar: false);
    }
  }

  @override
  void bewege(Offset p) {
    if (gedrueckt && (p - _zeiger).distance > 0.01) _bewegt = true;
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (_ziehtAb case final a?) {
      _zug = ((p.dy - a.dy) / (4 * _plan!.k)).clamp(0.0, 1.0);
      if (_zug >= 1) _leuchte();
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    if (_ziehtAb != null) {
      _ziehtAb = null;
      if (kurz || _zug > 0.6) _leuchte();
      return;
    }
    if (_spiel.phase != Haelftenphase.legen) return;
    final r = _haelt;
    _haelt = null;
    if (r != null && !kurz) {
      final mitte = p - _griff, z = _zeileBei(mitte) ?? _zeileBei(p);
      _hoere(z == null ? _spiel.nimm(r) : _spiel.lege(r, z), z);
      return;
    }
    if (!kurz) return;
    final z = _zeileBei(p);
    if (_gewaehlt case final g? when z != null) {
      setState(() => _gewaehlt = null);
      _hoere(_spiel.lege(g, z), z);
    } else if (r != null) {
      setState(() => _gewaehlt = _gewaehlt == r ? null : r);
      if (_gewaehlt != null) melde(_spiel.paare[r].rechts);
    }
  }

  @override
  void verwerfe() {
    _haelt = null;
    _ziehtAb = null;
  }

  void _leuchte() {
    _ziehtAb = null;
    _zug = 1;
    _hoere(_spiel.leuchte());
  }

  void _hoere(Haelftending? was, [int? z]) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Haelftending.gelegt:
      case Haelftending.getauscht:
      case Haelftending.vollstaendig:
        Haptics.selection();
        klinge('hand_blatt', 0.5, 0.9);
        klinge('knopf', 0.3, 1.2);
        // Man liest laut, was jetzt dasteht. Auch wenn es Unsinn ist.
        final t = s.satz(z!);
        // Steht schon ein Zitat darin, kommen keine Striche mehr außen herum.
        melde(t.contains(RegExp('[„“]')) ? t : l.handgriff_haelften_satz(t));
      case Haelftending.abgelegt:
        klinge('hand_blatt', 0.4, 1.1);
        melde(null);
      case Haelftending.licht:
        Haptics.medium();
        klinge('schalter', 0.6, 0.9);
        k.spiele('lampen_an', laut: 0.5, nach: const Duration(milliseconds: 160), spuerbar: false);
        melde(null);
      case Haelftending.naht:
        Haptics.selection();
        k.taste(60 + const [0, 2, 4, 7, 9, 12, 14, 16][(s.stimmt - 1) % 8], art: 'klavier', laut: 0.4);
        zeigeEffekt(Offset(_plan!.kasten.center.dx, _plan!.y(z!)), funkeln: true);
      case Haelftending.spalt:
        klinge('stufe', 0.4, 0.75);
      case Haelftending.zurueck:
        klinge('hand_blatt', 0.5, 0.8);
        _zug = 0;
        melde(szene.text('falsch', l.handgriff_haelften_spalt));
      case Haelftending.ganz:
        Haptics.medium();
        klinge('erfolg', 0.4);
        melde(szene.text('ganz', l.handgriff_haelften_ganz));
        ruheTasten();
      case Haelftending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final war = _spiel.glimmt, was = _spiel.tipp();
    if (was == null) {
      melde(L.of(context).handgriff_haelften_tipp);
    } else {
      _hoere(was, war);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final zu = s.fertig, phase = s.phase;
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    for (var r = 0; r < _n; r++) {
      final inHand = _haelt == r && _bewegt;
      _ort[r] = Offset.lerp(_ort[r], inHand ? _zeiger - _griff : _ziel(r), 1 - math.exp(-dt * (inHand ? 30 : 11)))!;
      _mal[r] = hin(_mal[r], inHand || s.zeileVon(r) != null ? 1 : p.klein, 12);
      _naht[r] = hin(_naht[r], s.fest[r] ? (s.geschafft && s.seit > 1.6 ? 0.18 : 1) : 0, s.geschafft ? 2 : 5);
      _spalt[r] = hin(_spalt[r], s.phase == Haelftenphase.licht && s.geprueft >= r && !s.passt(r) ? 1 : 0, 7);
    }
    _licht = hin(_licht, s.phase == Haelftenphase.legen ? 0 : 1, 5);
    _kette = hin(_kette, s.phase == Haelftenphase.legen && s.alleDran && _haelt == null || s.phase == Haelftenphase.licht && s.seit < 0.7 ? 1 : 0, 6);
    if (_ziehtAb == null && s.phase == Haelftenphase.legen) _zug = hin(_zug, 0, 10);
    s.schritt(dt, _hoere);
    if (zu != s.fertig || phase != s.phase) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt.
  String _zeile(L l) => switch (_spiel.phase) {
    _ when !_begonnen => widget.szene.text('anfang', l.handgriff_haelften_los),
    Haelftenphase.legen => _spiel.alleDran ? l.handgriff_haelften_kette : l.handgriff_haelften_los,
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_haelften_auftrag),
      stand: s.geschafft ? null : '${s.stimmt} / $_n',
      onZurueck: widget.onZurueck,
      onTipp: s.phase == Haelftenphase.legen ? mitTipp(_tipp) : null,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Haelftenplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('haelften-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('haelften-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _HaelftenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, k = p.k, n = s.paare.length, licht = z._licht, glatt = Paint()..filterQuality = FilterQuality.medium;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    c.drawImageRect(z._tisch!, Rect.fromLTWH(0, 0, z._tisch!.width.toDouble(), z._tisch!.height.toDouble()), Offset.zero & p.g, glatt);
    Haelftenmaler.glas(c, p, licht);

    void haelfte(int i, Offset o, {required bool links, double mal = 1, double hell = 0, double hebt = 0}) {
      final b = links ? z._links[i] : z._rechts[i], pfad = links ? z._pfadL[i] : z._pfadR[i];
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(mal * (1 + 0.04 * hebt));
      if (hebt > 0) {
        c.drawPath(
          pfad.shift(Offset(1, 1.7) * k),
          Paint()
            ..color = const Color(0x66100C08)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.1 * k),
        );
      } else {
        c
          ..drawPath(pfad.shift(Offset(0.16, 0.24) * k), Paint()..color = Color.fromRGBO(16, 12, 8, 0.26 * (1 - hell)))
          ..drawPath(pfad.shift(Offset(0.32, 0.5) * k), Paint()..color = Color.fromRGBO(16, 12, 8, 0.13 * (1 - hell)));
      }
      c.drawImageRect(
        b,
        Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: p.breit + 6 * k, height: p.hoehe + 2 * k),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = const Color(0xFFFFFFFF),
      );
      Haelftenmaler.durchlicht(c, p, i, hell, links: links);
      c.restore();
    }

    for (var i = 0; i < n; i++) {
      haelfte(i, p.links(i), links: true, hell: licht);
    }
    if (s.glimmt case final i? when s.phase == Haelftenphase.legen) {
      c.drawRRect(
        RRect.fromRectAndRadius(p.feld(i), Radius.circular(0.8 * k)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5 * k
          ..color = Haelftenmaler.golden.withValues(alpha: 0.6 + 0.3 * math.sin(t * 4)),
      );
    }
    // Wo man gerade hinzielt.
    if (z._haelt != null && z._bewegt) {
      if (z._zeileBei(z._zeiger - z._griff) ?? z._zeileBei(z._zeiger) case final zeile? when !s.fest[zeile]) {
        final r = Rect.fromLTWH(p.kasten.center.dx, p.y(zeile) - p.hoehe / 2, p.breit, p.hoehe);
        c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(0.6 * k)), Paint()..color = const Color(0x4DFFD98A));
      }
    }
    for (var r = 0; r < n; r++) {
      if (s.zeileVon(r) != null && z._haelt != r) haelfte(r, z._ort[r], links: false, mal: z._mal[r], hell: licht);
    }
    for (var r = 0; r < n; r++) {
      if (s.zeileVon(r) == null && z._haelt != r) haelfte(r, z._ort[r], links: false, mal: z._mal[r]);
    }
    // Der Schnitt: zugewachsen, oder es fällt Licht hindurch.
    for (var i = 0; i < n; i++) {
      final o = Offset(p.kasten.center.dx, p.y(i)), oben = o + Offset(p.schraeg(i) * p.hoehe / 2, -p.hoehe / 2), unten = o + Offset(-p.schraeg(i) * p.hoehe / 2, p.hoehe / 2);
      if (z._naht[i] > 0.01) {
        final a = z._naht[i];
        c
          ..drawLine(
            oben,
            unten,
            Paint()
              ..strokeWidth = 1.2 * k
              ..color = Haelftenmaler.golden.withValues(alpha: 0.5 * a)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.6 * k),
          )
          ..drawLine(
            oben,
            unten,
            Paint()
              ..strokeWidth = 0.34 * k
              ..color = const Color(0xFFD9A648).withValues(alpha: a),
          );
      }
      if (z._spalt[i] > 0.01) {
        final a = z._spalt[i];
        for (final (w, h) in const [(7.0, 0.35), (2.6, 0.75)]) {
          c.drawOval(
            Rect.fromCenter(center: o + Offset(0.4 * k, 0), width: w * k, height: p.hoehe * (1 + 0.1 * w)),
            Paint()
              ..color = Color.fromRGBO(255, 255, 240, h * a)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.35 * k),
          );
        }
      }
    }
    if (s.phase == Haelftenphase.legen) {
      if (!z._begonnen) maleTippRing(c, z._ort[s.stapel.first], t, r: 5 * k);
      if (z._gewaehlt ?? s.glimmt case final r?) maleTippRing(c, z._ort[r], t, r: 5 * k);
    }
    Haelftenmaler.kette(c, p, z._zug, z._kette, t);
    if (z._kette > 0.9 && s.phase == Haelftenphase.legen && z._ziehtAb == null) maleTippRing(c, p.kette + Offset(0, p.kettenlaenge + 2.4 * k), t, r: 5 * k);
    if (z._haelt case final r?) haelfte(r, z._ort[r], links: false, mal: z._mal[r], hebt: z._bewegt ? 1 : 0.4);
    // Ist alles wieder ganz, läuft einmal ein Streifen Licht über die Seiten.
    if (s.geschafft && s.seit < 1.8) {
      final r = p.kasten.deflate(2 * k), x = r.left - 12 * k + (r.width + 24 * k) * s.seit / 1.8;
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(x - 8 * k, r.top), Offset(x + 8 * k, r.top + 6 * k), const [Color(0x00FFE9B0), Color(0x80FFF3CC), Color(0x00FFE9B0)], const [0, 0.5, 1]));
    }
    if (z.zeigerSichtbar && !s.geschafft && z._haelt == null) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
