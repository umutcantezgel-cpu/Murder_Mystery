import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/steckdosen.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'steckdosen_spiel.dart';
import 'zustand.dart';

/// Stecker mit baumelnden Kabeln in eine alte Leiste stecken, bis es dunkel wird ([SteckdosenSpiel]).
class Steckdosen extends StatefulWidget {
  const Steckdosen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Steckdosen> createState() => _SteckdosenState();
}

class _SteckdosenState extends HandgriffZustand<Steckdosen> {
  late final _spiel = SteckdosenSpiel(widget.szene);

  /// Für Tests.
  SteckdosenSpiel get spiel => _spiel;
  Steckplan get plan => _plan!;

  Steckplan? _plan;
  Size? _groesse;
  ui.Image? _raum;
  var _kabel = <Kabel>[];

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Welchen Stecker man gerade hält und wo.
  int? _hand;
  Offset _griff = Offset.zero, _halt = Offset.zero;

  // Sanfte Übergänge.
  late final _an = List<double>.filled(_spiel.geraete.length, 0), _seit = List<double>.filled(_spiel.geraete.length, 0), _dreh = List<double>.filled(_spiel.geraete.length, 0);
  double _finster = 0, _braun = 0, _funken = 9;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _raum?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raum?.dispose();
    final g = _spiel.geraete, p = _plan = Steckplan(frei, flaeche, [for (final x in g) x.id]), k = einheit * math.min(dichte, 2.0), l = L.of(context);
    _raum = rastere(flaeche * k, (c) {
      c.scale(k);
      Steckmaler.raum(c, p, schild: l.handgriff_steckdosen_schild('${_spiel.grenze}'));
      for (final (i, x) in g.indexed) {
        Steckmaler.geraet(c, x.id, p.ort[i], '${x.watt} W');
      }
    });
    _kabel = [for (var i = 0; i < g.length; i++) Kabel(p.anfang[i], p.haengt(i))];
    // Die Kabel hängen schon ruhig, wenn man dazukommt.
    for (var n = 0; n < 60; n++) {
      _ziehKabel(0.033);
    }
    if (!_begonnen) _zeiger = _mitte(_erster);
  }

  int get _erster => math.max(0, _spiel.geraete.indexWhere((g) => !g.fest));

  void _ziehKabel(double dt) {
    for (final (i, k) in _kabel.indexed) {
      final d = _spiel.dosen.indexOf(i);
      k.schritt(dt, _plan!.anfang[i], _hand == i ? _halt : (d < 0 ? null : _plan!.dose(d) - Offset(0, _dick * 0.7)), _plan!.haengt(i));
    }
  }

  /// So groß ist ein Stecker von hinten.
  double get _dick => math.min(4.0, _plan!.weite * 0.4);

  /// Wo man einen Stecker anfasst.
  Offset _mitte(int i) {
    final d = _spiel.dosen.indexOf(i);
    return d >= 0 && _hand != i ? _plan!.dose(d) : _kabel[i].ende + Offset.fromDirection(_dreh[i] + math.pi / 2, 4);
  }

  /// Welcher Stecker hier ist. Wer auf ein Gerät tippt, meint seinen Stecker.
  int? _bei(Offset p, {bool geraet = false}) {
    int? wer;
    var nah = 6.4;
    for (var i = 0; i < _kabel.length; i++) {
      if (_spiel.geraete[i].fest) continue;
      final d = (_mitte(i) - p).distance;
      if (d < nah) {
        nah = d;
        wer = i;
      }
    }
    if (wer != null || !geraet) return wer;
    for (final (i, r) in _plan!.ort.indexed) {
      if (!_spiel.geraete[i].fest && r.inflate(1).contains(p)) return i;
    }
    return null;
  }

  /// Die freie Dose, über der der Stecker gerade ist.
  int? get _ziel {
    if (_hand == null) return null;
    int? wer;
    var nah = 7.5;
    for (var d = 0; d < 4; d++) {
      if (_spiel.dosen[d] != null) continue;
      final o = _plan!.dose(d), w = math.min((_halt + const Offset(0, 8) - o).distance, (_halt + const Offset(0, 3) - o).distance);
      if (w < nah) {
        nah = w;
        wer = d;
      }
    }
    return wer;
  }

  int? _getippt;
  Offset _von = Offset.zero;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.dunkel != null) return;
    _von = p;
    _getippt = _bei(p, geraet: true);
    if (_bei(p) case final i? when !_spiel.steckt(i)) _nimm(i, p);
  }

  void _nimm(int i, Offset p) {
    _hand = i;
    _halt = _kabel[i].ende;
    _griff = _halt - p;
    Haptics.selection();
    Klang.instanz.spiele('regung_ring', laut: 0.25, spuerbar: false);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    // Einen Stecker, der steckt, zieht man mit einem kleinen Ruck heraus.
    if (_hand == null && _getippt != null && _spiel.steckt(_getippt!) && (p - _von).distance > 3.4 && _bei(_von) == _getippt) {
      final i = _getippt!;
      _hoere(_spiel.ziehe(i), wer: i);
      _nimm(i, p);
      _griff = const Offset(0, -4);
    }
    if (_hand != null) {
      final g = _plan!.g, o = p + _griff;
      _halt = Offset(o.dx.clamp(1, g.width - 1), o.dy.clamp(1, g.height - 9));
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final i = _hand ?? _getippt, d = _ziel, hielt = _hand != null;
    _hand = null;
    _getippt = null;
    if (i == null) return;
    if (kurz) {
      _hoere(_spiel.steckt(i) ? _spiel.ziehe(i) : _spiel.stecke(i), wer: i);
    } else if (hielt && d != null) {
      _hoere(_spiel.stecke(i, d), wer: i);
    }
  }

  @override
  void verwerfe() {
    _hand = null;
    _getippt = null;
  }

  void _hoere(Steckding? was, {int? wer}) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    switch (was) {
      case Steckding.steckt:
        Haptics.medium();
        klinge('hand_steckerrein', 0.8);
        if (wer != null) {
          _seit[wer] = 0;
          if (_spiel.erstmals(wer)) sage(_spiel.geraete[wer].text);
        }
      case Steckding.gezogen:
        Haptics.light();
        klinge('hand_steckerraus', 0.7);
      case Steckding.hell:
        sage(w.text('hell'));
      case Steckding.zuviel || Steckding.knall:
        Haptics.heavy();
        klinge('knall', 0.7);
        klinge('lampen_aus', 0.5);
        _hand = null;
        _funken = 0;
        sage(w.text(was == Steckding.knall ? 'knall' : 'zuviel'));
        if (was == Steckding.knall) ruheTasten();
      case Steckding.wieder:
        klinge('rasten', 0.6);
        klinge('lampen_an', 0.6);
        sage(w.text('wieder'));
      case Steckding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (_spiel.dunkel != null) return;
    final wer = _spiel.glimmt, was = _spiel.tipp();
    if (was != null) {
      _hoere(was, wer: wer);
    } else if (_spiel.glimmt case final i?) {
      final l = L.of(context);
      melde(_spiel.steckt(i) ? l.handgriff_steckdosen_tipp_raus : l.handgriff_steckdosen_tipp_rein);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig;
    _hoere(s.schritt(dt));
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    var brummt = 0.0;
    for (var i = 0; i < _an.length; i++) {
      final akku = s.geraete[i].id == 'handy' && s.steckt(i);
      _an[i] = hin(_an[i], s.laeuft(i) || akku ? 1 : 0, 6);
      if (s.laeuft(i)) _seit[i] += dt;
      if (!s.steckt(i)) _seit[i] = math.max(0, _seit[i] - dt * 3);
      _dreh[i] = _hand == i ? hin(_dreh[i], 0, 10) : _kabel[i].winkel;
      if (s.laeuft(i)) brummt += s.geraete[i].id == 'verstaerker' ? 0.3 : 0.06;
    }
    _ziehKabel(dt);
    _finster = hin(_finster, s.dunkel == null ? 0 : 1, s.dunkel == null ? 5 : 16);
    _braun = hin(_braun, s.geschafft ? 1 : 0, 2);
    _funken += dt;
    Klang.instanz.dauertoene(brummt == 0 ? const {} : {'quelle_brummen': (laut: math.min(0.4, brummt * (0.6 + s.hitze)), tonhoehe: 1)});
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_steckdosen_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Steckplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_steckdosen_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('steckdosen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('steckdosen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SteckdosenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, alles = Offset.zero & p.g;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), alles, Paint()..filterQuality = FilterQuality.medium);
    for (final (i, g) in s.geraete.indexed) {
      Steckmaler.laeuft(c, g.id, p.ort[i], z._an[i], z._seit[i], t);
    }
    if (p.zettel case final r) Steckmaler.rechnung(c, r, [for (final i in s.dosen.nonNulls) s.geraete[i].watt], s.grenze, mitSumme: z.widget.szene['summe'] != false || s.dunkel != null);
    Steckmaler.hitze(c, p, s.dunkel == null ? s.hitze : 0, z._braun);
    final ziel = z._ziel;
    for (var d = 0; d < 4; d++) {
      if (z._hand == null || s.dosen[d] != null) continue;
      c.drawCircle(p.dose(d), z._dick + 0.8, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ziel == d ? 0.7 : 0.3
        ..color = ziel == d ? const Color(0xFFFFD98A) : const Color(0x88FFE9BE));
    }
    for (final (i, g) in s.geraete.indexed) {
      final d = s.dosen.indexOf(i);
      if (d >= 0 && z._hand != i) Steckmaler.gesteckt(c, p.dose(d), Steckmaler.farbe(g.id), z._dick);
    }
    for (final (i, g) in s.geraete.indexed) {
      Steckmaler.kabel(c, z._kabel[i].weg, Steckmaler.farbe(g.id));
      if (z._hand == i || s.steckt(i)) continue;
      Steckmaler.stecker(c, z._kabel[i].ende, z._dreh[i], Steckmaler.farbe(g.id));
    }
    if (z._hand case final i?) Steckmaler.stecker(c, z._halt, z._dreh[i], Steckmaler.farbe(s.geraete[i].id), hebt: true);
    if (z._finster > 0.01) {
      c.drawRect(alles, Paint()..color = Color.fromRGBO(5, 7, 14, 0.93 * z._finster));
      // Was im Dunkeln noch leuchtet: ein Handy am Akku und die Leiste, die nachglüht.
      for (final (i, g) in s.geraete.indexed) {
        if (g.id == 'handy') Steckmaler.laeuft(c, g.id, p.ort[i], z._an[i] * z._finster, z._seit[i], t);
      }
      Steckmaler.hitze(c, p, s.hitze, 0);
    }
    Steckmaler.funken(c, p.dose(1) + Offset(p.weite / 2, 0), z._funken);
    if (s.glimmt case final i?) maleTippRing(c, z._mitte(i), t, r: 6);
    if (!z._begonnen) maleTippRing(c, z._mitte(z._erster), t, r: 6);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
