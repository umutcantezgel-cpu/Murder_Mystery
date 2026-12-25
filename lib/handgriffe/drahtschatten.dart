import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/drahtschatten.dart';
import 'bild/stift.dart' show rastere;
import 'drahtschatten_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Drahtknäuel im Lampenlicht drehen, bis ihr Schatten ein Bild wird ([DrahtschattenSpiel]).
class Drahtschatten extends StatefulWidget {
  const Drahtschatten({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Drahtschatten> createState() => _DrahtschattenState();
}

class _DrahtschattenState extends HandgriffZustand<Drahtschatten> {
  late final _spiel = DrahtschattenSpiel(widget.szene);

  /// Für Tests.
  DrahtschattenSpiel get spiel => _spiel;
  Drahtplan get plan => _plan!;

  Drahtplan? _plan;
  Size? _groesse;
  double _dichte = 2;
  ui.Image? _raum;
  final _klein = <int, ui.Image>{};
  Offset _zeiger = Offset.zero, _davor = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Wie weit das Blatt schon aufgeklappt ist, wie stark die Lampe brennt, und wie hoch jede Zeile gerade steht.
  double _auf = 0, _glut = 0, _stempelt = 0, _druck = 0;
  late final _hoehe = List.filled(_spiel.figuren.length, -1.0);
  int? _zeile, _gewaehlt;
  double _griff = 0, _gedreht = 0;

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
    for (final b in [?_raum, ..._klein.values]) {
      b.dispose();
    }
    _klein.clear();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Drahtplan(frei, flaeche, _spiel.figuren.length);
    _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.knaeuel(0);
    _wegDamit();
    _raum = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Drahtmaler.raum(c, p);
      c.translate(p.draht.dx, p.kante + 0.4);
      Drahtmaler.lampe(c);
    });
    _hoehe.fillRange(0, _hoehe.length, -1);
  }

  /// Auf dem Tisch dreht sich nichts, da reicht ein Bild.
  ui.Image _kleines(int i) => _klein[i] ??= () {
    final m = _plan!.klein * einheit * _dichte;
    return rastere(Size(30 * m, 30 * m), (c) {
      c
        ..scale(m)
        ..translate(15, 15);
      Drahtmaler.draht(c, _spiel.figuren[i].motiv, _spiel.gier[i], _spiel.nick[i], dick: 1);
    });
  }();

  Rect get _bogen => Rect.lerp(_plan!.blatt, _plan!.gross, Curves.easeInOut.transform(_auf))!;

  // ------------------------------------------------------------------- Finger

  /// Welche Zeile unter [p] liegt.
  int? _zeileBei(Offset p) {
    final r = _bogen;
    if (p.dx < r.left - 1 || p.dx > r.right + 1) return null;
    for (var n = 0; n < _spiel.blatt.length; n++) {
      if (_plan!.zeile(r, n).inflate(0.1).contains(Offset(r.center.dx, p.dy))) return n;
    }
    return null;
  }

  /// Wohin die gezogene Zeile rutschen würde.
  int get _dorthin {
    final r = _bogen, h = _plan!.zeile(r, 0).height, k = _plan!.zeile(r, 0).top;
    return ((_zeiger.dy + _griff - k) / h).floor().clamp(0, _spiel.blatt.length - 1);
  }

  @override
  void druecke(Offset p) {
    _zeiger = _davor = p;
    _unten = true;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel;
    if (s.geschafft) return;
    if (s.ordnet) {
      if (_auf < 0.9) return;
      final st = _plan!.stempel;
      if (Rect.fromLTRB(st.dx - 5.5, st.dy - 12, st.dx + 5.5, st.dy + 2).contains(p)) return _hoere(s.stempel());
      if (_zeileBei(p) case final n?) {
        // Erst eine Zeile antippen, dann eine andere, geht auch.
        if (_gewaehlt case final g? when g != n) {
          _gewaehlt = null;
          return _hoere(s.ziehe(g, n));
        }
        _zeile = n;
        _griff = _plan!.zeile(_bogen, n).center.dy - p.dy;
        Haptics.selection();
        Klang.instanz.spiele('zettel', laut: 0.3, spuerbar: false);
      }
      return;
    }
    // Liegt ein Knäuel unter dem Finger?
    for (final (n, i) in s.tisch.indexed) {
      if (s.erkannt.contains(i) || s.hand == i) continue;
      final d = p - _plan!.knaeuel(n);
      if (d.dx.abs() < math.max(4, 9.5 * _plan!.klein) && d.dy.abs() < 5.4) return _nimm(i);
    }
  }

  void _nimm(int i) {
    if (_spiel.erkannt.contains(_spiel.hand)) _spiel.lege();
    // Mit Tasten steht der Zeiger danach gleich im Licht.
    if (zeigerSichtbar) _zeiger = _davor = _plan!.licht;
    _hoere(_spiel.nimm(i));
  }

  @override
  void bewege(Offset p) {
    final d = p - _davor;
    _zeiger = _davor = p;
    lebe();
    if (_spiel.hand == null || !_unten) return;
    _drehe(d.dx * 0.046, d.dy * 0.046);
  }

  /// Ob gerade gedrückt wird. Ist ein Bild erkannt, muss man erst loslassen, bevor sich das nächste dreht.
  bool _unten = false;

  void _drehe(double g, double n) {
    _gedreht += g.abs() + n.abs();
    if (_gedreht > 0.7) {
      _gedreht = 0;
      Klang.instanz.spiele('hand_eisen', laut: 0.12, tonhoehe: 1.5 + _glut * 0.5, spuerbar: false);
    }
    _hoere(_spiel.drehe(g, n));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    _unten = false;
    _spiel.los();
    final z = _zeile, nach = z == null ? 0 : _dorthin;
    _zeile = null;
    lebe();
    if (z == null) return;
    if (kurz) {
      _gewaehlt = _gewaehlt == z ? null : z;
      return;
    }
    _gewaehlt = null;
    _hoere(_spiel.ziehe(z, nach));
  }

  @override
  void verwerfe() {
    _zeile = null;
    _unten = false;
    _spiel.los();
  }

  void _hoere(Drahtding? was) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    String? amt(String feld) => w.text(feld).isEmpty ? null : w.text(feld);
    switch (was) {
      case Drahtding.genommen:
        Haptics.selection();
        klinge('hand_eisen', 0.4, 1.3);
        melde(null);
      case Drahtding.erkannt:
        Haptics.medium();
        klinge('erfolg', 0.45);
        _unten = false;
        zeigeEffekt(_plan!.licht, funkeln: true);
        final f = s.figuren[s.hand!];
        f.gut.isEmpty ? melde(null) : melde(f.gut, wer: w.text('wer'));
      case Drahtding.gelegt:
        klinge('zettel', 0.45);
      case Drahtding.bogen:
        klinge('blatt', 0.6);
        melde(amt('ordnung') ?? l.handgriff_drahtschatten_ordnen, wer: amt('ordnung') == null ? null : w.text('amt'));
      case Drahtding.falsch:
        Haptics.medium();
        klinge('stempel', 0.35, 1.2);
        _druck = 0;
        final t = s.figuren[s.falsch!].frueh;
        melde(t.isEmpty ? l.handgriff_drahtschatten_frueh : t, wer: t.isEmpty ? null : w.text('amt'));
      case Drahtding.fertig:
        Haptics.heavy();
        klinge('stempel', 0.9);
        if (s.mitOrdnung) _stempelt = 1;
        melde(amt('stimmt'), wer: w.text('amt'));
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), s = _spiel, ordnet = s.ordnet, ohne = s.hand == null, fertig = s.erkannt.contains(s.hand);
    if (ordnet && _auf < 0.9) return;
    _zeile = _gewaehlt = null;
    final was = s.tipp();
    if (was != Drahtding.fertig && was != Drahtding.bogen) _hoere(was);
    if (!fertig) melde(ordnet ? l.handgriff_drahtschatten_tipp_zeile : (ohne ? l.handgriff_drahtschatten_hilfe : l.handgriff_drahtschatten_tipp_dreh));
    if (was == Drahtding.fertig || was == Drahtding.bogen) _hoere(was);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, stand = s.stand, zu = s.fertig, ordnet = s.ordnet, i = s.hand;
    if (s.schritt(dt) case final was?) _hoere(was);
    _auf += ((s.alle && s.hand == null && s.mitOrdnung ? 1 : 0) - _auf) * (1 - math.exp(-dt * 6));
    if (_auf > 0.995) _auf = 1;
    final nah = i == null ? 0.0 : (s.erkannt.contains(i) ? 1.0 : math.max(0.0, 1 - s.weit(i) / 1.5));
    _glut += (nah - _glut) * (1 - math.exp(-dt * 8));
    _druck = math.min(1, _druck + dt * 3);
    final r = _bogen;
    for (final (n, k) in s.blatt.indexed) {
      var platz = n;
      if (_zeile case final z?) {
        final d = _dorthin;
        platz = n == z ? d : (n > z && n <= d ? n - 1 : (n < z && n >= d ? n + 1 : n));
      }
      final soll = _zeile == n ? ((_zeiger.dy + _griff - _plan!.zeile(r, 0).height / 2 - r.top) / r.height).clamp(0.0, 1.0) : (_plan!.zeile(r, platz).top - r.top) / r.height;
      _hoehe[k] = _hoehe[k] < 0 ? soll : _hoehe[k] + (soll - _hoehe[k]) * (1 - math.exp(-dt * (_zeile == n ? 40 : 14)));
    }
    if (stand != s.stand || zu != s.fertig || ordnet != s.ordnet) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: s.geschafft ? '' : (s.ordnet ? l.handgriff_drahtschatten_ordnen : widget.szene.text('auftrag', l.handgriff_drahtschatten_auftrag)),
      stand: '${s.stand} / ${s.figuren.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Drahtplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_drahtschatten_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('drahtschatten-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('drahtschatten-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DrahtschattenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), ganz, fein);

    final i = s.hand, bekannt = i != null && s.erkannt.contains(i);
    Drahtmaler.licht(c, p, t, z._glut);
    if (i != null) {
      final wiegt = bekannt || s.dreht ? 0.0 : 0.012 * math.sin(t * 1.7), m = p.mass * (1 + 0.006 * math.sin(t * 7));
      c
        ..save()
        ..translate(p.licht.dx, p.licht.dy)
        ..scale(m);
      Drahtmaler.schatten(c, s.figuren[i].motiv, s.gier[i] + wiegt, s.nick[i], scharf: bekannt ? 1 : z._glut * 0.6);
      c
        ..restore()
        ..save()
        ..translate(p.draht.dx, p.draht.dy)
        ..scale(0.62);
      Drahtmaler.buegel(c, (p.kante - p.draht.dy) / 0.62);
      Drahtmaler.draht(c, s.figuren[i].motiv, s.gier[i] + wiegt, s.nick[i]);
      c.restore();
    }
    c
      ..save()
      ..translate(p.draht.dx, p.kante + 0.4);
    Drahtmaler.flamme(c, t, z._glut);
    Drahtmaler.zylinder(c);
    c.restore();

    for (final (n, k) in s.tisch.indexed) {
      if (k == i || s.erkannt.contains(k)) continue;
      final o = p.knaeuel(n), b = z._kleines(k), g = 30 * p.klein;
      c.drawOval(Rect.fromCenter(center: o + Offset(0, 7.6 * p.klein), width: 17 * p.klein, height: 4 * p.klein), Paint()..color = const Color(0x55000000));
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: o, width: g, height: g), fein);
    }
    // Quer steht dort die Meldung, da liest man die Zeile auf dem Blatt.
    if (bekannt && p.hoch && s.figuren[i].text.isNotEmpty) _streifen(c, p, s.figuren[i].text, t);
    if (s.mitOrdnung) _blatt(c, p, t);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Was das Bild bedeutet, auf einem Streifen Papier unter dem Schatten.
  void _streifen(Canvas c, Drahtplan p, String text, double t) {
    final a = Curves.easeOut.transform((z._spiel.seit / 0.35).clamp(0.0, 1.0)), w = Drahtmaler.text(text, 2.5, const Color(0xFF33281E), breit: math.min(p.kreis * 2 - 2, p.g.width - 8), lage: TextAlign.center, fett: true);
    final o = Offset(p.licht.dx, p.licht.dy + p.kreis * 1.02 + 3 * (1 - a)), r = Rect.fromCenter(center: o, width: w.width + 3, height: w.height + 1.8);
    c.saveLayer(r.inflate(2), Paint()..color = Color.fromRGBO(255, 255, 255, a));
    c
      ..drawRect(r.shift(const Offset(0.3, 0.5)), Paint()..color = const Color(0x66000000))
      ..drawRect(r, Paint()..color = const Color(0xFFF4EAD2));
    w.paint(c, o - Offset(w.width / 2, w.height / 2));
    w.dispose();
    c.restore();
  }

  void _blatt(Canvas c, Drahtplan p, double t) {
    final s = z._spiel, r = z._bogen, h = p.zeile(r, 0).height, auf = z._auf;
    Drahtmaler.bogen(c, r, z.widget.szene.text('kopf'), '', t);
    final reihe = [for (final (n, k) in s.blatt.indexed) (n, k)]..sort((a, b) => (a.$1 == z._zeile ? 1 : 0).compareTo(b.$1 == z._zeile ? 1 : 0));
    for (final (n, k) in reihe) {
      final gezogen = n == z._zeile, falsch = s.falsch == k, wackel = falsch && z._druck < 1 ? math.sin(z._druck * 30) * (1 - z._druck) : 0.0;
      final f = Rect.fromLTWH(r.left + 0.9 + wackel, r.top + math.max(0, z._hoehe[k]) * r.height + 0.2, r.width - 1.8, h - 0.4);
      if (auf > 0.3) {
        if (gezogen) c.drawRect(f.shift(const Offset(0.5, 0.9)), Paint()..color = const Color(0x55000000));
        c.drawRect(f, Paint()..color = gezogen ? const Color(0xFFFFF8E6) : (falsch ? const Color(0xFFF1CFA6) : const Color(0xFFF8F0DB)));
        if (z._gewaehlt == n) {
          c.drawRect(f, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5
            ..color = const Color(0xFF6BA05C));
        }
      }
      c.drawLine(f.bottomLeft + const Offset(0.6, 0.2), f.bottomRight + const Offset(-0.6, 0.2), Paint()
        ..strokeWidth = 0.14
        ..color = const Color(0x557A5A3A));
      final b = math.min(h * 0.92, 9.0);
      c
        ..save()
        ..translate(f.left + b / 2 + 0.6, f.center.dy)
        ..scale(b / 23);
      Drahtmaler.zeichnung(c, s.figuren[k].motiv, breite: 1);
      c.restore();
      for (var grad = math.min(h * 0.6, 3.0); ; grad -= 0.08) {
        final w = Drahtmaler.text(s.figuren[k].text, grad, const Color(0xFF33281E), breit: f.width - b - 3);
        if (w.height <= h - 0.2 || grad < 0.8) {
          w
            ..paint(c, Offset(f.left + b + 1.8, f.center.dy - w.height / 2))
            ..dispose();
          break;
        }
        w.dispose();
      }
    }
    // Leere Zeilen, solange noch nicht alles erkannt ist.
    for (var n = s.blatt.length; n < s.figuren.length; n++) {
      final f = p.zeile(r, n);
      c.drawLine(Offset(f.left + 2, f.bottom - 0.2), Offset(f.right - 2, f.bottom - 0.2), Paint()
        ..strokeWidth = 0.14
        ..color = const Color(0x557A5A3A));
    }
    if (auf < 0.5) return;
    if (s.geschafft && z._stempelt > 0) {
      final a = ((s.seit - 0.22) / 0.1).clamp(0.0, 1.0);
      c
        ..save()
        ..translate(r.right - 7.5, r.top + 4.6)
        ..rotate(-0.16);
      if (a > 0) Drahtmaler.abdruck(c, a);
      c.restore();
    }
    // Der Stempel fährt aufs Blatt und wieder zurück.
    final weg = s.geschafft ? math.sin((s.seit / 0.55).clamp(0.0, 1.0) * math.pi) : 0.0, o = Offset.lerp(p.stempel, Offset(r.right - 7.5, r.top + 6), Curves.easeInOut.transform(weg.clamp(0.0, 1.0)))!;
    c
      ..save()
      ..translate(o.dx, o.dy + 3 * (1 - auf) + (z._druck < 0.4 && s.falsch != null ? 0.8 : 0))
      ..scale(p.hoch ? 1 : 0.9);
    c.drawOval(const Rect.fromLTRB(-4.6, -1, 5, 1), Paint()..color = const Color(0x55000000));
    Drahtmaler.stempel(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
