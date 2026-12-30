import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/protokoll.dart';
import 'bild/schreibprobe.dart';
import 'bild/stift.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'schreibprobe_spiel.dart';
import 'zustand.dart';

/// Auf einer alten Schreibmaschine nachtippen, was irgendwo stand, und es übereinanderlegen ([SchreibprobeSpiel]).
class Schreibprobe extends StatefulWidget {
  const Schreibprobe({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Schreibprobe> createState() => _SchreibprobeState();
}

enum _Griff { nichts, karte, zettel, tasten }

class _SchreibprobeState extends HandgriffZustand<Schreibprobe> {
  late final _spiel = SchreibprobeSpiel(widget.szene);

  /// Für Tests.
  SchreibprobeSpiel get spiel => _spiel;
  Probenplan get plan => _plan!;

  Probenplan? _plan;
  Size? _groesse;
  ui.Image? _raum, _maschine, _wagen, _blatt;
  final _karten = <int, ui.Image>{};
  Offset _zeiger = Offset.zero, _anfang = Offset.zero;
  _Griff _griff = _Griff.nichts;
  int? _hand, _unterFinger;
  bool _begonnen = false, _ende = false;

  /// Der Zettel, der oben hängt: wie weit er schon dort ist, und um wie viel er gerade gezogen ist.
  double _haengt = 0, _weg = 0, _halten = 0, _seitlich = 0, _hoch = 0;
  int? _zeigt;
  Offset _zug = Offset.zero;
  final _tasten = <int, double>{};
  final _schlaege = <({int taste, double seit})>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  void _raeume() {
    for (final b in [_raum, _maschine, _wagen, _blatt, ..._karten.values]) {
      b?.dispose();
    }
    _raum = _maschine = _wagen = _blatt = null;
    _karten.clear();
  }

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  Size get _wagenmass => Size(_plan!.blattbreite + 20 * _plan!.k, 16 * _plan!.k);

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final p = _plan = Probenplan(frei, flaeche, _spiel.zettel.length), m = math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide);
    ui.Image bild(Size g, Offset o, void Function(Canvas c) male) => rastere(g * m, (c) {
      c
        ..scale(m)
        ..translate(o.dx, o.dy);
      male(c);
    });
    _raum = bild(p.g, Offset.zero, (c) => Probenmaler.raum(c, p));
    _maschine = bild(p.g, Offset.zero, (c) => Protokollmaler.maschine(c, p, lack: parseLack(widget.szene.text('lack'))));
    _wagen = bild(_wagenmass, Offset(_wagenmass.width / 2, 8 * p.k), (c) => Protokollmaler.wagen(c, p));
    _blatt = bild(Size(p.blattbreite + 3, _blatthoehe + 2), Offset(p.blattbreite / 2 + 1.5, 1), (c) => Protokollmaler.blatt(c, p, _blatthoehe));
    for (final (i, z) in _spiel.zettel.indexed) {
      final zw = math.min((p.karte.width - 1.4) / SchreibprobeSpiel.spalten, (p.karte.height - 1.3) / 5.6);
      _karten[i] = bild(Size(p.karte.width + 2, p.karte.height + 2), Offset(p.karte.width / 2 + 1, p.karte.height / 2 + 1), (c) => Probenmaler.zettel(c, p.karte, z, i, zw));
    }
    if (!_begonnen) _zeiger = p.ort(0);
  }

  static Color parseLack(String t) => t.isEmpty ? Protokollmaler.lack : Color(0xFF000000 | int.parse(t, radix: 16));

  double get _blatthoehe => _plan!.walze - _plan!.kante + 3 * _plan!.zeile + 4;

  // ------------------------------------------------------------------- Finger

  int? _karte(Offset p) {
    if (_spiel.dran != null || _weg > 0.5) return null;
    for (var i = 0; i < _spiel.zettel.length; i++) {
      if (Rect.fromCenter(center: _plan!.ort(i), width: _plan!.karte.width, height: _plan!.karte.height).inflate(0.4).contains(p)) return i;
    }
    return null;
  }

  int _taste(Offset p) {
    var n = 32;
    var nah = double.infinity;
    for (var i = 0; i < 32; i++) {
      final d = (_plan!.taste(i) - p).distance;
      if (d < nah) (n, nah) = (i, d);
    }
    return n;
  }

  Rect get _obenauf => _plan!.probe.shift(_zug);

  @override
  void druecke(Offset p) {
    _zeiger = _anfang = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel;
    _griff = _Griff.nichts;
    if (s.geschafft || s.gelegt) return;
    if (s.dran == null) {
      _hand = _karte(p);
      if (_hand != null) {
        _griff = _Griff.karte;
      } else if (p.dy > _plan!.walze && (_plan!.hoch || p.dx > _plan!.platz.left)) {
        melde(L.of(context).handgriff_schreibprobe_erst);
      }
    } else if (_obenauf.inflate(0.6).contains(p)) {
      _griff = _Griff.zettel;
    } else if (s.tippt) {
      _griff = _Griff.tasten;
      _unterFinger = _taste(p);
      _halten = 0.34;
      s.schlag();
    } else {
      melde(L.of(context).handgriff_schreibprobe_legen);
    }
  }

  @override
  void bewege(Offset p) {
    final um = p - _zeiger;
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    switch (_griff) {
      case _Griff.zettel when _spiel.getippt && !_spiel.gelegt:
        _zug += um;
      case _Griff.tasten:
        // Wer über die Tasten streicht, schlägt jede an.
        final n = _taste(p);
        if (n != _unterFinger) {
          _unterFinger = n;
          _spiel.schlag(2);
        }
      case _:
        break;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final war = _griff, s = _spiel;
    _griff = _Griff.nichts;
    if (war == _Griff.karte && _hand != null && (kurz || (p - _anfang).distance < 4 || _karte(p) != _hand)) {
      final i = _hand!;
      if (s.urteile[i] case final u?) {
        melde(u ? L.of(context).handgriff_schreibprobe_gleich : L.of(context).handgriff_schreibprobe_anders);
      } else {
        _hoere(s.nimm(i));
      }
    } else if (war == _Griff.zettel && !s.gelegt) {
      if (!s.getippt) {
        if (kurz) _hoere(s.zurueck());
      } else {
        final ziel = _ziel - _plan!.probe.center, nah = (ziel - _zug).distance;
        if (kurz || nah < 9 || nah < ziel.distance * 0.55) _hoere(s.lege());
      }
    }
    _hand = null;
  }

  @override
  void verwerfe() {
    _griff = _Griff.nichts;
    _hand = null;
  }

  Offset get _ziel => _plan!.auflage(_spiel.zettel[_zeigt ?? 0].zeilen);

  /// Am PC tippt man auf der richtigen Tastatur.
  bool _tastatur(KeyEvent e) {
    final z = e.character ?? '';
    if (_spiel.tippt && z.length == 1 && z.trim().isNotEmpty && !handgriffDruck.contains(e.logicalKey) && e.logicalKey != LogicalKeyboardKey.escape) {
      if (e is! KeyUpEvent) {
        _spiel.schlag(e is KeyDownEvent ? SchreibprobeSpiel.happen : 1);
        lebe();
      }
      return true;
    }
    // Wer nur mit der Tastatur spielt, hat den Zeiger gleich dort, wo es weitergeht.
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  /// Wo es weitergeht: die Tasten, der fertige Zettel oder der erste, der noch nicht verglichen ist.
  Offset get _weiter {
    final s = _spiel, p = _plan!;
    if (s.dran != null) return s.getippt ? p.probe.center : p.taste(16);
    return p.ort([for (var i = 0; i < s.zettel.length; i++) i].firstWhere((i) => !s.urteile.containsKey(i), orElse: () => 0));
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Probeding? was, [String z = '']) {
    if (was == null) return;
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Probeding.nimmt:
        Haptics.selection();
        _zeigt = s.dran;
        _haengt = 0;
        _zug = Offset.zero;
        _klinge('zettel', 0.6);
        _klinge('spule', 0.3, 1, 120);
        melde(null);
        if (zeigerSichtbar) _zeiger = _weiter;
      case Probeding.zurueck:
        _klinge('zettel', 0.4, 0.8);
      case Probeding.tippt || Probeding.leer:
        final n = Protokollplan.nummer(z);
        _tasten[n] = 0.12;
        _schlaege.add((taste: n, seit: zeit.value));
        if (was == Probeding.leer) {
          Haptics.light();
          _klinge('regung_taste', 0.6, 0.7);
        } else {
          Haptics.selection();
          _klinge('tippen', 0.55, 0.96 + 0.08 * ((n * 7) % 5) / 5);
        }
        return;
      case Probeding.zeile:
        _klinge('riegel', 0.4);
        return;
      case Probeding.getippt:
        Haptics.light();
        _klinge('tisch_glocke', 0.4, 1.2);
        if (s.urteile.length < 2) melde(l.handgriff_schreibprobe_legen);
        if (zeigerSichtbar) _zeiger = _weiter;
      case Probeding.gleich || Probeding.anders:
        Haptics.medium();
        final u = s.jetzt!, gut = was == Probeding.gleich;
        _klinge('hand_blatt', 0.5);
        if (gut) {
          Klang.instanz.taste(67, art: 'klavier', laut: 0.3, nach: const Duration(milliseconds: 500));
        } else {
          for (var i = 0; i < math.min(12, u.anders.length); i++) {
            _klinge('buntstift', 0.4, 1 + 0.04 * (i % 3), 450 + 160 * i);
          }
        }
        melde(u.gut.isNotEmpty ? u.gut : (gut ? l.handgriff_schreibprobe_gleich : l.handgriff_schreibprobe_anders));
      case Probeding.weg:
        _klinge('zettel', 0.4, 1.1);
        if (s.gegenprobe) melde(l.handgriff_schreibprobe_gegenprobe);
        if (zeigerSichtbar) _zeiger = _weiter;
      case Probeding.geschafft:
        ruheTasten();
        Haptics.medium();
        _klinge('erfolg', 0.4);
      case Probeding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    final s = _spiel, war = s.dran, l = L.of(context);
    _begonnen = true;
    s.tipp();
    if (s.dran != war) {
      _hoere(Probeding.nimmt);
    } else if (s.gelegt) {
      _hoere(s.jetzt!.vonHier ? Probeding.gleich : Probeding.anders);
    } else if (s.glimmt != null) {
      melde(l.handgriff_schreibprobe_tipp);
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    double zu(double a, double b, double v) => a + (b - a) * (1 - math.exp(-dt * v));
    if (_griff == _Griff.tasten && gedrueckt && s.tippt && (_halten -= dt) <= 0) {
      _halten = 0.13;
      s.schlag(2);
    }
    s.schritt(dt, _hoere);
    final da = s.dran != null;
    _haengt = da ? math.min(1, _haengt + dt / 0.3) : math.max(0, _haengt - dt / 0.3);
    _weg = zu(_weg, da ? 1 : 0, 11);
    if (s.gelegt) {
      final ziel = _ziel - p.probe.center;
      _zug = Offset(zu(_zug.dx, ziel.dx, 16), zu(_zug.dy, ziel.dy, 16));
    } else if (_griff != _Griff.zettel) {
      _zug = Offset(zu(_zug.dx, 0, 12), zu(_zug.dy, 0, 12));
    }
    // Der Wagen wandert beim Tippen, danach steht das Blatt wieder gerade.
    var x = 0.0, y = 0.0;
    if (s.letzter case final i?) {
      final z = s.zettel[i], n = s.dran == i ? s.da.floor() : z.zeichen.length, k = z.zeichen[math.min(n, z.zeichen.length - 1)];
      y = k.y + (s.tippt ? 0.0 : Probenplan.luft);
      if (s.tippt) x = SchreibprobeSpiel.spalten / 2 - k.x - 0.5;
    }
    _seitlich = zu(_seitlich, x, 26);
    _hoch = zu(_hoch, y, 16);
    _tasten.updateAll((_, v) => v - dt);
    _tasten.removeWhere((_, v) => v <= 0);
    _schlaege.removeWhere((x) => zeit.value - x.seit > 0.13);
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft || s.gelegt
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_schreibprobe_hilfe)
        : s.dran == null
        ? (s.gegenprobe ? l.handgriff_schreibprobe_gegenprobe : (s.urteile.isEmpty ? l.handgriff_schreibprobe_hilfe : ''))
        : s.tippt && s.da < 1
        ? l.handgriff_schreibprobe_tippen
        : '';
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', s.fremd ? l.handgriff_schreibprobe_fremd : l.handgriff_schreibprobe_hier),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Protokollplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('schreibprobe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('schreibprobe-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SchreibprobeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, k = p.k, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & p.g;
    void bild(ui.Image b, Rect r) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, fein);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    bild(z._raum!, ganz);

    final mx = p.x + z._seitlich * p.zw, seite = Rect.fromLTRB(p.hoch ? -2 : p.platz.left, -2, p.g.width + 2, p.g.height + 2);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(seite.left, p.kante, seite.right, p.walze + 1.2 * k));
    bild(z._blatt!, Rect.fromLTWH(mx - p.blattbreite / 2 - 1.5, p.kante - 1, p.blattbreite + 3, z._blatthoehe + 2));
    if (s.letzter case final i?) {
      final e = s.zettel[i];
      c
        ..save()
        ..translate(mx, p.punkt.dy + (1 - z._hoch) * p.zeile);
      Probenmaler.text(c, e, s.maschine, p.zw, bis: s.dran == i ? s.da.floor() : 999, same: i * 53);
      c.restore();
    }
    Protokollmaler.biegung(c, Rect.fromLTWH(mx - p.blattbreite / 2, p.kante, p.blattbreite, 3 * k));
    c
      ..restore()
      ..save()
      ..clipRect(seite);
    bild(z._wagen!, Rect.fromLTWH(mx - z._wagenmass.width / 2, p.punkt.dy - 8 * k, z._wagenmass.width, z._wagenmass.height));
    c.restore();
    bild(z._maschine!, ganz);
    for (final d in const [-1.0, 1.0]) {
      Protokollmaler.spule(c, Offset(p.x + d * 20.5 * k, p.spule.dy), k, s.da * 0.12 * d, 0.8);
    }
    for (final x in z._tasten.keys) {
      Protokollmaler.taste(c, p, x, true);
    }
    for (final x in z._schlaege) {
      Protokollmaler.hebel(c, p, x.taste, math.sin(math.min(1, (t - x.seit) / 0.13) * math.pi));
    }
    if (s.tippt && s.da < 1) maleTippRing(c, p.taste(16), t, r: 4 * k);

    // Die Zettel, die gerade nicht dran sind.
    if (z._weg < 0.99) {
      final weg = Offset(0, z._weg * (p.g.height - p.zettel.top + 3));
      c
        ..save()
        ..clipRect(p.hoch ? Rect.fromLTRB(-2, p.zettel.top - 2, p.g.width + 2, p.g.height + 2) : Rect.fromLTRB(-2, p.zettel.top - 2, p.platz.left, p.g.height + 2));
      if (p.hoch) c.drawRect(Rect.fromLTRB(-2, p.zettel.top - 2, p.g.width + 2, p.g.height + 2), Paint()..color = Color.fromRGBO(12, 8, 10, 0.55 * (1 - z._weg)));
      for (var i = 0; i < s.zettel.length; i++) {
        if (i == z._zeigt && z._haengt > 0) continue;
        final o = p.ort(i) + weg, an = z._griff == _Griff.karte && z._hand == i, r = Rect.fromCenter(center: Offset.zero, width: p.karte.width, height: p.karte.height);
        c
          ..save()
          ..translate(o.dx, o.dy - (an ? 0.5 : 0))
          ..rotate(((i * 37) % 11 - 5) * 0.005);
        bild(z._karten[i]!, r.inflate(1));
        if (s.glimmt == i || an) {
          c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.3), const Radius.circular(0.7)), Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7
            ..color = const Color(0xFFFFE08A).withValues(alpha: an ? 0.9 : 0.6 + 0.4 * math.sin(t * 5)));
        }
        if (s.urteile[i] case final u?) Probenmaler.haken(c, r.bottomRight - const Offset(2.4, 2.2), 1.2, u);
        c.restore();
      }
      c.restore();
    }

    // Der Zettel, um den es geht. Auf dem Blatt scheint er durch.
    if (z._zeigt case final i? when z._haengt > 0) {
      final e = s.zettel[i], u = Curves.easeOutCubic.transform(z._haengt), g = p.probe.size, ziel = p.auflage(e.zeilen), o = Offset.lerp(p.ort(i), p.probe.center + z._zug, u)!, m = ui.lerpDouble(p.karte.width / g.width, 1, u)!, nah = s.dran == i && (o - ziel).distance < 12 && s.getippt;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(m);
      Probenmaler.zettel(c, g, e, i, p.zw, durchsichtig: nah);
      if (s.gelegt) {
        for (final (n, a) in e.anders.take(12).indexed) {
          Probenmaler.kringel(c, Probenplan.stelle(e.zeichen[a], p.zw), p.zw * 0.86, ((s.seit - 0.45 - 0.16 * n) / 0.22).clamp(0, 1), n);
        }
        final f = ((s.seit - s.dauer) / 0.2).clamp(0.0, 1.0);
        if (f > 0) Probenmaler.haken(c, Offset(g.width / 2 - 2, g.height / 2 - 1), 1.9 * (1.6 - 0.6 * f), e.vonHier);
      }
      c.restore();
      if (s.getippt && !s.gelegt && z._griff != _Griff.zettel) {
        final v = Curves.easeInOut.transform((t * 0.7) % 1), a = p.probe.center + Offset(0, g.height * 0.3), b = Offset.lerp(a, ziel, v)!;
        maleTippRing(c, b, t, r: 2.6);
      }
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler oldDelegate) => true;
}
