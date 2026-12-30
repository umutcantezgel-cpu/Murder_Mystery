import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mime.dart' show Haltung;
import 'bild/querschnitt.dart';
import 'handgriff.dart';
import 'querschnitt_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Wer war wo? Kleine Figuren in ein aufgeschnittenes Haus stellen ([QuerschnittSpiel]).
class Querschnitt extends StatefulWidget {
  const Querschnitt({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Querschnitt> createState() => _QuerschnittState();
}

class _QuerschnittState extends HandgriffZustand<Querschnitt> {
  late final _spiel = QuerschnittSpiel(_mitNamen());

  /// Für Tests.
  QuerschnittSpiel get spiel => _spiel;
  Querschnittplan get plan => _plan!;

  Querschnittplan? _plan;
  Querschnittmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false;

  /// Wen man gerade trägt, wen man nur angetippt hat, und welches Zimmer.
  Puppe? _traegt, _gewaehlt;
  Hausplatz? _zimmer;

  /// Wo jede Figur mit dem Fuß steht und wie groß sie dort ist.
  final _orte = <Offset>[], _mass = <double>[];
  final _haltung = <Haltung?>[];

  /// Wie hell die Laterne brennt, und wohin das Hörrohr im Schacht zeigt und auf welcher Höhe es hängt.
  double _laterne = 0;
  Offset _rohr = Offset.zero;

  Map<String, Object?> _mitNamen() {
    final schilder = widget.szene.worte('schilder');
    var i = 0;
    return {
      ...widget.szene,
      'plaetze': [
        for (final p in widget.szene.liste('plaetze')) p['wer'] == null || '${p['name'] ?? ''}'.isNotEmpty ? p : {...p, 'name': i < schilder.length ? schilder[i++] : _kurz(widget.leute?.call('${p['wer']}')?.name ?? '')},
      ],
    };
  }

  /// Auf dem Brett ist nur für einen Namen Platz.
  static String _kurz(String n) {
    const titel = {'Lady', 'Lord', 'Mrs', 'Mr', 'Miss', 'Frau', 'Herr', 'Doktor', 'Dr', 'Dr.', 'Ms.', 'Mr.', 'Mrs.', 'Doctor', 'Die', 'The'};
    final t = n.split(' ').where((w) => w.isNotEmpty).toList();
    if (t.length < 2) return n;
    // „Lady Constance Ravensmoor“, „Frau Doktor Yilmaz“, „Pell“.
    final ohne = t.where((w) => !titel.contains(w)).toList();
    if (ohne.isEmpty) return n;
    return t.length == ohne.length ? ohne.first : (ohne.length > 1 ? ohne.first : ohne.last);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Object? dingBei(Offset p) => _gewaehlt == null ? _puppeBei(p) : _puppeBei(p) ?? _spiel.plaetze.where((x) => x.drin == null && _plan!.zellen[x.nr].contains(p)).firstOrNull;

  @override
  Offset get zeiger => _zeiger;

  LookDef? _look(int i) {
    final j = widget.szene.liste('plaetze')[_spiel.puppen[i].platz], sonst = widget.leute?.call('${j['wer']}')?.look;
    return j['look'] == null ? sonst : LookDef.fromJson({...?sonst?.toJson(), ...(j['look']! as Map).cast<String, dynamic>()});
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final form = Hausform.values.asNameMap()[widget.szene.text('form', 'haus')] ?? Hausform.haus;
    final p = _plan = Querschnittplan(frei, flaeche, _spiel.plaetze.length, _spiel.puppen.length, form);
    _maler?.dispose();
    final m = _maler = Querschnittmaler(p, _spiel, _look, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _haltung
      ..clear()
      ..addAll([for (final _ in _spiel.puppen) null]);
    _orte
      ..clear()
      ..addAll([for (final q in _spiel.puppen) q.steht == null ? m.fuss(q.nr) : p.kante(q.steht!.nr)]);
    _mass
      ..clear()
      ..addAll([for (final q in _spiel.puppen) q.steht == null ? m.klein : 1]);
    if (!_begonnen) _zeiger = _weiter;
    _rohr = _rohrziel;
  }

  Offset get _rohrziel {
    final p = _plan!, s = _spiel, r = p.schacht;
    if (r == null) return Offset.zero;
    final x = s.plaetze.reduce((a, b) => b.seit < a.seit ? b : a), o = p.zellen[x.nr].center;
    return o.dy > r.bottom || (o.dx - r.center.dx).abs() < 2 ? Offset(math.pi / 2, p.zellen[x.nr].top - 3.2) : Offset(o.dx < r.center.dx ? math.pi : 0, o.dy);
  }

  Offset get _weiter => _spiel.wartende.isEmpty ? _plan!.haus.center : _plan!.warten[_spiel.wartende.first.nr].center;

  // ------------------------------------------------------------------- Finger

  Puppe? _puppeBei(Offset p) => _spiel.wartende.where((q) => _plan!.warten[q.nr].contains(p)).firstOrNull;
  Hausplatz? _zimmerBei(Offset p) => _spiel.plaetze.where((x) => _plan!.zellen[x.nr].contains(p)).firstOrNull;

  /// Wohin man die Figur gerade hält: Der Finger zählt, sonst sie selbst.
  Hausplatz? get _davor => _traegt == null || !_zieht ? null : _zimmerBei(_zeiger) ?? _zimmerBei(_orte[_traegt!.nr] - Offset(0, 3 * _plan!.u));

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    _von = p;
    _zieht = false;
    _traegt = _puppeBei(p);
    _zimmer = _traegt == null ? _zimmerBei(p) : null;
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    final q = _traegt;
    if (!gedrueckt || q == null || _zieht || (p - _von).distance < 1.4) return;
    _zieht = true;
    _gewaehlt = null;
    Haptics.selection();
    _klinge('hand_kiste', 0.35, 1.5);
    _hoere(_spiel.frage(q), q);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final q = _traegt, x = _zimmer, davor = _davor, zog = _zieht;
    _traegt = null;
    _zimmer = null;
    _zieht = false;
    if (q != null) {
      if (zog) {
        if (davor != null) {
          _hoere(_spiel.stelle(q, davor), q);
        } else {
          _klinge('hand_kiste', 0.3, 1.3);
        }
        return;
      }
      setState(() => _gewaehlt = _gewaehlt == q ? null : q);
      if (_gewaehlt != null) _hoere(_spiel.frage(q), q);
      return;
    }
    if (x == null || !_plan!.zellen[x.nr].inflate(1).contains(p)) return;
    if (_gewaehlt case final g? when x.drin == null) {
      setState(() => _gewaehlt = null);
      return _hoere(_spiel.stelle(g, x), g);
    }
    if (x.drin case final d? when d.fest) return _hoere(Hausding.redet, d);
    _hoere(_spiel.besuche(x), null, x);
  }

  @override
  void verwerfe() {
    _traegt = null;
    _zimmer = null;
    _zieht = false;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _spielt(String n) => n.startsWith('szene_') || n.startsWith('fern_') || n.startsWith('stimme_') ? Klang.instanz.einmal(n, laut: 0.8) : _klinge(n, 0.8);

  void _hoere(Hausding? was, [Puppe? q, Hausplatz? x]) {
    if (was == null) return;
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Hausding.redet:
        Haptics.selection();
        melde(q!.sagt.isEmpty ? null : q.sagt, wer: q.sagt.isEmpty || q.von.isEmpty ? null : q.von);
      case Hausding.leuchtet:
        Haptics.selection();
        _klinge('regung_taste', 0.35, 1.3);
        melde(x!.text.isEmpty ? null : x.text);
      case Hausding.horcht:
        Haptics.selection();
        Klang.instanz.einmalStopp();
        if (x!.klang.isNotEmpty) _spielt(x.klang);
        melde(x.hoert.isEmpty ? (x.text.isEmpty ? null : x.text) : x.hoert);
      case Hausding.passt:
        final p = s.plaetze[q!.platz], n = s.puppen.where((q) => q.fest).length;
        Haptics.medium();
        _klinge('regung_taste', 0.5, 1.2);
        Klang.instanz.taste(const [60, 62, 64, 67, 69, 72, 74, 76, 79][math.min(n - 1, 8)], art: 'klavier', laut: 0.34, nach: const Duration(milliseconds: 120));
        zeigeEffekt(_plan!.kante(p.nr) - Offset(0, 5 * _plan!.u), funkeln: true);
        if (s.geschafft) ruheTasten();
        melde(p.da.isNotEmpty ? p.da : (p.text.isEmpty ? null : p.text));
      case Hausding.nein:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        melde(q!.nein.isNotEmpty ? q.nein : widget.szene.text('falsch', l.handgriff_querschnitt_falsch), wer: q.nein.isEmpty || q.wer.isEmpty ? null : q.wer);
      case Hausding.besetzt:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        melde(l.handgriff_querschnitt_besetzt);
      case Hausding.heim:
        _klinge('hand_kiste', 0.3, 1.3);
      case Hausding.fertig:
        _klinge('erfolg', 0.45);
        final t = widget.szene.text('ganz');
        if (t.isNotEmpty) melde(t);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    final g = _spiel.glimmt;
    if (g == null) return;
    _begonnen = true;
    _gewaehlt = null;
    _hoere(_spiel.tipp(), g.$1);
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, m = _maler, p = _plan;
    if (p == null || m == null) return true;
    double weich(double v) => 1 - math.exp(-dt * v);
    s.schritt(dt, _hoere);
    final davor = _davor;
    for (final q in s.puppen) {
      final i = q.nr, haelt = _traegt == q && _zieht;
      final (Offset o, double g) = haelt
          ? (_zeiger + Offset(0, finger ? 0.5 : 3 * p.u), davor == null ? 1.05 : 0.96)
          : switch (q.steht) {
              null => (m.fuss(i) - Offset(0, _gewaehlt == q ? 0.8 : 0), m.klein),
              final x => (p.kante(x.nr), 1.0),
            };
      _orte[i] = Offset.lerp(_orte[i], o, weich(haelt ? 28 : 11))!;
      _mass[i] += (g - _mass[i]) * weich(11);
      final h = m.haltung(q, zeit.value, getragen: haelt), alt = _haltung[i];
      _haltung[i] = alt == null ? h : (Haltung.mische(alt, h, weich(12))..miene = h.miene..mund = h.mund..lid = h.lid);
    }
    if (p.schacht != null) _rohr = Offset.lerp(_rohr, _rohrziel, weich(6))!;
    _laterne += ((_traegt != null && _zieht && !s.dunkel ? 1 : 0) - _laterne) * weich(7);
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = _begonnen ? '' : widget.szene.text('anfang', s.dunkel ? l.handgriff_querschnitt_horch : l.handgriff_querschnitt_hilfe);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_querschnitt_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Querschnittplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('querschnitt-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('querschnitt-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _QuerschnittState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4), davor = z._davor;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Querschnittmaler.bild(c, m.grund, Offset.zero & p.g);
    if (p.form == Hausform.zug) _schnee(c, p, t);
    for (final x in s.plaetze) {
      final i = x.nr, r = p.innen[i], q = x.drin;
      m.zimmerbild(c, i, x.hell);
      if (q != null) {
        c
          ..save()
          ..clipRect(r);
        m.figur(c, q.nr, z._orte[q.nr], z._mass[q.nr], z._haltung[q.nr]!, sockel: false, arme: false);
        c.restore();
      }
      m.zimmerbild(c, i, x.hell, vorne: true);
      if (q != null) {
        c
          ..save()
          ..clipRect(r);
        m.figur(c, q.nr, z._orte[q.nr], z._mass[q.nr], z._haltung[q.nr]!, sockel: false, leib: false);
        c.restore();
      }
      m.schein(c, i, x.hell, t);
      if (q?.fest ?? false) m.schild(c, r, q!.name);
      if (s.dunkel) m.wellen(c, i, x.seit);
    }
    if (p.schacht case final r?) _hoerrohr(c, r, t);
    if (z._laterne > 0.02 && z._traegt != null) _lichtkegel(c, m, p, s, t);
    if (davor != null && davor.drin == null) {
      final r = p.innen[davor.nr];
      c.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = Color.fromRGBO(255, 214, 130, 0.6 + 0.3 * puls),
      );
      if (!s.dunkel) m.schild(c, r, davor.text, oben: true);
    } else if (!s.dunkel) {
      for (final x in s.plaetze) {
        if (x.schein > 0.2 && x.drin == null) m.schild(c, p.innen[x.nr], x.text, oben: true);
      }
    }
    // Von unten nach oben, damit kein Hut den Namen darüber verdeckt.
    for (final (r, b) in m.regale.reversed) {
      Querschnittmaler.bild(c, b, r);
      for (final q in s.puppen) {
        if (r.contains(p.warten[q.nr].bottomCenter)) _wartet(c, m, p, s, q, t, puls);
      }
    }
    if (z._traegt case final q? when z._zieht) {
      if (!s.dunkel) _hand(c, z._orte[q.nr] + Offset(3.2 * p.u, -2.2 * p.u), p.u, t);
      m.figur(c, q.nr, z._orte[q.nr], z._mass[q.nr], z._haltung[q.nr]!);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  void _wartet(Canvas c, Querschnittmaler m, Querschnittplan p, QuerschnittSpiel s, Puppe q, double t, double puls) {
    if (q.steht != null || z._traegt == q && z._zieht) return;
    if (z._gewaehlt == q || !z._begonnen && q == s.wartende.first) {
      final r = p.warten[q.nr].inflate(1.4);
      c.drawOval(r, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(255, 210, 120, 0.35 + 0.4 * puls), const Color(0x00FFD278)]).createShader(r));
    }
    m.figur(c, q.nr, z._orte[q.nr], z._mass[q.nr], z._haltung[q.nr] ?? m.haltung(q, t));
  }

  /// Wohin man die Figur trägt, dorthin fällt das Licht ihrer Laterne.
  void _lichtkegel(Canvas c, Querschnittmaler m, Querschnittplan p, QuerschnittSpiel s, double t) {
    final o = z._orte[z._traegt!.nr] - Offset(0, 4 * p.u), r = 15.0 * p.u * (0.75 + 0.25 * z._laterne) * (1 + 0.015 * math.sin(t * 9)), k = Rect.fromCircle(center: o, radius: r);
    if (!k.overlaps(p.haus)) return;
    // Etwas größer als das Bild, sonst sieht man seinen Rand.
    final rand = k.inflate(3);
    c.saveLayer(rand, Paint());
    for (final x in s.plaetze) {
      if (x.hell > 0.9 || !p.innen[x.nr].overlaps(k)) continue;
      m.zimmerbild(c, x.nr, 1);
      m.zimmerbild(c, x.nr, 1, vorne: true);
    }
    c
      ..drawRect(
        rand.inflate(3),
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = RadialGradient(colors: [Color.fromRGBO(0, 0, 0, z._laterne), Color.fromRGBO(0, 0, 0, 0.8 * z._laterne), const Color(0x00000000)], stops: const [0, 0.45, 1]).createShader(k),
      )
      ..restore()
      ..drawCircle(
        o,
        r,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(colors: [Color.fromRGBO(255, 190, 100, 0.2 * z._laterne), const Color(0x00FFBE64)]).createShader(k),
      );
  }

  void _hand(Canvas c, Offset o, double u, double t) {
    final a = z._laterne;
    c
      ..drawCircle(o, 1.8 * u, Paint()..shader = ui.Gradient.radial(o, 1.8 * u, [Color.fromRGBO(255, 226, 150, 0.9 * a), const Color(0x00FFE296)]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 1.1 * u, height: 1.5 * u), Radius.circular(0.25 * u)), Paint()..color = Color.fromRGBO(255, 240, 190, a));
    final f = Paint()..color = Color.fromRGBO(46, 36, 30, a);
    for (final y in const [-0.85, 0.85]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o + Offset(0, y * u), width: 1.4 * u, height: 0.34 * u), Radius.circular(0.12 * u)), f);
    }
    c.drawArc(
      Rect.fromCenter(center: o - Offset(0, 1 * u), width: 1.1 * u, height: 1.2 * u),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.18 * u
        ..color = f.color,
    );
  }

  /// Schnee, durch den der Zug fährt.
  void _schnee(Canvas c, Querschnittplan p, double t) {
    final f = Paint()
      ..strokeWidth = 0.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x73FFFFFF);
    for (var i = 0; i < 46; i++) {
      final a = (i * 37.7) % 100 / 100, b = (i * 61.3) % 100 / 100, x = (a * p.g.width + (1 - (t * (0.22 + 0.2 * b)) % 1) * p.g.width) % p.g.width, y = p.haus.top - 2 + ((b + t * 0.03) % 1) * (p.haus.height + 3);
      c.drawLine(Offset(x, y), Offset(x + 0.9 + b, y - 0.24), f);
    }
  }

  /// Ein Hörrohr an einer Schnur, das im Schacht vor dem Stockwerk hängt, in das man zuletzt gehorcht hat.
  void _hoerrohr(Canvas c, Rect r, double t) {
    final o = Offset(r.center.dx + 0.12 * math.sin(t * 0.9), z._rohr.dy);
    c
      ..drawLine(
        Offset(r.center.dx, r.top),
        o,
        Paint()
          ..strokeWidth = 0.2
          ..color = const Color(0xFFB9A27A),
      )
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(z._rohr.dx + 0.05 * math.sin(t * 1.3));
    final rohr = Path()
      ..moveTo(-1.9, -0.3)
      ..lineTo(0.2, -0.42)
      ..quadraticBezierTo(1.3, -0.6, 1.95, -1.7)
      ..lineTo(1.95, 1.7)
      ..quadraticBezierTo(1.3, 0.6, 0.2, 0.42)
      ..lineTo(-1.9, 0.3)
      ..close();
    c
      ..drawPath(rohr, Paint()..shader = ui.Gradient.linear(const Offset(0, -1.7), const Offset(0, 1.7), const [Color(0xFFF2D58C), Color(0xFFC08B3A), Color(0xFF70491C)], const [0, 0.5, 1]))
      ..drawOval(Rect.fromCenter(center: const Offset(1.95, 0), width: 0.8, height: 3.5), Paint()..color = const Color(0xFF3A2612))
      ..drawOval(
        Rect.fromCenter(center: const Offset(1.95, 0), width: 0.8, height: 3.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.22
          ..color = const Color(0xFFE9C878),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
