import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/tischrunde.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tischrunde_spiel.dart';
import 'zustand.dart';

/// Halbe Sätze rund um einen Tisch: Was auf einem Blatt unten anfängt, hört nebenan oben auf ([TischrundeSpiel]).
class Tischrunde extends StatefulWidget {
  const Tischrunde({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tischrunde> createState() => _TischrundeState();
}

class _TischrundeState extends HandgriffZustand<Tischrunde> {
  late final _spiel = TischrundeSpiel(widget.szene);

  /// Für Tests.
  TischrundeSpiel get spiel => _spiel;
  Rundenplan get plan => _plan!;

  Rundenplan? _plan;
  Rundenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false;

  /// Das Blatt am Finger, und ob der Finger gerade liest.
  int? _zieht;
  bool _liest = false;

  /// Wo die Blätter in der Hand und das neben dem letzten gerade sind: Mitte, Größe, Drehung.
  final _lage = <int, (Offset, double, double)>{};

  /// Nach einem ganzen Satz rückt alles um einen Stuhl weiter: 1 steht noch da, 0 ist angekommen.
  double _rueckt = 0;
  late final _faden = List.filled(_spiel.blaetter.length, 0.0);
  String? _spaeter;
  double _bisSpaeter = 0, _ruckelt = 0;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _spiel.gelegt - 1; i++) {
      _faden[i] = 1;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Rundenplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Rundenmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    _lage.clear();
    if (erst) _zeiger = _weiter;
  }

  Offset get _weiter => _plan!.nah.bottomCenter + const Offset(0, 0.4);

  int? _inHand(Offset p) {
    for (final (i, r) in _plan!.faecher.indexed) {
      if (r.contains(p) && _spiel.stapel.contains(_spiel.faecher[i]) && _spiel.probe != _spiel.faecher[i]) return _spiel.faecher[i];
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel, t = _plan!;
    if (s.lage != Rundlage.sucht || s.geschafft) return;
    if (_inHand(p) case final i?) {
      Haptics.selection();
      _klinge('hand_blatt', 0.35, 1.2);
      setState(() => _zieht = i);
      return;
    }
    // Lesen fängt links an; ein Blatt, das nur probehalber daliegt, lässt sich wieder nehmen.
    if (s.kannLesen && t.nah.contains(p) && t.weg(p) < 0.42) {
      setState(() => _liest = true);
      s.zeige(t.weg(p));
    } else if (s.probe != null && t.lage(t.rechts).contains(p)) {
      setState(() => _zieht = s.probe);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (gedrueckt && _liest) _spiel.zeige(_plan!.weg(p));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, t = _plan!;
    if (_liest) {
      setState(() => _liest = false);
      kurz ? s.liesVor(_dauer()) : s.lass();
      return;
    }
    if (_zieht case final z?) {
      setState(() => _zieht = null);
      if (s.probe == z) {
        // Angetippt liest es vor, weggezogen kommt es zurück in die Hand.
        if (kurz) {
          s.liesVor(_dauer());
        } else if (!t.nah.contains(p)) {
          s.nimm();
          _klinge('hand_blatt', 0.3, 0.9);
        }
      } else if (kurz || !t.hand.contains(p)) {
        s.lege(z, _hoere);
      }
    }
  }

  @override
  void verwerfe() {
    _zieht = null;
    if (_liest) _spiel.lass();
    _liest = false;
  }

  /// So lange braucht man, um den ganzen Satz zu lesen.
  double _dauer() => 1.4 + 0.06 * (_spiel.links.unten.length + (_spiel.rechts ?? _spiel.blaetter[_spiel.gelegt % _spiel.blaetter.length]).oben.length);

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Rundsagt was, {Rundblatt? blatt}) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Rundsagt.blatt:
        Haptics.selection();
        _klinge('blatt', 0.5);
        melde(null);
      case Rundsagt.anfang:
        melde(blatt!.unten);
      case Rundsagt.ende:
        melde(blatt!.oben);
      case Rundsagt.passt:
        Haptics.medium();
        ruheTasten();
        for (final (i, n) in const [0, 7, 12].indexed) {
          Klang.instanz.taste(60 + s.gelegt % 5 * 2 + n, art: 'spieluhr', laut: 0.22, nach: Duration(milliseconds: 90 * i));
        }
        zeigeEffekt(_plan!.nah.center, funkeln: true);
        if (blatt!.gut.isNotEmpty) _sagSpaeter(blatt.gut, 1.0);
      case Rundsagt.falsch:
        Haptics.light();
        ruheTasten();
        _ruckelt = 1;
        _klinge('regung_stuhl', 0.4, 1.1);
        _sagSpaeter(widget.szene.text('falsch', l.handgriff_tischrunde_falsch), 0.7);
      case Rundsagt.weiter:
        _rueckt = 1;
        _klinge('hand_blatt', 0.35);
        if (zeigerSichtbar) _zeiger = _weiter;
        if (s.ringschluss) melde(l.handgriff_tischrunde_schluss);
      case Rundsagt.schluss:
        Haptics.medium();
        _klinge('tisch_glocke', 0.5, 1, 300);
        for (var i = 0; i < 8; i++) {
          Klang.instanz.taste(60 + const [0, 4, 7, 12, 7, 12, 16, 19][i], art: 'spieluhr', laut: 0.2, nach: Duration(milliseconds: 500 + 150 * i));
        }
      case Rundsagt.geschafft:
    }
    setState(() {});
  }

  void _sagSpaeter(String text, double sekunden) {
    _spaeter = text;
    _bisSpaeter = sekunden;
  }

  void _tipp() {
    _zieht = null;
    _liest = false;
    final s = _spiel;
    s.tipp(1.4 + 0.06 * (s.links.unten.length + s.blaetter[s.gelegt % s.blaetter.length].oben.length), _hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.probe, s.gelegt);
    s.schritt(dt, _hoere);
    if (_spaeter case final t?) {
      _bisSpaeter -= dt;
      if (_bisSpaeter <= 0) {
        _spaeter = null;
        melde(t);
      }
    }
    _ruckelt = math.max(0, _ruckelt - dt * 1.6);
    _rueckt = math.max(0, _rueckt - dt * 1.9);
    for (var i = 0; i < _faden.length; i++) {
      final da = i < s.gelegt - 1 || i == s.gelegt - 1 && (s.lage == Rundlage.passt || s.geschafft);
      if (da) _faden[i] = math.min(1, _faden[i] + dt * 1.6);
    }
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    for (final (k, i) in s.faecher.indexed) {
      if (!s.stapel.contains(i)) continue;
      final (o, g, w) = _ziel(k, i);
      final alt = _lage[i];
      if (alt == null) {
        _lage[i] = (o, g, w);
        continue;
      }
      final t = _zieht == i && gezogen ? 28.0 : 10.0;
      _lage[i] = (Offset(zu(alt.$1.dx, o.dx, t), zu(alt.$1.dy, o.dy, t)), zu(alt.$2, g, 11), zu(alt.$3, w, 10));
    }
    if (vorher != (s.fertig, s.lage, s.probe, s.gelegt)) setState(() {});
    return true;
  }

  (Offset, double, double) _ziel(int fach, int i) {
    final p = _plan!, s = _spiel;
    if (_zieht == i && gezogen && gedrueckt) return (_zeiger - Offset(0, finger ? 5 : 0), 0.62, -0.04);
    if (s.probe == i) return (p.rechts, 1, 0.012);
    final r = p.faecher[fach], hoch = _zieht == i || !finger && _zeiger != Offset.zero && r.contains(_zeiger);
    return (r.center + Offset(0, (hoch ? -1.1 : 0) + 0.3 * math.sin(fach * 2.3)), p.handK, 0.05 * math.sin(fach * 1.7 + 0.6));
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft || s.lage != Rundlage.sucht
        ? ''
        : s.kannLesen
        ? l.handgriff_tischrunde_lesen
        : s.ganz == 0
        ? widget.szene.text('anfang', l.handgriff_tischrunde_legen)
        : l.handgriff_tischrunde_naechstes;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_tischrunde_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.ganz}/${s.saetze}',
      meldungUnten: g.height > g.width * 0.9 ? null : Rundenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tischrunde-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tischrunde-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TischrundeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, n = s.blaetter.length;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    // Der Tisch von oben: was liegt, der Faden dazwischen, und wer als Nächstes dran ist.
    final welle = s.geschafft ? s.seitEnde * 1.1 : 0.0;
    for (var i = 0; i < n; i++) {
      if (s.geschafft) {
        final d = (welle * n - i) % n / n;
        m.scheint(c, i, (1 - d) * math.min(1, welle * 3));
      } else if (i == s.gelegt % n || i == s.gelegt - 1) {
        m.scheint(c, i, i == s.gelegt - 1 ? 0.5 : 0.75 + 0.25 * math.sin(t * 4));
      }
    }
    for (var i = 0; i < s.gelegt; i++) {
      final (o, w) = p.platz(i);
      m.blatt(c, i, o, k: p.kleinK, w: w);
    }
    if (s.gelegt < n && s.probe != null) {
      final (o, w) = p.platz(s.gelegt);
      m.blatt(c, s.probe!, o, k: p.kleinK, w: w, alpha: s.lage == Rundlage.passt ? 1 : 0.5);
    }
    for (var i = 0; i < n; i++) {
      m.faden(c, i, z._faden[i], s.geschafft ? 1 : 0.8);
    }
    // Aus der Nähe: links das letzte, rechts das nächste.
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.nah.deflate(0.3), const Radius.circular(1.5)));
    final r = Curves.easeInOut.transform(z._rueckt), weg = p.rechts.dx - p.links.dx, ruck = z._ruckelt > 0 ? 0.5 * z._ruckelt * math.sin(t * 34) : 0.0;
    if (s.geschafft) {
      // Zum Schluss liegen alle hintereinander und ziehen einmal vorbei.
      final von = s.geschlossen ? 0 : -1, u = von + Curves.easeInOut.transform(math.min(1, s.seitEnde / 2.8)) * (n - von);
      for (var i = -2; i <= n + 2; i++) {
        final x = p.links.dx + (i - u) * weg;
        if (x > p.nah.left - weg && x < p.nah.right + weg) m.blatt(c, (i + n - 1) % n, Offset(x, p.links.dy), schatten: 0.5);
      }
    } else {
      if (r > 0 && s.gelegt >= 2) m.blatt(c, s.gelegt - 2, p.links + Offset(weg * (r - 1), 0), schatten: 0.5);
      final l = p.links + Offset(weg * r, 0);
      m.blatt(c, s.gelegt - 1, l, w: -0.012 * (1 - r), schatten: 0.5);
      if (s.ringschluss) m.blatt(c, 0, p.rechts + Offset(weg * r, 0), w: 0.012, schatten: 0.5);
      if (s.rechts != null || s.lage != Rundlage.sucht) {
        final u = s.lage == Rundlage.sucht ? s.lesen : 1.0;
        if (s.kannLesen && u == 0 && !z._liest && r == 0 && (z._lage[s.probe]?.$2 ?? 1) > 0.97) m.spur(c, t);
        m.strichUeber(c, s.gelegt - 1, l, true, math.min(1, u * 2), w: -0.012);
      }
    }
    c.restore();
    // Die Hand, das Blatt am Finger zuletzt.
    for (final (oben, wer) in [for (final i in s.faecher) if (s.stapel.contains(i)) (i == z._zieht || i == s.probe, i)]..sort((a, b) => (a.$1 ? 1 : 0) - (b.$1 ? 1 : 0))) {
      final l = z._lage[wer];
      if (l == null) continue;
      final (o, k, w) = l;
      final da = s.probe == wer, x = da ? ruck : 0.0;
      m.blatt(c, wer, o + Offset(x, 0), k: k, w: w, schatten: oben && !da ? 1.6 : 0.5);
      if (da && k > 0.9) m.strichUeber(c, wer, o + Offset(x, 0), false, (s.lage == Rundlage.sucht ? s.lesen : 1.0) * 2 - 1, w: w);
    }
    if (s.ringschluss) m.strichUeber(c, 0, p.rechts + Offset(weg * r, 0), false, (s.lage == Rundlage.sucht ? s.lesen : 1.0) * 2 - 1, w: 0.012);
    if (s.lage == Rundlage.passt) m.grosserFaden(c, s.seit * 2.4, 1);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
