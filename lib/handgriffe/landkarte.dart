import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/landkarte.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'landkarte_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine verblasste Karte und ihre Legende: jedes Zeichen dorthin legen, wo es hingehört, und damit losfahren ([LandkarteSpiel]).
class Landkarte extends StatefulWidget {
  const Landkarte({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Landkarte> createState() => _LandkarteState();
}

class _LandkarteState extends HandgriffZustand<Landkarte> {
  late final _spiel = LandkarteSpiel(widget.szene);

  /// Für Tests.
  LandkarteSpiel get spiel => _spiel;
  Kartenplan get plan => _plan!;

  Kartenplan? _plan;
  Size? _groesse;
  ui.Image? _raum, _blass, _bunt, _fleck;

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Das Zeichen hängt am Finger, ist unterwegs, oder es ist der Fetzen, an dem gezogen wird.
  bool _traegt = false, _faehrt = false;
  Offset? _zug;

  /// Was gesagt wird, sobald die letzte Meldung verschwunden ist.
  String? _danach;

  // Sanfte Übergänge: Alter jedes Farbflecks, wie weit ein Schild leer ist, seit wann etwas fertig ist.
  final _alter = <double>[];
  final _seit = <String, double>{};
  double _alles = 0, _kante = -1, _fetzen = 0, _raus = 0;
  int _note = 0;

  /// „Alle meine Entchen“, „Hänschen klein“ und ein Zug, der über Schwellen rollt.
  static const _lieder = {
    'wanderer': [67, 64, 64, 65, 62, 62, 60, 62, 64, 65, 67, 67, 67, 67, 64, 64, 65, 62, 62, 60, 64, 67, 67, 60],
    'zug': [48, 55, 52, 55, 48, 55, 52, 55, 50, 57, 53, 57, 50, 57, 53, 57],
    'boot': [60, 64, 67, 72, 67, 64, 62, 65, 69, 74, 69, 65],
    'seilbahn': [60, 62, 64, 65, 67, 69, 71, 72],
  };
  static const _entchen = [60, 62, 64, 65, 67, 67, 69, 69, 69, 69, 67];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    for (final b in [_raum, _blass, _bunt, _fleck]) {
      b?.dispose();
    }
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final p = _plan = Kartenplan(frei, flaeche, _spiel.zeichen.length), k = einheit * math.min(dichte, 2.0);
    _raum = rastere(flaeche * k, (c) {
      c.scale(k);
      Kartenmaler.raum(c, p);
    });
    final q = k * p.m, gross = Size(LandkarteSpiel.breit * q, (LandkarteSpiel.hoch + Kartenplan.zeitung) * q);
    ui.Image karte({required bool bunt}) => rastere(gross, (c) {
      c
        ..scale(q)
        ..translate(0, Kartenplan.zeitung);
      Kartenmaler.zeitungsrand(c);
      if (!bunt) c.saveLayer(null, Paint()..colorFilter = Kartenmaler.verblasst);
      Kartenmaler.karte(c, _spiel, lebendig: bunt);
      if (!bunt) c.restore();
    });
    _blass = karte(bunt: false);
    _bunt = karte(bunt: true);
    _fleck = rastere(const Size(64, 64), (c) => c.drawRect(const Rect.fromLTWH(0, 0, 64, 64), Paint()..shader = ui.Gradient.radial(const Offset(32, 32), 32, const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], const [0, 0.6, 1])));
    if (!_begonnen) _zeiger = p.schilder.first.center;
  }

  int? _schild(Offset p) {
    for (final (i, r) in _plan!.schilder.indexed) {
      if (r.inflate(0.5 * _plan!.k).contains(p)) return i;
    }
    return null;
  }

  /// Wo der Fetzen unter dem Rahmen klemmt.
  Offset get fetzenort => Offset(((_spiel.kante ?? 32) + (_spiel.kante != null && _spiel.kante! > 32 ? -20 : 20)).clamp(9.0, 55.0), -Kartenplan.zeitung);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    final auf = _plan!.von(p);
    if (_spiel.alle) {
      if ((auf - fetzenort - const Offset(0, 3)).distance < 12) _zug = p;
      return;
    }
    if (_spiel.unterwegs != null) {
      if (_plan!.bild.inflate(rand).contains(p)) {
        _faehrt = true;
        _spiel.fahr(auf);
      }
      return;
    }
    if (_schild(p) case final i?) {
      _traegt = true;
      _hoere(_spiel.nimm(_spiel.zeichen[i].id), _spiel.zeichen[i]);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (_faehrt) _spiel.fahr(_plan!.von(p));
    // Wer mit dem Zug in der Hand auf die Schiene kommt, fährt gleich los, ohne loszulassen.
    if (_traegt && _spiel.hand != null) {
      final z = _spiel.das(_spiel.hand!), auf = _plan!.von(p);
      if (z.weg.isNotEmpty && z.abstand(auf) < 2.6) {
        _traegt = false;
        _faehrt = true;
        _hoere(_spiel.leg(auf), z);
        _spiel.fahr(auf);
      }
    }
    if (_zug case final z?) _ziehe((p - z).dy / (_plan!.m * 11));
  }

  void _ziehe(double wie) {
    if (wie > _spiel.fetzen + 0.12) Klang.instanz.spiele('zettel', laut: 0.25, tonhoehe: 1.2, spuerbar: false);
    _hoere(_spiel.zieh(wie));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final traegt = _traegt, zug = _zug;
    _traegt = _faehrt = false;
    _zug = null;
    if (zug != null) {
      if (kurz) _ziehe(1);
      return;
    }
    if (_spiel.hand == null) return;
    final z = _spiel.das(_spiel.hand!);
    if (_plan!.bild.inflate(2.6 * _plan!.k).contains(p)) {
      _hoere(_spiel.leg(_plan!.von(p), nah: math.max(5, rand / _plan!.m)), z);
      // Wer zieht und danebenlegt, dem fällt es zurück auf das Schild.
      if (traegt && !kurz && _spiel.hand != null && !_spiel.an.any((x) => x.$1 == z.id)) _spiel.lass();
    } else if (_schild(p) == null || !kurz) {
      _spiel.lass();
    }
    setState(() {});
  }

  void _hoere(Kartending? was, [Zeichen? z]) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context);
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    void lied(List<int> noten, int ms) {
      for (final (i, n) in noten.indexed) {
        k.taste(n + 12, art: 'spieluhr', laut: 0.42, nach: Duration(milliseconds: 160 + i * ms));
      }
    }

    void da() {
      sage(z!.da);
      _seit[z.id] = 0;
      if (z.art == 'ente') lied(_entchen, 210);
      if (z.art == 'kirche') klinge('turmglocke', 0.3, 1.2);
    }

    switch (was) {
      case Kartending.nimmt:
        Haptics.selection();
        klinge('hand_blatt', 0.4, 1.2);
        _danach = null;
        sage(z!.text);
      case Kartending.falsch:
        klinge('stufe', 0.4, 0.7);
        zeigeEffekt(_zeiger);
        melde(szene.text('falsch', l.handgriff_landkarte_falsch));
      case Kartending.leer:
        klinge('stufe', 0.3, 0.9);
        melde(l.handgriff_landkarte_leer);
      case Kartending.nirgends:
        klinge('stufe', 0.4, 0.7);
        zeigeEffekt(_zeiger);
        melde(szene.text('nirgends', l.handgriff_landkarte_nirgends));
      case Kartending.los:
        Haptics.medium();
        klinge('stempel', 0.35, 1.3);
        _note = 0;
        zeigeEffekt(_plan!.zu(z!.weg.first), funkeln: true);
        melde(null);
      case Kartending.eins:
        Haptics.medium();
        klinge('tisch_licht', 0.6);
        zeigeEffekt(_zeiger, funkeln: true);
        melde(l.handgriff_landkarte_nochmal);
      case Kartending.da:
      case Kartending.rest:
        Haptics.medium();
        klinge(z!.weg.isEmpty ? 'tisch_licht' : 'tisch_glocke', 0.5);
        zeigeEffekt(z.weg.isEmpty ? _zeiger : _plan!.zu(z.weg.last), funkeln: true);
        da();
        if (was == Kartending.rest) _danach = szene.text('rest', l.handgriff_landkarte_rest);
      case Kartending.kante:
      case Kartending.alle:
        Haptics.medium();
        if (z!.fehlt) {
          _kante = 0;
          for (var i = 0; i < 9; i++) {
            k.spiele('tisch_glocke', laut: 0.4 - i * 0.035, tonhoehe: 1 + i * 0.09, nach: Duration(milliseconds: i * 330), spuerbar: false);
          }
          sage(z.da);
          zeigeEffekt(_plan!.zu(Offset(_spiel.kante!, 2)), funkeln: true);
        } else {
          klinge('tisch_licht', 0.5);
          da();
        }
        if (was == Kartending.alle) {
          _danach = szene.text('fetzen', l.handgriff_landkarte_fetzen);
        }
      case Kartending.fetzen:
        Haptics.medium();
        klinge('zettel', 0.6);
        klinge('erfolg', 0.4);
        _danach = null;
        zeigeEffekt(_plan!.zu(fetzenort + const Offset(0, 13)), funkeln: true);
        melde(szene.text('fertig').isEmpty ? null : szene.text('fertig'));
        ruheTasten();
      case Kartending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), war = _spiel.glimmt, was = _spiel.tipp();
    if (was == null && _spiel.unterwegs == null) melde(_spiel.glimmt == 'fetzen' ? l.handgriff_landkarte_fetzen : (_spiel.nurRest ? l.handgriff_landkarte_rest : l.handgriff_landkarte_tipp));
    if (was != null) _zeiger = was == Kartending.eins || was == Kartending.da || was == Kartending.rest ? _plan!.zu(_spiel.farbe.last.$1) : _zeiger;
    _hoere(was, war == null || war == 'fetzen' ? null : _spiel.das(war));
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig, vorher = s.weg, unterwegs = s.unterwegs;
    s.schritt(dt, _hoere);
    if (unterwegs != null) {
      // Alle paar Schritte ein Ton, in beide Richtungen.
      final lied = _lieder[s.das(unterwegs).art] ?? const [60];
      if ((s.weg / 2.1).floor() != (vorher / 2.1).floor()) {
        Klang.instanz.taste(lied[_note % lied.length] + 12, art: 'spieluhr', laut: 0.42);
        _note++;
      }
    }
    while (_alter.length < s.farbe.length) {
      _alter.add(0);
    }
    for (var i = 0; i < _alter.length; i++) {
      _alter[i] = math.min(1, _alter[i] + dt / 0.7);
    }
    _seit.updateAll((_, v) => v + dt);
    if (_kante >= 0) _kante += dt;
    if (s.alle) _alles = math.min(1, _alles + dt / 2.2);
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    _raus = hin(_raus, s.alle && _kante > 1.2 ? 1 : 0, 5);
    _fetzen = hin(_fetzen, s.fetzen, 12);
    if (meldung == null && _danach != null) {
      final t = _danach!;
      _danach = null;
      if (t.isNotEmpty) melde(t);
    }
    if (zu != s.fertig || unterwegs != s.unterwegs) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt.
  String _zeile(L l) {
    final s = _spiel;
    if (!_begonnen) return widget.szene.text('anfang', l.handgriff_landkarte_hilfe);
    if (s.geschafft) return '';
    if (s.alle) return widget.szene.text('fetzen', l.handgriff_landkarte_fetzen);
    if (s.unterwegs != null) return l.handgriff_landkarte_fahr;
    if (s.hand != null) return l.handgriff_landkarte_wohin;
    return s.nurRest ? widget.szene.text('rest', l.handgriff_landkarte_rest) : l.handgriff_landkarte_nimm;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_landkarte_auftrag),
      stand: s.alle ? null : '${s.fertige.length} / ${s.zeichen.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Kartenplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('landkarte-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('landkarte-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _LandkarteState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, raum = z._raum!, blass = z._blass!, bunt = z._bunt!, fleck = z._fleck!;
    final glatt = Paint()..filterQuality = FilterQuality.medium;
    Rect ganz(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(raum, ganz(raum), Offset.zero & p.g, glatt)
      ..save()
      ..clipRect(p.bild)
      ..drawImageRect(blass, ganz(blass), p.bild, glatt);
    // Wo schon etwas lebt, ist die Karte bunt.
    final f = Curves.easeOut, flecken = [
      for (final (i, (o, r)) in s.farbe.indexed)
        if (i < z._alter.length) (p.zu(o), r * p.m * (0.3 + 0.7 * f.transform(z._alter[i]))),
      if (z._alles > 0) (p.zu(Offset(s.kante ?? 32, 0)), 120 * p.m * Curves.easeIn.transform(z._alles)),
    ];
    if (flecken.isNotEmpty) {
      c
        ..saveLayer(p.bild.inflate(1), Paint())
        ..drawAtlas(fleck, [for (final (o, r) in flecken) RSTransform(r / 32, 0, o.dx - r, o.dy - r)], List.filled(flecken.length, const Rect.fromLTWH(0, 0, 64, 64)), null, null, null, Paint()..filterQuality = FilterQuality.low)
        ..drawImageRect(bunt, ganz(bunt), p.bild, Paint()
          ..filterQuality = FilterQuality.medium
          ..blendMode = BlendMode.srcIn)
        ..restore();
    }
    // Alles, was sich bewegt, in den Einheiten der Karte.
    c
      ..save()
      ..translate(p.bild.left, p.bild.top)
      ..scale(p.m)
      ..translate(0, Kartenplan.zeitung);
    for (final x in s.zeichen) {
      _lebendig(c, s, x, t);
    }
    if (s.kante case final k? when z._kante >= 0) {
      final x = s.uebrig;
      x.art == 'seilbahn' ? Kartenmaler.hinaus(c, k, z._kante, t) : _geht(c, x.art, k, z._kante, t);
    }
    if (s.glimmt case final id? when s.hand == null || !s.das(id).fehlt) {
      if (id == 'fetzen') {
        maleTippRing(c, z.fetzenort + const Offset(0, 3), t, r: 7);
      } else {
        final x = s.das(id);
        for (final (i, o) in [if (x.weg.isNotEmpty) x.weg.first else ...x.orte, if (x.fehlt) const Offset(28, 1)].indexed) {
          if (!s.an.contains((id, i))) maleTippRing(c, o, t, r: 5);
        }
      }
    }
    if (s.alle) Kartenmaler.fetzen(c, z.fetzenort - Offset(0, 3 * (1 - z._raus)), z._fetzen, z.widget.szene.text('wort', '?'), t);
    c.restore();
    Kartenmaler.glas(c, p.bild);
    c.restore();
    // Die Schilder.
    for (final (i, x) in s.zeichen.indexed) {
      final r = p.schilder[i], weg = s.hand == x.id && z._traegt || s.unterwegs == x.id, fertig = s.fertige.contains(x.id);
      Kartenmaler.schild(c, r, x.name.isEmpty ? '' : x.name, p.k);
      final o = Offset(r.center.dx, r.top + r.height * 0.4), k = p.k * math.min(1, r.width / (15 * p.k));
      if (!weg) Kartenmaler.symbol(c, x.art, o, k, t: fertig ? t : 0);
      if (fertig || weg) c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(1.1 * p.k)), Paint()..color = weg ? const Color(0x22000000) : const Color(0x6610201C));
      if (s.hand == x.id && !z._traegt || s.glimmt == x.id) {
        c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.5 * p.k), Radius.circular(1.5 * p.k)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5 * p.k
          ..color = Kartenmaler.golden.withValues(alpha: 0.7 + 0.3 * math.sin(t * 5)));
      }
    }
    if (!z._begonnen) maleTippRing(c, p.schilder.first.center, t, r: 7 * p.k);
    if (s.hand case final id? when z._traegt || z.zeigerSichtbar) {
      Kartenmaler.symbol(c, s.das(id).art, z._zeiger - Offset(0, z._traegt ? 3.4 * p.k : 0), p.k * 1.15, t: t);
    } else if (z.zeigerSichtbar && !s.geschafft) {
      maleZeiger(c, z._zeiger);
    }
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _lebendig(Canvas c, LandkarteSpiel s, Zeichen x, double t) {
    final seit = z._seit[x.id];
    if (x.weg.isNotEmpty) {
      final faehrt = s.unterwegs == x.id;
      if (!faehrt && seit == null) return;
      // Wer angekommen ist, fährt von selbst immer wieder hin und her.
      final lang = x.lang, von = x.art == 'zug' ? math.min(9.8, lang) : 0.0, wo = faehrt ? s.weg : von + (lang - von) * (0.5 + 0.5 * math.cos((seit ?? 0) * 9 / lang)), vor = faehrt || math.sin((seit ?? 0) * 9 / lang) < 0;
      void wagen(double an) {
        if (an < -0.01 || an > lang + 0.01) return;
        final o = x.bei(an), r = x.bei(an + 0.6) - x.bei(an - 0.6), rechts = r.dx >= 0;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(rechts ? r.direction : r.direction - math.pi);
        Kartenmaler.figur(c, 'zug', const Offset(0, -0.5), 1.05, rechts: rechts);
        c.restore();
      }

      if (x.art == 'zug') {
        for (final an in const [9.8, 4.9, 0.0]) {
          wagen(wo - an);
        }
      } else {
        final r = x.bei(wo + 0.6) - x.bei(wo - 0.6);
        Kartenmaler.figur(c, x.art, x.bei(wo) - Offset(0, x.art == 'wanderer' ? 1.2 : 0.4), 1.25, rechts: vor ? r.dx >= 0 : r.dx < 0, t: t);
      }
      return;
    }
    for (final (i, o) in x.orte.indexed) {
      if (!s.an.contains((x.id, i))) continue;
      switch (x.art) {
        case 'ente':
          final a = (seit ?? 0) * 0.7, q = o + Offset(3.6 * math.sin(a), 2 * math.sin(a * 2) * 0.6);
          for (final d in const [0.0, 0.5]) {
            final w = (t * 0.7 + d) % 1.0;
            c.drawOval(Rect.fromCenter(center: q + const Offset(0, 0.8), width: 4 + 4 * w, height: 1.3 + 1.6 * w), Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.18
              ..color = Color.fromRGBO(240, 250, 252, 0.7 * (1 - w)));
          }
          Kartenmaler.figur(c, 'ente', q, 1.1, rechts: math.cos(a) >= 0, t: t);
        default:
          Kartenmaler.figur(c, x.art, o, 1, t: t + i, wach: true);
      }
    }
  }

  /// Etwas anderes als eine Seilbahn geht über die Kante davon.
  void _geht(Canvas c, String art, double x, double seit, double t) {
    final a = (seit * 0.22).clamp(0.0, 1.0);
    Kartenmaler.figur(c, art, Offset(x + 3 * a, 2.5 - 13 * a), 1.3, t: t, wach: true);
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
