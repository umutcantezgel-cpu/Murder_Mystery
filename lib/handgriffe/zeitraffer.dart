import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/zeitraffer.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zeitraffer_spiel.dart';
import 'zustand.dart';

/// An der Uhr drehen und sagen, wessen Hand in den Lücken des Films war ([ZeitrafferSpiel]).
class Zeitraffer extends StatefulWidget {
  const Zeitraffer({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Zeitraffer> createState() => _ZeitrafferState();
}

class _ZeitrafferState extends HandgriffZustand<Zeitraffer> {
  late final _spiel = ZeitrafferSpiel(widget.szene);

  /// Für Tests.
  ZeitrafferSpiel get spiel => _spiel;
  Zeitplan get plan => _plan!;

  Zeitplan? _plan;
  Size? _groesse;
  double _dichte = 2;
  ui.Image? _raum, _uhr;
  final _karten = <int, ui.Image>{};
  Offset _zeiger = Offset.zero, _davor = Offset.zero;
  bool _begonnen = false, _ende = false, _dreht = false;

  /// Wie die Kurbel gegen die Lücke federt, und wie weit jede Karte schon weg ist.
  double _feder = 0, _heute = 0;
  final _weg = <int, double>{};
  int? _bei;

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
    for (final b in [?_raum, ?_uhr, ..._karten.values]) {
      b.dispose();
    }
    _karten.clear();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _karteBei(p) ?? (_anUhr(p) ? _spiel : null);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Zeitplan(frei, flaeche, _spiel.schritte.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.uhr;
    _wegDamit();
    final m = p.mass * einheit * d, u = einheit * d, r = p.radius + 3.4;
    _raum = rastere(const Size(62, 48) * m, (c) {
      c
        ..scale(m)
        ..translate(1, 1);
      Zeitmaler.zimmer(c);
    });
    _uhr = rastere(Size(2 * r, 2 * r) * u, (c) {
      c
        ..scale(u)
        ..translate(r, r);
      Zeitmaler.uhr(c, p.radius);
    });
  }

  ui.Image _karte(int i) => _karten[i] ??= () {
    final g = _plan!.karte(_spiel.marken.indexOf(i)).size, m = einheit * _dichte;
    return rastere(Size(g.width + 2, g.height + 2) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1, g.height / 2 + 1);
      Zeitmaler.karte(c, g, _spiel.schritte[i].griff);
    });
  }();

  bool _anUhr(Offset p) => (p - _plan!.uhr).distance < _plan!.radius + 4;

  int? _karteBei(Offset p) {
    for (final (n, i) in _spiel.marken.indexed) {
      if (i >= _spiel.stand && _plan!.karte(n).inflate(0.4).contains(p)) return i;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _davor = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    if (_anUhr(p)) {
      _dreht = true;
      return;
    }
    if (_karteBei(p) case final i?) _nimm(i);
  }

  @override
  void bewege(Offset p) {
    final von = _davor - _plan!.uhr, nach = p - _plan!.uhr;
    _zeiger = _davor = p;
    lebe();
    if (!gedrueckt) {
      final i = _karteBei(p);
      if (i != _bei) setState(() => _bei = i);
    }
    if (!_dreht || von.distance < 1.5 || nach.distance < 1.5) return;
    final w = math.atan2(von.dx * nach.dy - von.dy * nach.dx, von.dx * nach.dx + von.dy * nach.dy);
    if (_spiel.wartet && w > 0) _feder = math.min(0.3, _feder + w * 0.25);
    _hoere(_spiel.dreh(w));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    final d = _dreht;
    _dreht = false;
    lebe();
    if (d && kurz) _hoere(_spiel.lauf());
  }

  @override
  void verwerfe() => _dreht = false;

  /// Mit dem Mausrad geht es auch.
  void _rad(double d) {
    if (!_begonnen) setState(() => _begonnen = true);
    if (_spiel.wartet && d > 0) _feder = 0.2;
    _hoere(_spiel.dreh((d / 180).clamp(-0.6, 0.6)));
    lebe();
  }

  void _nimm(int i) {
    final war = _spiel.wartet;
    if (!war) {
      // Noch nicht an der Lücke: Dann läuft der Film erst einmal dorthin.
      if (!_spiel.laeuft) _hoere(_spiel.lauf());
      return;
    }
    _hoere(_spiel.nimm(i));
  }

  void _hoere(Zeitding? was) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Zeitding.tick:
        Haptics.selection();
        return klinge('rasten', 0.22, 1.4);
      case Zeitding.stoss:
        Haptics.light();
        _feder = math.max(_feder, 0.24);
        klinge('bandstopp', 0.25, 1.3);
        if (meldung == null) melde(s.schritte[s.stand].nachher);
      case Zeitding.los:
        klinge('rasten', 0.4);
      case Zeitding.genommen:
        Haptics.medium();
        klinge('zettel', 0.5);
        _weg[s.stand - 1] = 0;
        s.laeuft = true;
        zeigeEffekt(_plan!.karte(s.marken.indexOf(s.stand - 1)).center, funkeln: true);
        melde(s.schritte[s.stand - 1].text);
      case Zeitding.frueh:
        Haptics.medium();
        klinge('regung_taste', 0.4);
        final t = s.schritte[s.falsch!].frueh;
        melde(t.isEmpty ? l.handgriff_zeitraffer_frueh : t);
      case Zeitding.halt:
        Haptics.light();
        klinge('bandstopp', 0.5);
        melde(s.schritte[s.stand].nachher);
      case Zeitding.fertig:
        Haptics.heavy();
        klinge('bandstopp', 0.6, 0.8);
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), wartete = _spiel.wartet, was = _spiel.tipp();
    _hoere(was);
    if (wartete && was == null) melde(l.handgriff_zeitraffer_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, stand = s.stand, wartete = s.wartet, zu = s.fertig, irrte = s.irrt > 0;
    if (s.schritt(dt) case final was?) _hoere(was);
    _feder *= math.exp(-dt * 9);
    if (s.geschafft && s.seit > 0.9) _heute = math.min(1, _heute + dt / 1.2);
    for (final i in [..._weg.keys]) {
      _weg[i] = math.min(1, _weg[i]! + dt / 0.45);
    }
    // Vorwärts hört man, was die Hände tun.
    if (s.ort > _davorOrt) {
      for (final (n, x) in s.schritte.indexed) {
        for (final (u, name, laut) in _klaenge[x.griff]!) {
          if (_davorOrt < n + u && s.ort >= n + u) Klang.instanz.spiele(name, laut: laut, spuerbar: false);
        }
      }
    }
    _davorOrt = s.ort;
    if (stand != s.stand || wartete != s.wartet || zu != s.fertig || irrte != s.irrt > 0) setState(() {});
    return true;
  }

  double _davorOrt = 0;
  static const _klaenge = <Zeitgriff, List<(double, String, double)>>{
    Zeitgriff.feder: [(0.1, 'feder', 0.4), (0.3, 'feder', 0.4), (0.5, 'feder', 0.4), (0.74, 'hand_blatt', 0.5), (0.92, 'blatt', 0.4)],
    Zeitgriff.schere: [(0.18, 'hand_blatt', 0.4), (0.35, 'regung_schere', 0.6), (0.51, 'regung_schere', 0.6), (0.78, 'blatt', 0.4)],
    Zeitgriff.suche: [(0.12, 'schublade', 0.5), (0.34, 'schublade', 0.5), (0.56, 'schublade', 0.5), (0.72, 'hand_blatt', 0.6)],
    Zeitgriff.ordnung: [(0.08, 'schublade', 0.35), (0.18, 'schublade', 0.35), (0.28, 'schublade', 0.35), (0.4, 'blatt', 0.4), (0.52, 'hand_blatt', 0.4)],
    Zeitgriff.tee: [(0.2, 'ding_tasse', 0.5), (0.34, 'feder', 0.4), (0.56, 'feder', 0.4), (0.78, 'feder', 0.4)],
    Zeitgriff.donner: [(0.22, 'donner', 0.7)],
    Zeitgriff.besuch: [(0.12, 'ticken', 0.5), (0.62, 'hand_blatt', 0.25)],
  };

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: s.geschafft ? '' : (s.wartet ? (_begonnen ? l.handgriff_zeitraffer_wer : widget.szene.text('auftrag', l.handgriff_zeitraffer_wer)) : l.handgriff_zeitraffer_dreh),
      stand: '${s.stand} / ${s.schritte.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Zeitplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_zeitraffer_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zeitraffer-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zeitraffer-flaeche'), maler: () => _Maler(this), onRad: _rad, cursor: _bei == null ? SystemMouseCursors.basic : SystemMouseCursors.click),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZeitrafferState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawRect(ganz, Paint()..shader = ui.Gradient.radial(p.uhr, 60, const [Color(0xFF3A2A20), Color(0xFF150E0B)]));

    // Der Film.
    final (n, u) = s.bild;
    final streifen = z.widget.szene.text('streifen');
    void film(int n, double u, {double heute = 0}) {
      c
        ..save()
        ..translate(p.film.left, p.film.top)
        ..scale(p.mass);
      Zeitmaler.bild(c, z._raum!, Filmbild(s, n, u, t), streifen: streifen, heute: heute);
      c.restore();
    }

    Zeitmaler.rand(c, p, s.ort);
    c
      ..save()
      ..clipRect(p.film);
    film(n, u);
    // Was nach der Lücke kommt, sieht man nur kurz.
    if (s.wartet && s.blick > 0) {
      const b = ZeitrafferSpiel.blickzeit;
      final x = b - s.blick, a = (x / 0.3).clamp(0.0, 1.0) * (s.blick / 0.4).clamp(0.0, 1.0);
      c.saveLayer(p.film, Paint()..color = Color.fromRGBO(0, 0, 0, a));
      film(s.stand, 1);
      c.restore();
      Zeitmaler.kratzer(c, p.film, t, a);
    } else if (s.wartet) {
      Zeitmaler.kratzer(c, p.film, t, 0.35);
    }
    // Am Ende reißt der Film, und es ist heute.
    if (s.geschafft || s.ort > s.schritte.length - 0.12) {
      final a = s.geschafft ? 1.0 : ((s.ort - s.schritte.length + 0.12) / 0.12).clamp(0.0, 1.0);
      if (z._heute < 1) c.drawRect(p.film, Paint()..color = Color.fromRGBO(8, 6, 8, a));
      if (z._heute > 0) {
        c.saveLayer(p.film, Paint()..color = Color.fromRGBO(0, 0, 0, z._heute));
        film(s.schritte.length - 1, 1, heute: 1);
        c.restore();
      }
    }
    c.restore();

    // Die Karten.
    for (final (n, i) in s.marken.indexed) {
      final weg = i < s.stand ? (z._weg[i] ?? 1) : 0.0;
      if (weg >= 1) continue;
      final r = p.karte(n), b = z._karte(i), irrt = s.falsch == i ? math.sin(s.irrt * 26) * s.irrt : 0.0, an = z._bei == i && s.wartet, x = Curves.easeIn.transform(weg), o = Offset.lerp(r.center, p.film.center, x)!;
      c
        ..save()
        ..translate(o.dx + irrt, o.dy - (an ? 0.4 : 0))
        ..scale(1 + (an ? 0.04 : 0) + 0.3 * x)
        ..drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: r.width + 2, height: r.height + 2), Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, (s.wartet || weg > 0 ? 1.0 : 0.45) * (1 - x)));
      if (s.glimmt == i) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), const Radius.circular(0.9)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = Color.fromRGBO(140, 240, 155, 0.7 + 0.3 * math.sin(t * 6)));
      }
      c.restore();
    }

    // Die Uhr.
    final r = p.radius + 3.4, d = p.radius;
    c.drawImageRect(z._uhr!, voll(z._uhr!), Rect.fromCircle(center: p.uhr, radius: r), fein);
    c
      ..save()
      ..translate(p.uhr.dx, p.uhr.dy);
    Zeitmaler.zeiger(c, d, s.um(s.ort) + 6 * z._feder);
    c.restore();
    if (!s.geschafft) {
      Zeitmaler.griff(c, p.griff(s.ort + z._feder * 0.3), s.wartet);
      if (!z._begonnen || !s.wartet && !s.laeuft && !z._dreht) maleTippRing(c, p.griff(s.ort), t, r: 5);
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
