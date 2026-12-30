import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/klebelade.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'klebelade_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Band schneiden und kleben, Stück für Stück in der richtigen Reihenfolge ([KlebeladeSpiel]).
class Klebelade extends StatefulWidget {
  const Klebelade({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Klebelade> createState() => _KlebeladeState();
}

/// Woran gerade jemand anfasst.
enum _Griff { band, klinge, streifen }

class _KlebeladeState extends HandgriffZustand<Klebelade> {
  late final _spiel = KlebeladeSpiel(widget.szene);

  /// Für Tests.
  KlebeladeSpiel get spiel => _spiel;
  Klebeplan get plan => _plan!;

  Klebeplan? _plan;
  Size? _groesse;
  double _dichte = 2;
  ui.Image? _raum;
  final _karten = <int, ui.Image>{};
  Offset _zeiger = Offset.zero, _davor = Offset.zero;
  Duration _um = Duration.zero;
  final _uhr = Stopwatch()..start();
  bool _begonnen = false, _ende = false;
  _Griff? _griff;

  /// Wie weit die Klinge schon durch ist, wie weit die Karte schon fort ist, wie laut es gerade ist, und wie weit das Band umgedreht ist.
  double _schnitt = 0, _pegel = 0, _dreh = 0, _spulte = 0, _wende = 1;
  final _weg = <int, double>{};
  double _wackel = 0, _zuletzt = -1;
  int? _falsch, _bei;
  final _gesagt = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_raum, ..._karten.values]) {
      b.dispose();
    }
    _karten.clear();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _spiel.phase == Klebephase.waehlt ? _karteBei(p) : null;

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Klebeplan(frei, flaeche, _spiel.stuecke.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.karte(0).center;
    _wegDamit();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Klebemaler.raum(c, p);
    });
  }

  ui.Image _karte(int i) => _karten[i] ??= () {
    final g = _plan!.karte(0).size, m = einheit * _dichte;
    return rastere(Size(g.width + 2, g.height + 2) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1, g.height / 2 + 1);
      Klebemaler.karte(c, g, _spiel.stuecke[i], i);
    });
  }();

  int? _karteBei(Offset p) {
    for (final (n, i) in _spiel.haken.indexed) {
      if (i >= _spiel.stand && i != _spiel.hand && _plan!.karte(n).inflate(0.3).contains(p)) return i;
    }
    return null;
  }

  /// Wie weit [p] schon am Schlitz entlang ist, von der Klinge bis ans andere Ende.
  double _amSchlitz(Offset p) {
    final q = _plan!.hinein(p) - Klebemaler.klinge;
    return (q.dx - q.dy) / (4 * -Klebemaler.klinge.dx);
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _davor = p;
    _um = _uhr.elapsed;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel, q = _plan!.hinein(p);
    switch (s.phase) {
      case Klebephase.waehlt:
        if (_karteBei(p) case final i?) {
          _falsch = i;
          _hoere(s.nimm(i));
        }
      case Klebephase.zieht:
        // Die Klinge liegt unten am Schlitz, sonst fasst man das Band an.
        if ((q - Klebemaler.klinge).distance < 4.6 && q.dy > 2.6) {
          _griff = _Griff.klinge;
          _schnitt = 0;
        } else if (q.dy.abs() < 9) {
          _griff = _Griff.band;
        }
      case Klebephase.klebt:
        if (q.dy.abs() < 9) _griff = _Griff.streifen;
      case _:
        break;
    }
  }

  @override
  void bewege(Offset p) {
    final von = _davor, jetzt = _uhr.elapsed, dt = math.max(0.008, (jetzt - _um).inMicroseconds / 1e6);
    _zeiger = _davor = p;
    _um = jetzt;
    lebe();
    if (!gedrueckt) {
      final i = _karteBei(p);
      if (i != _bei) setState(() => _bei = i);
      return;
    }
    final m = _plan!.mass, d = (p.dx - von.dx) / m;
    switch (_griff) {
      case _Griff.band:
        // Erst wenn wirklich gezogen wird, zählt es. Antippen dreht um.
        if (!gezogen) return;
        if (_spiel.verkehrt && !_gesagt.add('verkehrt')) return;
        _hoere(_spiel.ziehe(d, d.abs() / dt));
      case _Griff.klinge:
        final a = _amSchlitz(p).clamp(0.0, 1.0);
        if (a < _schnitt) return;
        _schnitt = a;
        if (a > 0.86) {
          _griff = null;
          _schnitt = 0;
          _hoere(_spiel.schneide());
        } else if (a > 0.3 && !_spiel.trifft) {
          _griff = null;
          _schnitt = 0;
          _hoere(_spiel.schneide());
        }
      case _Griff.streifen:
        final weit = (p - von).distance / m;
        if (weit > 0.3) streicht();
        _hoere(_spiel.reibe(weit));
      case null:
        break;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    final g = _griff;
    _griff = null;
    _schnitt = 0;
    lebe();
    if (!kurz) return;
    switch (g) {
      case _Griff.klinge:
        _hoere(_spiel.schneide());
      case _Griff.band when _spiel.verkehrt:
        _hoere(_spiel.wende());
      case _Griff.streifen:
        _hoere(_spiel.reibe(5));
      case _:
        break;
    }
  }

  @override
  void verwerfe() {
    _griff = null;
    _schnitt = 0;
  }

  void _hoere(Klebeding? was) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, w = widget.szene, b = s.hand == null ? null : s.stuecke[s.hand!];
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sagt(String feld, String sonst) => w.text(feld).isEmpty ? melde(sonst) : melde(w.text(feld), wer: w.text('wer'));
    switch (was) {
      case Klebeding.genommen:
        Haptics.selection();
        klinge('hand_band', 0.5);
        _weg[s.hand!] = 0;
        _griff = null;
        _wende = 1;
        if (s.verkehrt) {
          sagt('verkehrt', l.handgriff_klebelade_verkehrt);
        } else if (b!.zart) {
          sagt('zart', l.handgriff_klebelade_zart);
        } else if (_gesagt.add('strich')) {
          sagt('strich', l.handgriff_klebelade_strich);
        } else {
          melde(null);
        }
      case Klebeding.frueh:
        Haptics.medium();
        klinge('regung_taste', 0.4);
        _wackel = 0.5;
        final t = s.stuecke[_falsch!].frueh;
        t.isEmpty ? melde(l.handgriff_klebelade_frueh) : melde(t, wer: w.text('wer'));
      case Klebeding.verkehrt:
        Haptics.light();
        klinge('regung_taste', 0.3);
        sagt('verkehrt', l.handgriff_klebelade_verkehrt);
      case Klebeding.gedreht:
        Haptics.light();
        klinge('hand_band', 0.6, 1.2);
        _wende = 0;
        _gesagt.add('strich') ? sagt('strich', l.handgriff_klebelade_strich) : melde(null);
      case Klebeding.rauscht:
        _pegel = math.max(_pegel, 0.45);
        // Rückwärts klingt alles gleich, nämlich tiefer.
        if (b!.klang.isNotEmpty) klinge(b.klang, 0.22, 0.7 + 0.12 * (s.ort.abs() % 4));
      case Klebeding.zart:
        Haptics.medium();
        klinge('folie', 0.5);
        sagt('zart', l.handgriff_klebelade_zart);
      case Klebeding.trifft:
        Haptics.selection();
        klinge('rasten', 0.6);
      case Klebeding.daneben:
        Haptics.medium();
        klinge('regung_taste', 0.4);
        sagt('daneben', l.handgriff_klebelade_daneben);
      case Klebeding.geschnitten:
        Haptics.light();
        klinge('ding_schnitt', 0.7);
        _gesagt.add('reiben') ? sagt('reiben', l.handgriff_klebelade_reiben) : melde(null);
      case Klebeding.klebt:
        Haptics.light();
        klinge('spule', 0.6);
        zeigeEffekt(_plan!.schlitz, funkeln: true);
        _zuletzt = -1;
        _griff = null;
        melde(b!.gut.isEmpty ? null : b.gut);
      case Klebeding.weiter:
        klinge('bandstopp', 0.3);
      case Klebeding.fertig:
        Haptics.heavy();
        klinge('bandstopp', 0.5);
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), phase = _spiel.phase, was = _spiel.tipp();
    _hoere(was);
    if (phase == Klebephase.waehlt && was == null) melde(l.handgriff_klebelade_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, phase = s.phase, zu = s.fertig;
    if (s.schritt(dt, haelt: _griff == _Griff.band) case final was?) _hoere(was);
    _wackel = math.max(0, _wackel - dt);
    _wende = math.min(1, _wende + dt / 0.35);
    if (s.phase == Klebephase.spult) {
      // Dreimal hört man, was darauf ist, und der Zeiger tanzt dazu.
      final n = (s.seit / 0.62).floor(), b = s.stuecke[s.hand!];
      if (n > _zuletzt && n < 4) {
        _zuletzt = n.toDouble();
        _pegel = const [0.8, 0.62, 0.95, 0.7][n];
        if (b.klang.isNotEmpty) Klang.instanz.spiele(b.klang, laut: 0.55, tonhoehe: const [1.0, 1.06, 0.95, 1.02][n], spuerbar: false);
      }
      _dreh -= dt * 5 * math.sin(math.min(1, s.seit / KlebeladeSpiel.spulzeit) * math.pi);
    }
    _spulte += (s.stand + (s.phase == Klebephase.spult ? s.seit / KlebeladeSpiel.spulzeit : 0) - _spulte) * (1 - math.exp(-dt * 10));
    _pegel *= math.exp(-dt * 2.6);
    for (final i in [..._weg.keys]) {
      _weg[i] = math.min(1, _weg[i]! + dt / 0.4);
    }
    if (phase != s.phase || zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: switch (s.phase) {
        Klebephase.fertig => '',
        Klebephase.waehlt => widget.szene.text('auftrag', l.handgriff_klebelade_auftrag),
        Klebephase.zieht => s.verkehrt ? l.handgriff_klebelade_dreh : l.handgriff_klebelade_zieh,
        Klebephase.klebt => l.handgriff_klebelade_reib,
        Klebephase.spult => l.handgriff_klebelade_hoer,
      },
      stand: '${s.stand} / ${s.stuecke.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Klebeplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_klebelade_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('klebelade-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('klebelade-flaeche'), maler: () => _Maler(this), cursor: _bei == null || s.phase != Klebephase.waehlt ? SystemMouseCursors.basic : SystemMouseCursors.click),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KlebeladeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, voll(z._raum!), ganz, fein);

    // Spule und Zeiger.
    c
      ..drawPath(Path()
        ..moveTo(p.hoch ? -1 : p.lade.left - 1, p.lade.bottom + 0.4)
        ..quadraticBezierTo(p.spule.dx - p.radius - 1, p.spule.dy - p.radius, p.spule.dx - p.radius * 0.5, p.spule.dy + p.radius * 0.2), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = s.stand > 0 || s.phase == Klebephase.spult ? const Color(0xFF6B4630) : const Color(0x00000000))
      ..save()
      ..translate(p.spule.dx, p.spule.dy);
    Klebemaler.spule(c, p.radius, z._spulte, z._dreh);
    c.restore();
    Klebemaler.nadel(c, p.zeiger, 0.06 + z._pegel * (0.85 + 0.15 * math.sin(t * 23)));

    // Die Karten, die noch hängen.
    final matt = s.phase != Klebephase.waehlt;
    for (final (n, i) in s.haken.indexed) {
      final weg = z._weg[i] ?? (i < s.stand ? 1.0 : 0.0);
      if (weg >= 1) continue;
      final r = p.karte(n), b = z._karte(i), wackel = z._wackel > 0 && z._falsch == i ? math.sin(z._wackel * 40) * z._wackel : 0.0, x = Curves.easeIn.transform(weg), o = Offset.lerp(r.center, p.schlitz + Offset(p.lade.width * 0.3, 0), x)!, an = z._bei == i && !matt;
      c
        ..save()
        ..translate(o.dx + wackel, o.dy - (an ? 0.3 : 0))
        ..rotate(const [-0.012, 0.014, 0.01, -0.016, 0.016, -0.01, -0.014, 0.012][n % 8])
        ..scale(1 - 0.4 * x)
        ..drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: r.width + 2, height: r.height + 2), Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, (matt && weg == 0 ? 0.55 : 1) * (1 - x)));
      if (s.glimmt == i) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), const Radius.circular(0.7)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = Color.fromRGBO(140, 240, 155, 0.7 + 0.3 * math.sin(t * 6)));
      }
      c.restore();
    }

    // Das Band in der Lade.
    c
      ..save()
      ..clipRect(p.lade.inflate(6))
      ..clipRect(Rect.fromLTRB(p.hoch ? -1 : p.lade.left, -1, p.g.width + 1, p.g.height + 1))
      ..translate(p.schlitz.dx, p.schlitz.dy)
      ..scale(p.mass);
    const l = Klebemaler.laenge;
    final lauf = s.phase == Klebephase.spult ? -l * Curves.easeInOut.transform((s.seit / KlebeladeSpiel.spulzeit).clamp(0.0, 1.0)) : 0.0;
    if (s.stand > 0) {
      Klebemaler.stueck(c, s.stuecke[s.stand - 1], -l + lauf);
      if (lauf < 0 && s.stand > 1) Klebemaler.kleber(c, -l + lauf, 1, 1);
    }
    switch (s.phase) {
      case Klebephase.zieht:
        final kommt = Curves.easeOut.transform((s.seit / 0.4).clamp(0.0, 1.0)), auf = math.cos(z._wende * math.pi).abs();
        c
          ..save()
          ..translate(30 * (1 - kommt), 0);
        if (z._wende < 1) c.scale(1, math.max(0.05, auf));
        Klebemaler.stueck(c, s.stuecke[s.hand!], s.ort, roh: true, glanz: s.verkehrt || z._wende < 0.5);
        c.restore();
        if (s.verkehrt && s.seit > 1) maleTippRing(c, const Offset(14, 0), t, r: 6);
        final dran = z._griff == _Griff.klinge;
        if (s.trifft && !dran) maleTippRing(c, Klebemaler.klinge, t, r: 6);
        Klebemaler.messer(c, z._schnitt, dran);
      case Klebephase.klebt:
        Klebemaler.stueck(c, s.stuecke[s.hand!], 1.6 * (1 - Curves.easeOut.transform((s.seit / 0.4).clamp(0.0, 1.0))));
        Klebemaler.rest(c, s.seit / 0.45);
        if (s.stand > 0 || s.seit > 0.2) Klebemaler.kleber(c, 0, s.fest, (s.seit - 0.2) / 0.25);
        if (s.seit > 0.6 && s.fest < 0.05) maleTippRing(c, Offset.zero, t, r: 6);
      case Klebephase.spult:
        Klebemaler.stueck(c, s.stuecke[s.hand!], lauf);
        Klebemaler.kleber(c, lauf, 1, 1);
      case _:
        break;
    }
    c.restore();

    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
