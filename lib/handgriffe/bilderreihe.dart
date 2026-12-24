import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/bilderreihe.dart';
import 'bild/stift.dart' show rastere;
import 'bilderreihe_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Bilder ansehen und nach dem ordnen, was darauf wächst ([BilderreiheSpiel]).
class BilderOrdnen extends StatefulWidget {
  const BilderOrdnen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<BilderOrdnen> createState() => _BilderOrdnenState();
}

/// Wo ein Bild gerade ist und wie es dabei schwingt.
class _Lage {
  Offset ort = Offset.zero;
  double neigung = 0, tempo = 0, ruhe = 0;
}

class _BilderOrdnenState extends HandgriffZustand<BilderOrdnen> {
  late final _spiel = BilderreiheSpiel(widget.szene);
  late final _art = Reihenart.aus(widget.szene.text('bild'));

  /// Für Tests.
  BilderreiheSpiel get spiel => _spiel;
  Reihenplan get plan => _plan!;
  Reihenplan? _plan;
  ui.Image? _raum;
  final _bilder = <int, ui.Image>{};
  late final _lagen = [
    for (var i = 0; i < _spiel.bilder.length; i++) _Lage()..ruhe = _art == Reihenart.laternen ? 0 : math.sin(i * 2.4 + 1) * 0.035,
  ];
  Size? _groesse;
  double _dichte = 2;
  Offset _zeiger = Offset.zero;

  /// Das Bild in der Hand und wie es dort liegt.
  int? _hand;
  Offset _griff = Offset.zero;

  /// Das Bild aus der Nähe und wie weit es schon da ist.
  int? _nah, _zuletzt;
  double _naehe = 0;
  bool _begonnen = false, _ende = false;
  int _falsch = 0, _kino = -1;

  /// Bilder aus der Nähe brauchen Platz: um jedes Motiv ein kleiner Rand für Schatten und Schein.
  static const _luft = 3.0;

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
    for (final b in [?_raum, ..._bilder.values]) {
      b.dispose();
    }
    _bilder.clear();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Reihenplan(frei, flaeche, _spiel.bilder.length, _art);
    _dichte = math.min(dichte, 2);
    _zeiger = p.platz(0);
    _wegDamit();
    _raum = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Reihenmaler.raum(c, p);
    });
    for (final (platz, i) in _spiel.folge.indexed) {
      _lagen[i].ort = p.platz(platz);
    }
  }

  /// Jedes Bild wird einmal gemalt, groß genug für die Nähe.
  ui.Image _bild(int i) => _bilder[i] ??= () {
    final k = math.min(_plan!.gross * einheit * _dichte, 900 / _art.ganz.longestSide), g = Size(_art.ganz.width + 2 * _luft, _art.ganz.height + 2 * _luft);
    return rastere(g * k, (c) {
      c
        ..scale(k)
        ..translate(g.width / 2, g.height / 2);
      Reihenmaler.bild(c, _art, _spiel.bilder[i], i, (id) => widget.leute?.call(id)?.look);
    });
  }();

  /// Welches Bild unter [p] ist.
  int? _bei(Offset p) {
    final g = _art.ganz * _plan!.mass;
    for (final i in _spiel.folge) {
      final d = p - _lagen[i].ort;
      if (d.dx.abs() < g.width / 2 + 0.6 && d.dy.abs() < g.height / 2 + 0.6) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    lebe();
    if (_spiel.geschafft || _nah != null) return;
    if (_bei(p) case final i?) {
      _hand = i;
      _griff = _lagen[i].ort - p;
      Haptics.selection();
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_hand case final h? when gezogen) {
      if (_spiel.halte(h, _plan!.naechster(p + _griff))) {
        Haptics.selection();
        Klang.instanz.spiele('karte', laut: 0.25, tonhoehe: 1.3, spuerbar: false);
      }
      lebe();
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_nah != null) {
      if (kurz) _weg();
      return;
    }
    final h = _hand;
    _hand = null;
    if (h == null) return;
    if (kurz) {
      _spiel.lasse();
      return _siehAn(h);
    }
    if (_spiel.lege()) {
      Haptics.medium();
      Klang.instanz.spiele(_art == Reihenart.fotos ? 'nadel' : 'karte', laut: 0.6);
    }
    setState(() {});
    lebe();
  }

  @override
  void verwerfe() {
    _hand = null;
    _spiel.lasse();
  }

  void _siehAn(int i) {
    _spiel.siehAn(i);
    Klang.instanz.spiele('blatt', laut: 0.5);
    setState(() => _nah = _zuletzt = i);
    final t = _spiel.bilder[i].text;
    if (t.isNotEmpty) melde(t);
    lebe();
  }

  void _weg() {
    Klang.instanz.spiele('blatt', laut: 0.35, tonhoehe: 1.2);
    setState(() => _nah = null);
    melde(null);
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, vorher = _spiel.fertig;
    _spiel.schritt(dt);
    if (_spiel.kino != _kino) {
      _kino = _spiel.kino;
      if (_kino >= 0) Klang.instanz.spiele(_art == Reihenart.laternen ? 'streichholz' : 'blatt', laut: 0.5, tonhoehe: 0.9 + _kino * 0.05);
    }
    _naehe += ((_nah == null ? 0 : 1) - _naehe) * (1 - math.exp(-dt * 13));
    var lebt = _spiel.geschafft && !_spiel.fertig || (_naehe - (_nah == null ? 0 : 1)).abs() > 0.002 || _hand != null || _art == Reihenart.laternen;
    if (p != null) {
      for (final (platz, i) in _spiel.sicht.indexed) {
        final l = _lagen[i], hand = _hand == i && gezogen, alt = l.ort;
        l.ort += ((hand ? _zeiger + _griff : p.platz(platz)) - l.ort) * (1 - math.exp(-dt * (hand ? 30 : 11)));
        // Wer schnell zieht, zieht schräg, und danach schwingt es aus.
        l
          ..tempo += (-(l.ort.dx - alt.dx) * (hand ? 0.4 : 0.16) - (l.neigung - (hand ? 0 : l.ruhe)) * 70 * dt - l.tempo * 6 * dt)
          ..neigung = (l.neigung + l.tempo * dt).clamp(-0.2, 0.2);
        if ((l.ort - alt).distance > 0.004 || l.tempo.abs() > 0.01) lebt = true;
      }
    }
    if (_spiel.fertig && !vorher) setState(() {});
    return lebt || _spiel.gezeigt != null;
  }

  void _pruefe() {
    if (_spiel.pruefe()) {
      ruheTasten();
      Haptics.heavy();
      Klang.instanz.spiele('glocke', laut: 0.4);
      melde(null);
    } else {
      Haptics.light();
      Klang.instanz.spiele('ruettel', laut: 0.4);
      for (final (platz, i) in _spiel.folge.indexed) {
        if (platz != i) _lagen[i].tempo += platz.isEven ? 1.6 : -1.6;
      }
      final f = widget.szene.worte('falsch'), l = L.of(context);
      melde(_falsch < f.length ? f[_falsch] : l.handgriff_bilder_falsch(_spiel.richtig));
      _falsch++;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (_nah != null) setState(() => _nah = null);
    final l = L.of(context), t = _spiel.tipp();
    melde(t == null ? l.handgriff_bilder_tipp_fertig : l.handgriff_bilder_tipp(t + 1));
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_bilder_hilfe)),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('bilder-fertig'))
          : _spiel.bewegt && !_spiel.geschafft && _nah == null
          ? HandgriffFertig(l.handgriff_bilder_pruefen, _pruefe, schluessel: const Key('bilder-pruefen'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('bilder-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _BilderOrdnenState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, laterne = z._art == Reihenart.laternen, kino = spiel.kino;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(z._raum!, voll(z._raum!), Offset.zero & size, fein)
      ..scale(z.einheit);

    /// Ein Bild mit der Mitte bei [o], [k] Einheiten je Einheit des Bildes. Gedreht wird um die Nadel oder den Haken.
    void bild(int i, Offset o, double k, double w, {double hell = 1}) {
      final b = z._bild(i), g = z._art.ganz, oben = Offset(0, -g.height / 2 * k);
      c
        ..save()
        ..translate(o.dx, o.dy + oben.dy)
        ..rotate(w)
        ..translate(0, -oben.dy);
      if (laterne) {
        // Der Schein auf den Scheiben dahinter.
        final r = g.width * k * (0.95 + (ruhig ? 0 : 0.03 * math.sin(t * 5 + i * 2)));
        c.drawCircle(Offset(0, 3 * k), r, Paint()..shader = ui.Gradient.radial(Offset(0, 3 * k), r, [Color.fromRGBO(255, 196, 104, 0.42 * hell), const Color(0x00FFC468)]));
      }
      c.drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: (g.width + 2 * _BilderOrdnenState._luft) * k, height: (g.height + 2 * _BilderOrdnenState._luft) * k), fein);
      if (laterne && hell < 1) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0, 3.5 * k), width: 25 * k, height: 30 * k), Radius.circular(2 * k)), Paint()..color = Color.fromRGBO(18, 22, 40, 0.5 * (1 - hell)));
      }
      c.restore();
    }

    double schwingt(int i) => z._lagen[i].neigung + (laterne && !ruhig ? math.sin(t * 1.1 + i * 1.9) * 0.02 : 0);
    // Solange noch gesucht wird, brennen die Laternen klein. Zum Schluss geht eine nach der anderen an.
    double hell(int i) => !laterne ? 1 : !spiel.geschafft ? 0.35 : i <= (spiel.vorbei >= spiel.kinoEnde ? spiel.bilder.length : (spiel.vorbei - 0.5) / BilderreiheSpiel.takt) ? 1 : 0.35;
    for (final i in spiel.folge) {
      if (i == z._hand) continue;
      final gerade = laterne && kino == i;
      if (spiel.gezeigt == i) _schein(c, p, z._lagen[i].ort, t);
      bild(i, z._lagen[i].ort, p.mass * (gerade ? 1.08 : 1), schwingt(i), hell: hell(i));
    }
    if (spiel.gezeigt case final i?) {
      final o = p.zahlBei(i);
      c.drawCircle(o, 2.6 * math.max(p.mass, 0.44) + (ruhig ? 0 : 0.25 * math.sin(t * 5)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0xFFFFD37A));
    }
    if (z._hand case final h?) bild(h, z._lagen[h].ort, p.mass * (z.gezogen ? 1.1 : 1.03), schwingt(h), hell: hell(h));

    void dunkel(double a) => c.drawRect(Offset.zero & z.flaeche, Paint()..color = Color.fromRGBO(8, 8, 14, a));
    if (z._naehe > 0.01) {
      final i = z._nah ?? z._zuletzt;
      if (i != null) {
        final k = Curves.easeOut.transform(z._naehe.clamp(0, 1));
        dunkel(0.62 * k);
        bild(i, Offset.lerp(z._lagen[i].ort, p.mitte, k)!, p.mass + (p.gross - p.mass) * k, schwingt(i) * (1 - k));
      }
    }
    // Daumenkino: alle an derselben Stelle, und das, was wächst, wächst.
    if (kino >= 0 && !laterne) {
      dunkel(0.62);
      bild(kino, p.mitte, p.gross, 0);
    }
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _schein(Canvas c, Reihenplan p, Offset o, double t) {
    final g = p.art.ganz * p.mass;
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: g.width + 2.2, height: g.height + 2.2), const Radius.circular(1.4)),
      Paint()
        ..color = const Color(0xFFFFD37A).withValues(alpha: ruhig ? 0.7 : 0.55 + 0.25 * math.sin(t * 5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
    );
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
