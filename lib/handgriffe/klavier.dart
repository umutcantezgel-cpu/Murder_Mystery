import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bild/geraet.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'klavier_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine Melodie hören und nachspielen, auf Klavier oder Spielzeugklavier.
class Klavier extends StatefulWidget {
  const Klavier({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Klavier> createState() => _KlavierState();
}

class _KlavierState extends HandgriffZustand<Klavier> {
  late final KlavierSpiel _spiel = KlavierSpiel(widget.szene);
  _Klavierbild? _bild;
  Offset _zeiger = Offset.zero;

  /// Tasten, die gerade unten sind, mit der Zeit, bis sie zurückfedern.
  final _tasten = <int, double>{};
  final _licht = <int, double>{};
  int? _wahl, _hand, _tippTaste;

  /// Laufzeit des Vorspiels; negativ zählt sie bis zum Einsatz herunter.
  double _uhr = 0, _warte = 0;
  int _naechster = 0;
  bool _notizen = false, _fund = false, _ende = false, _begonnen = false;

  String get _art => widget.szene.text('instrument', 'klavier') == 'spieluhr' ? 'spieluhr' : 'klavier';

  /// Wer die Melodie vorspielt, wenn es nicht das Instrument selbst ist: `rohr`
  /// sind die Heizungsrohre im Treppenhaus.
  String get _vorspielArt => widget.szene.text('vorspiel', _art) == 'rohr' ? 'rohr' : _art;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.06, const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _bild?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_bild?.pixel == pixel) return;
    _bild?.dispose();
    _bild = _Klavierbild(_spiel, _art, flaeche, frei, pixel, einheit, math.min(dichte, 2));
    _zeiger = _bild!.tastatur.center;
  }

  void _klinge(int m, {double laut = 1, bool licht = false, double lang = 0.3}) {
    if (_spiel.stumm.contains(m) && !_spiel.fund && _spiel.phase != KlavierPhase.vorspiel) {
      Klang.instanz.spiele('taste_stumm', laut: 0.9);
    } else {
      Klang.instanz.taste(m, art: _spiel.phase == KlavierPhase.vorspiel ? _vorspielArt : _art, laut: laut);
    }
    _tasten[m] = lang;
    if (licht) _licht[m] = 1;
  }

  void _vorspiel([double nach = 0.45]) {
    _spiel.vorspiel();
    _uhr = -nach;
    _naechster = 0;
    _warte = 0;
    setState(() {
      _begonnen = true;
      _tippTaste = null;
    });
    lebe();
  }

  @override
  bool schritt(double dt) {
    for (final m in [..._tasten.keys]) {
      if (m != _hand && (_tasten[m] = _tasten[m]! - dt) <= 0) _tasten.remove(m);
    }
    for (final m in [..._licht.keys]) {
      if ((_licht[m] = _licht[m]! - dt * 1.8) <= 0) _licht.remove(m);
    }
    if (_warte > 0 && (_warte -= dt) <= 0) {
      if (_spiel.phase == KlavierPhase.geschafft) {
        setState(() => _ende = true);
      } else {
        _vorspiel(0.1);
      }
    }
    if (_spiel.phase == KlavierPhase.vorspiel) {
      _uhr += dt;
      var ab = 0.0;
      for (var i = 0; i < _spiel.laenge; i++) {
        final t = _spiel.melodie[i], s = t.lang * _spiel.schlag;
        if (i == _naechster && _uhr >= ab) {
          _naechster++;
          _klinge(t.midi, laut: 0.95, licht: _spiel.leuchtet(i), lang: _spiel.leuchtet(i) ? s * 0.75 : 0);
        }
        ab += s;
      }
      if (_uhr > ab + 0.1) {
        _spiel.nachspiel();
        setState(() {});
      }
      return true;
    }
    return gedrueckt || _warte > 0 || _tasten.isNotEmpty || _licht.isNotEmpty || _tippTaste != null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _wahl = null;
    final m = _bild!.tasteBei(p);
    if (m != null) _spiele(m);
    lebe();
  }

  /// Wer gedrückt weiterzieht, gleitet über die Tasten; das zählt nicht mit.
  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_hand case final m?) _tasten[m] = 0.06;
    _hand = null;
    lebe();
  }

  @override
  void verwerfe() => lasse(_zeiger, kurz: false);

  void _spiele(int m) {
    if (_ende || _fund || _warte > 0) return;
    if (_spiel.phase == KlavierPhase.vorspiel) {
      _spiel.nachspiel();
      setState(() {});
    }
    _hand = m;
    _klinge(m, lang: 0.35);
    Haptics.selection();
    final hatte = _spiel.fund, gut = _spiel.druecke(m), l = L.of(context);
    if (!hatte && _spiel.fund && widget.szene['versteck'] is Map) {
      melde(null);
      Klang.instanz.spiele('blatt', laut: 0.6);
      setState(() => _fund = true);
      return;
    }
    if (gut == null) return lebe();
    if (m == _tippTaste) _tippTaste = null;
    final o = _bild!.mitte(m);
    if (!gut) {
      Haptics.light();
      zeigeEffekt(o);
      melde(l.handgriff_klavier_falsch);
      _warte = 0.9;
    } else if (_spiel.phase != KlavierPhase.nachspiel) {
      Haptics.medium();
      zeigeEffekt(_bild!.blatt.center, funkeln: true);
      melde(_spiel.phase == KlavierPhase.geschafft ? null : l.handgriff_klavier_weiter);
      _warte = _spiel.phase == KlavierPhase.geschafft ? 1.3 : 1.1;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (_spiel.phase != KlavierPhase.nachspiel) return _vorspiel();
    _spiel.tipps++;
    setState(() => _tippTaste = _spiel.dran);
    melde(L.of(context).handgriff_klavier_tipp);
    lebe();
  }

  /// Pfeile wählen eine Taste, Enter schlägt sie an.
  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey, b = _bild!;
    final um = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowUp ? 1 : (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.arrowDown ? -1 : 0);
    if (um != 0) {
      if (e is! KeyUpEvent) setState(() => _wahl = ((_wahl ?? (um > 0 ? _spiel.unten - 1 : _spiel.oben + 1)) + um).clamp(b.von, b.bis));
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) {
        if (_spiel.phase == KlavierPhase.bereit && _warte <= 0) {
          _vorspiel();
        } else {
          _spiele(_wahl ??= _spiel.unten);
        }
      }
      if (e is KeyUpEvent) lasse(_zeiger, kurz: true);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    final versteck = widget.szene['versteck'] is Map ? (widget.szene['versteck']! as Map).cast<String, Object?>() : const <String, Object?>{};
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: s.teile.length < 2 ? null : l.handgriff_stand(math.min(s.runde + (s.phase == KlavierPhase.geschafft ? 1 : 0), s.teile.length), s.teile.length),
      onZurueck: widget.onZurueck,
      onTipp: s.phase == KlavierPhase.nachspiel ? _tipp : null,
      onTaste: _tastatur,
      tasten: [HandgriffTaste(l.handgriff_tasten_waehlen), HandgriffTaste.druck(l.handgriff_tasten_spielen)],
      meldung: meldung ?? (_begonnen ? (s.phase == KlavierPhase.nachspiel ? l.handgriff_klavier_du : null) : l.handgriff_klavier_hilfe),
      werkzeuge: [if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true))],
      fertig: s.phase == KlavierPhase.geschafft ? null : HandgriffFertig(_begonnen ? l.handgriff_klavier_nochmal : l.handgriff_klavier_hoeren, _vorspiel, schluessel: const Key('klavier-hoeren')),
      auflage: _notizen
          ? HandgriffAuflage(titel: l.handgriff_notizen, zettel: notizen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _notizen = false))
          : _fund
              ? HandgriffAuflage(
                  titel: versteck.text('name'),
                  text: versteck.text('text'),
                  knopf: l.handgriff_weiter,
                  bild: FundBild(versteck.text('was', 'zettel'), 7, farbe: farbeAus(versteck.text('farbe'))),
                  onKnopf: () {
                    setState(() => _fund = false);
                    if (_spiel.phase == KlavierPhase.nachspiel && _spiel.gespielt == 0) return;
                    lebe();
                  },
                )
              : _ende
                  ? HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis))
                  : null,
      szene: spielflaeche(flaechenKey: const Key('klavier-flaeche'), cursor: SystemMouseCursors.click, maler: () => _KlavierMaler(this)),
    );
  }
}

/// Gehäuse und Notenblatt; die Tasten liegen beweglich darüber.
class _Klavierbild {
  _Klavierbild(this.spiel, this.art, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    final hoch = frei.height > frei.width, spielzeug = art == 'spieluhr';
    von = spiel.unten;
    bis = spiel.oben;
    final wunsch = hoch ? 5.2 : 6.6, breite = frei.width - 3;
    // Breite Schirme zeigen mehr Tasten, statt sie aufzublasen.
    while (breite / (KlavierSpiel.weisse(von, bis) + 1) > wunsch && von > 48 && bis < 95) {
      do {
        bis++;
      } while (spiel.schwarz(bis));
      if (breite / (KlavierSpiel.weisse(von, bis) + 1) <= wunsch) break;
      do {
        von--;
      } while (spiel.schwarz(von));
    }
    b = breite / KlavierSpiel.weisse(von, bis);
    final h = hoch ? math.min(frei.height * 0.4, b * 6.4) : frei.height * 0.5;
    tastatur = Rect.fromLTWH(frei.left + 1.5, frei.bottom - h - (hoch ? 5 : 3.5), breite, h);
    var x = tastatur.left;
    for (var m = von; m <= bis; m++) {
      if (spiel.schwarz(m)) {
        plaetze[m] = Rect.fromLTWH(x - b * 0.3, tastatur.top, b * 0.6, h * 0.62);
      } else {
        plaetze[m] = Rect.fromLTWH(x, tastatur.top, b, h);
        x += b;
      }
    }
    final oben = frei.top + 1, unten = tastatur.top - (hoch ? 9 : 5.5);
    blatt = hoch
        ? Rect.fromCenter(center: Offset(frei.center.dx, (oben + unten) / 2 + 0.5), width: frei.width - 7, height: math.min(unten - oben - 3, frei.width * 0.62))
        : Rect.fromLTRB(frei.left + frei.width * 0.14, oben, frei.right - frei.width * 0.14, unten - 0.6);
    grund = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _grund(c, hoch, spielzeug);
    });
  }

  final KlavierSpiel spiel;
  final String art;
  final Size flaeche, pixel;
  final Rect frei;
  late int von, bis;
  late final double b;
  late final Rect tastatur, blatt;
  final plaetze = <int, Rect>{};
  late final ui.Image grund;

  Offset mitte(int m) => (plaetze[m] ?? tastatur).bottomCenter - Offset(0, b * 0.9);

  int? tasteBei(Offset p) {
    for (final dunkel in const [true, false]) {
      for (final MapEntry(:key, :value) in plaetze.entries) {
        if (spiel.schwarz(key) == dunkel && (dunkel ? value.inflate(b * 0.06) : value).contains(p)) return key;
      }
    }
    return null;
  }

  void _grund(Canvas c, bool hoch, bool spielzeug) {
    final f = Offset.zero & flaeche, s = Stift(c, 21);
    final holz = farbeAus(spiel.szene.text('farbe')) ?? (spielzeug ? const Color(0xFF9C2F28) : const Color(0xFF3A1F16));
    Untergrund(c, flaeche, 5, farbe: ton(holz, -0.35)).male(spiel.szene.text('grund', 'dielen'));
    c.drawRect(f, Paint()..color = const Color(0x59000000));
    // Oberteil mit Notenpult, darunter Klappe und Schlüsselleiste.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, frei.top - 4, f.right + 2, tastatur.top - 1)), holz, h: 0);
    final feld = RRect.fromRectAndRadius(Rect.fromLTRB(frei.left + 0.5, frei.top - 1.5, frei.right - 0.5, tastatur.top - (hoch ? 7.5 : 4.6)), const Radius.circular(1.4));
    c
      ..drawRRect(feld.shift(const Offset(0.25, 0.3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0x40FFE3BC))
      ..drawRRect(feld, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0xB3000000));
    if (!spielzeug) {
      // Kerzenhalter und Name in Messing.
      maleText(c, 'M O R T E N S E N', Offset(frei.center.dx, tastatur.top - (hoch ? 4.6 : 2.9)), hoch ? 1.9 : 1.6, messing, schrift: MSchriftFamilie.titel, dick: FontWeight.w700);
    }
    s.metall(eckPfad(Offset(blatt.center.dx, blatt.bottom + 0.7), blatt.width + 3, 1.2, 0.5), messing, h: 0.7);
    c
      ..save()
      ..translate(blatt.center.dx, blatt.center.dy)
      ..rotate(-0.008);
    s.papier(s.blatt(blatt.width, blatt.height), const Color(0xFFF0E6CE), h: 0.9, fasern: 240);
    c.restore();
    // Filzstreifen und Kasten der Tasten.
    c.drawRect(tastatur.inflate(1.2), Paint()..color = const Color(0xFF0B0908));
    s.koerper(Path()..addRect(Rect.fromLTRB(tastatur.left - 1, tastatur.top - 1.4, tastatur.right + 1, tastatur.top)), const Color(0xFF7E1F22), h: 0.2);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, tastatur.bottom + 0.9, f.right + 2, tastatur.bottom + 5.4)), ton(holz, 0.05), h: 0.9);
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(blatt.center, f.longestSide * 0.72, const [Color(0x2EFFD592), Color(0x00000000), Color(0xB3000000)], const [0, 0.35, 1]));
  }

  void dispose() => grund.dispose();
}

class _KlavierMaler extends CustomPainter {
  _KlavierMaler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KlavierState z;

  @override
  void paint(Canvas c, Size size) {
    final b = z._bild!;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    _noten(c, b);
    for (final dunkel in const [false, true]) {
      for (final MapEntry(key: m, value: r) in b.plaetze.entries) {
        if (z._spiel.schwarz(m) == dunkel) dunkel ? _schwarz(c, b, m, r) : _weiss(c, b, m, r);
      }
    }
    // Schatten der Klappe auf den Tasten.
    final t = b.tastatur;
    c.drawRect(Rect.fromLTWH(t.left, t.top, t.width, 2.2), Paint()..shader = ui.Gradient.linear(t.topLeft, t.topLeft + const Offset(0, 2.2), const [Color(0x99000000), Color(0x00000000)]));
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  /// Schein auf einer Taste: beim Vorspielen, als Tipp, als Wahl der Pfeiltasten.
  double _schein(int m) => math.max(z._licht[m] ?? 0, m == z._tippTaste ? 0.65 + 0.35 * math.sin(z.zeit.value * 5) : 0);

  void _weiss(Canvas c, _Klavierbild b, int m, Rect platz) {
    final unten = z._tasten.containsKey(m), r = Rect.fromLTRB(platz.left + 0.07, platz.top, platz.right - 0.07, platz.bottom - (unten ? 0 : b.b * 0.07));
    final rr = RRect.fromRectAndCorners(r, bottomLeft: Radius.circular(b.b * 0.1), bottomRight: Radius.circular(b.b * 0.1)), lippe = r.bottom - b.b * (unten ? 0.05 : 0.16);
    c
      ..drawRRect(rr, Paint()..color = unten ? const Color(0xFFA89E8A) : const Color(0xFFBFB5A0))
      ..drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTRB(r.left, r.top, r.right, lippe), bottomLeft: Radius.circular(b.b * 0.1), bottomRight: Radius.circular(b.b * 0.1)),
        Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, unten ? const [Color(0xFFB9AF9B), Color(0xFFE2D9C6), Color(0xFFD9CFBA)] : const [Color(0xFFDDD4C2), Color(0xFFFBF6EA), Color(0xFFF1E9D8)], const [0, 0.5, 1]),
      )
      ..drawLine(Offset(r.left + 0.12, r.top), Offset(r.left + 0.12, lippe), Paint()..strokeWidth = 0.14..color = const Color(0x8CFFFFFF))
      ..drawLine(Offset(r.right - 0.06, r.top), Offset(r.right - 0.06, lippe), Paint()..strokeWidth = 0.14..color = const Color(0x40000000));
    if (unten) c.drawRect(Rect.fromLTWH(r.left, r.top, b.b * 0.22, r.height), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + Offset(b.b * 0.22, 0), const [Color(0x59000000), Color(0x00000000)]));
    final a = _schein(m);
    if (a > 0) c.drawRRect(rr, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [gold.withValues(alpha: 0.25 * a), gold.withValues(alpha: 0.9 * a)]));
    if (m == z._wahl) _wahlpunkt(c, Offset(r.center.dx, lippe - b.b * 0.5), b.b * 0.2);
  }

  void _schwarz(Canvas c, _Klavierbild b, int m, Rect r) {
    final unten = z._tasten.containsKey(m), h = r.height * (unten ? 0.985 : 1), k = Rect.fromLTWH(r.left, r.top, r.width, h);
    final kante = k.width * 0.14, vorn = k.bottom - h * (unten ? 0.05 : 0.1);
    c
      ..drawRRect(RRect.fromRectAndRadius(k.shift(Offset(k.width * (unten ? 0.08 : 0.2), k.width * (unten ? 0.06 : 0.16))), Radius.circular(kante)), Paint()..color = const Color(0x80000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, b.b * 0.05))
      ..drawRRect(RRect.fromRectAndRadius(k, Radius.circular(kante)), Paint()..color = const Color(0xFF0D0B0C))
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(k.left + kante, k.top, k.right - kante, vorn), Radius.circular(kante)),
        Paint()..shader = ui.Gradient.linear(k.topLeft, k.bottomRight, const [Color(0xFF3D383A), Color(0xFF1B1819), Color(0xFF353032)], const [0, 0.5, 1]),
      )
      ..drawLine(Offset(k.left + kante * 1.5, k.top + 1), Offset(k.left + kante * 1.5, vorn - kante), Paint()..strokeWidth = k.width * 0.06..strokeCap = StrokeCap.round..color = const Color(0x40FFFFFF));
    final a = _schein(m);
    if (a > 0) c.drawRRect(RRect.fromRectAndRadius(k, Radius.circular(kante)), Paint()..color = gold.withValues(alpha: 0.8 * a));
    if (m == z._wahl) _wahlpunkt(c, Offset(k.center.dx, vorn - k.width * 0.7), b.b * 0.18);
  }

  static void _wahlpunkt(Canvas c, Offset o, double r) => c
    ..drawCircle(o, r * 1.5, Paint()..color = const Color(0x66000000))
    ..drawCircle(o, r, Paint()..color = const Color(0xFFC8372D));

  /// Das Notenblatt füllt sich mit dem, was schon sitzt; der Rest sind Punkte.
  void _noten(Canvas c, _Klavierbild b) {
    final s = z._spiel, n = s.melodie.length;
    if (n == 0) return;
    const tinte = Color(0xFF2A211A);
    // Bei vielen Tönen zwei Zeilen.
    final reihen = n > 9 && b.blatt.height > 18 ? 2 : 1, jeZeile = (n / reihen).ceil(), zeile = b.blatt.height / reihen;
    for (var z0 = 0; z0 < reihen; z0++) {
      final m = Offset(b.blatt.center.dx, b.blatt.top + zeile * (z0 + 0.5)), d = math.min(zeile * 0.1, 2.0), links = b.blatt.left + 2.4, rechts = b.blatt.right - 2.4;
      for (var i = -2; i <= 2; i++) {
        c.drawLine(Offset(links, m.dy + i * d), Offset(rechts, m.dy + i * d), Paint()..strokeWidth = 0.1..color = const Color(0x99352A20));
      }
      for (final x in [links, rechts]) {
        c.drawLine(Offset(x, m.dy - 2 * d), Offset(x, m.dy + 2 * d), Paint()..strokeWidth = x == rechts && z0 == reihen - 1 ? 0.45 : 0.14..color = const Color(0xB3352A20));
      }
      final ab = z0 * jeZeile, bis = math.min(n, ab + jeZeile), weit = (rechts - links - 3) / jeZeile;
      for (var i = ab; i < bis; i++) {
        final x = links + 2 + (i - ab + 0.5) * weit, midi = s.melodie[i].midi;
        final fertig = s.phase == KlavierPhase.geschafft || i < (s.runde == 0 ? 0 : s.teile[s.runde - 1]) || s.phase == KlavierPhase.nachspiel && i < s.gespielt;
        final klingt = s.phase == KlavierPhase.vorspiel && i == z._naechster - 1;
        if (!fertig) {
          if (i < s.laenge) c.drawCircle(Offset(x, m.dy), d * (klingt ? 0.62 : 0.26), Paint()..color = klingt ? const Color(0xFFC8372D) : const Color(0x73352A20));
          continue;
        }
        // Stufe über der Mittellinie (H4): sieben weiße Tasten je Oktave.
        final stufe = _stufe(midi) - _stufe(_mitteTon(s)), y = m.dy - stufe * d / 2, kopf = Offset(x, y);
        for (var h = 6; h <= stufe.abs(); h += 2) {
          final hy = m.dy - (stufe > 0 ? h : -h) * d / 2;
          c.drawLine(Offset(x - d * 1.1, hy), Offset(x + d * 1.1, hy), Paint()..strokeWidth = 0.1..color = const Color(0x99352A20));
        }
        if (s.schwarz(midi)) maleText(c, '♯', kopf - Offset(d * 1.35, 0), d * 2.1, tinte, schrift: MSchriftFamilie.lesen);
        c
          ..save()
          ..translate(kopf.dx, kopf.dy)
          ..rotate(-0.35)
          ..drawOval(Rect.fromCenter(center: Offset.zero, width: d * 1.32, height: d * 0.92), Paint()..color = tinte)
          ..restore();
        final auf = stufe < 0 ? -1.0 : 1.0, sx = x - auf * d * 0.58;
        c.drawLine(Offset(sx, y), Offset(sx, y + auf * d * 3.1), Paint()..strokeWidth = 0.17..color = tinte);
      }
    }
  }

  static int _stufe(int m) => 7 * (m ~/ 12) + const [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6][m % 12];

  /// Der Ton auf der Mittellinie: H4, für hohe Melodien eine Oktave höher.
  static int _mitteTon(KlavierSpiel s) => s.melodie.fold(0, (a, t) => a + t.midi) / s.melodie.length > 76 ? 83 : 71;

  @override
  bool shouldRepaint(_KlavierMaler alt) => true;
}
