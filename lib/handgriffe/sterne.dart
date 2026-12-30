import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'sterne_spiel.dart';

/// Auf dem Rücken liegen und in den Himmel sehen ([SterneSpiel]): Sternbilder
/// von der Karte am gedrehten Himmel wiederfinden und nachziehen, vom Wagen aus
/// den Polarstern finden und daraus eine Himmelsrichtung lesen.
class Sterne extends StatefulWidget {
  const Sterne({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Sterne> createState() => _SterneState();
}

/// Ausschnitt des Himmels: Mitte in Grad und Bildpunkte je Grad.
typedef _Blick = (Offset, double);

class _SterneState extends AufgabeZustand<Sterne> {
  late final SterneSpiel _spiel = SterneSpiel(widget.szene)..uebernimm(widget.vorher);
  ui.Image? _band;

  Rect _himmel = Rect.zero, _karte = Rect.zero;
  _Blick? _blick;
  double _zeit = 0;

  /// Stern, an dem die Linie hängt, der Finger, und worüber er gerade steht.
  int? _von, _ueber;
  Offset? _finger;
  double _weile = 0;

  /// Falsche Linie, die verblasst, und eine Linie, auf die der Tipp zeigt.
  (int, int, double)? _falsch;
  int _tippLinie = -1;

  /// Wie oft die Zeigersterne verlängert sind, und ob gerade daran gezogen wird.
  double _mal = 1;
  bool _amZug = false;

  /// Winkel am Kompassring, die nicht stimmten, und der, auf dem die Tasten stehen.
  final Set<int> _verworfen = {};
  int _feld = -1;
  double _fest = 0;

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get beschaeftigt => _finger != null;
  @override
  bool get richtig => _spiel.fertig;
  @override
  String anleitung(L l) => l.handgriff_sterne_hilfe;

  @override
  void uebernimm() {
    _spiel.uebernimm(widget.vorher);
    _raeumeAuf();
  }

  void _raeumeAuf() {
    _von = _ueber = _finger = _falsch = null;
    _tippLinie = _feld = -1;
    _mal = 1;
    _amZug = false;
    _verworfen.clear();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _band?.dispose();
    super.dispose();
  }

  // --- Blick ---------------------------------------------------------------------

  _Blick _ziel() {
    final s = _spiel.jetzt, kurz = _himmel.shortestSide;
    if (s == null || s.richtung.isNotEmpty) return (Offset.zero, kurz * 0.5 / 66);
    final punkte = s.pol ? [_spiel.zeiger.$1, _spiel.zeiger.$2, _spiel.polarstern] : [for (var i = 0; i < _spiel.bild!.sterne.length; i++) _spiel.sterne[_spiel.stern(s.bild, i)].$1];
    var feld = Rect.fromPoints(punkte.first, punkte.first);
    for (final p in punkte) {
      feld = feld.expandToInclude(Rect.fromPoints(p, p));
    }
    // Nie genau in der Mitte: Man soll suchen.
    final luft = s.pol ? 13.0 : math.max(17.0, feld.longestSide * 0.62);
    final massstab = math.min(_himmel.width / (feld.width + luft * 1.35), _himmel.height / (feld.height + luft * 1.35));
    final weg = s.pol ? Offset.zero : Offset.fromDirection(_spiel.schritt * 2.1 + 0.7, luft * 0.28);
    return (feld.center + weg, massstab);
  }

  Offset _bild(Offset p) => _himmel.center + (p - _blick!.$1) * _blick!.$2;

  int? _nah(Offset o, {double radius = 30}) {
    int? wer;
    var am = radius;
    for (final (i, s) in _spiel.sterne.indexed) {
      final d = (_bild(s.$1) - o).distance;
      if (d < am) {
        am = d;
        wer = i;
      }
    }
    return wer;
  }

  @override
  bool takt(double dt) {
    _zeit += dt;
    if (_blick != null) {
      final z = _ziel(), k = ruhig ? 1.0 : 1 - math.exp(-dt * 3.2);
      _blick = (Offset.lerp(_blick!.$1, z.$1, k)!, _blick!.$2 + (z.$2 - _blick!.$2) * k);
    }
    if (_falsch case (final a, final b, final t)) _falsch = t + dt > 0.9 ? null : (a, b, t + dt);
    if (_fest > 0) _fest += dt;
    if (_finger != null && _von != null && _ueber != null) {
      _weile += dt;
      // Wer lange über einem falschen Stern bleibt, hat ihn gemeint.
      if (_weile > 0.8) _verbinde(_ueber!);
    }
    // Der Himmel steht nie ganz still.
    return !ruhig || _finger != null || _falsch != null;
  }

  // --- Verbinden -------------------------------------------------------------------

  /// Jede Linie ist ein Ton. Wer die Bilder zeichnet, spielt die Melodie vom See
  /// (`windstille`), ohne dass es jemand sagt.
  static const _melodie = [71, 76, 74, 71, 72, 71, 69, 69, 71, 76, 74, 79, 78, 76, 74, 71, 72, 69, 71, 67, 69, 71, 76, 74, 74, 76, 74, 72, 72, 71, 74, 79, 83, 81, 79, 76, 72, 71, 74, 69, 71, 67];
  int _note = 0;

  void _verbinde(int b) {
    final a = _von;
    if (a == null || a == b) return;
    switch (_spiel.verbinde(a, b)) {
      case SternZug.schon:
        _von = b;
      case SternZug.neu:
        _von = b;
        _tippLinie = -1;
        Klang.instanz.taste(_melodie[_note++ % _melodie.length], art: 'spieluhr', laut: 0.8);
        Haptics.light();
        melde(null);
        if (_spiel.ganz) _bildFertig();
        merke();
      case SternZug.falsch:
        fehler++;
        _falsch = (a, b, 0);
        _von = _finger = null;
        Klang.instanz.spiele('pech', laut: 0.3);
        melde(L.of(context).handgriff_sterne_falsch);
    }
    _ueber = null;
    _weile = 0;
    lebe();
  }

  void _bildFertig() {
    final s = _spiel.jetzt!;
    _raeumeAuf();
    _weiter(s.text);
  }

  void _weiter(String text) {
    _spiel.weiter();
    _raeumeAuf();
    merke();
    Haptics.medium();
    if (_spiel.fertig) return pruefe();
    Klang.instanz.spiele('zettel', laut: 0.5);
    if (text.isNotEmpty) melde(text, sekunden: 11);
    lebe();
  }

  void _runter(Offset o) {
    if (ende || _blick == null) return;
    final s = _spiel.jetzt;
    if (s == null) return;
    if (s.richtung.isNotEmpty) return _waehle(_winkel(o));
    if (s.pol) {
      final polar = (_bild(_spiel.polarstern) - o).distance < 26;
      if (polar) return _poltreffer();
      _amZug = true;
      _finger = o;
      return _zieh(o);
    }
    final n = _nah(o);
    if (n == null) return;
    if (_von != null && _finger == null && _von != n) return _verbinde(n);
    _von = n;
    _finger = o;
    Klang.instanz.spiele('stift', laut: 0.35);
    lebe();
  }

  void _zieh(Offset o) {
    if (ende || _finger == null || _blick == null) return;
    _finger = o;
    if (_amZug) {
      final (a, b) = _spiel.zeiger;
      final p = _blick!.$1 + (o - _himmel.center) / _blick!.$2, r = b - a;
      final m = ((p - b).dx * r.dx + (p - b).dy * r.dy) / r.distanceSquared, vor = _mal.floor();
      _mal = m.clamp(0.0, 8.0);
      if (_mal.floor() != vor) {
        Haptics.selection();
        Klang.instanz.spiele('rasten', laut: 0.4);
      }
      return lebe();
    }
    final n = _nah(o, radius: 24);
    if (n != _ueber) _weile = 0;
    _ueber = n == _von ? null : n;
    // Stimmt die Linie, springt sie von selbst ein, und es geht gleich weiter.
    if (_ueber != null && _spiel.welche(_von!, _ueber!) >= 0) _verbinde(_ueber!);
    lebe();
  }

  void _hoch() {
    if (_finger == null) return;
    if (_amZug) {
      _amZug = false;
      _finger = null;
      return _polPruefen();
    }
    final n = _ueber;
    _finger = null;
    if (n != null) {
      _verbinde(n);
    } else if (_spiel.gezogen.isNotEmpty) {
      _von = null;
    }
    lebe();
  }

  void _polPruefen() {
    if (_mal < 0.6) {
      _mal = 1;
      return lebe();
    }
    if (_spiel.polGetroffen(_mal)) return _poltreffer();
    fehler++;
    final l = L.of(context);
    Klang.instanz.spiele('pech', laut: 0.3);
    melde(_mal < _spiel.bisPolar ? l.handgriff_sterne_pol_kurz : l.handgriff_sterne_pol_weit);
    lebe();
  }

  void _poltreffer() {
    _mal = _spiel.bisPolar;
    _finger = null;
    Klang.instanz.spiele('taste_spieluhr_75', laut: 0.8);
    _weiter(_spiel.jetzt!.text);
  }

  // --- Richtung --------------------------------------------------------------------

  double get _ring => _himmel.shortestSide * 0.43;
  Offset _knopf(int i) => _himmel.center + Offset.fromDirection(i * 2 * math.pi / SterneSpiel.winkel - math.pi / 2, _ring);

  int? _winkel(Offset o) {
    for (var i = 0; i < SterneSpiel.winkel; i++) {
      if ((_knopf(i) - o).distance < 34) return i;
    }
    return null;
  }

  void _waehle(int? i) {
    if (i == null || ende || _verworfen.contains(i)) return;
    final s = _spiel.jetzt!;
    if (i == _spiel.gesucht) {
      _feld = i;
      _fest = 0.01;
      return _weiter(s.text);
    }
    fehler++;
    stoss = 0;
    _verworfen.add(i);
    Klang.instanz.spiele('ruettel', laut: 0.4);
    melde(s.warum.isEmpty ? L.of(context).handgriff_sterne_richtung_falsch : s.warum, sekunden: 9);
    lebe();
  }

  // --- Hilfe und Tasten -------------------------------------------------------------

  @override
  String? hilf(L l) {
    final s = _spiel.jetzt;
    if (s == null) return null;
    String sonst(String t) => s.text.isEmpty ? t : s.text;
    if (s.pol) {
      if (_mal == 5) {
        _poltreffer();
        return sonst(l.handgriff_sterne_tipp_pol);
      }
      setState(() => _mal = 5);
      return l.handgriff_sterne_tipp_pol;
    }
    if (s.richtung.isNotEmpty) {
      final frei = [for (var i = 0; i < SterneSpiel.winkel; i++) if (i != _spiel.gesucht && !_verworfen.contains(i)) i];
      if (frei.length < 2) {
        _waehle(_spiel.gesucht);
        return sonst(l.handgriff_sterne_tipp_richtung);
      }
      setState(() => _verworfen.addAll(frei.take(3)));
      return l.handgriff_sterne_tipp_richtung;
    }
    final offen = [for (var i = 0; i < _spiel.bild!.linien.length; i++) if (!_spiel.gezogen.contains(i)) i];
    if (offen.isEmpty) return null;
    if (_tippLinie >= 0 && offen.contains(_tippLinie)) {
      // Beim zweiten Mal ist die Linie da.
      _spiel.gezogen.add(_tippLinie);
      _tippLinie = -1;
      if (!_spiel.ganz) return l.handgriff_sterne_tipp_linie;
      _bildFertig();
      return sonst(l.handgriff_sterne_tipp_linie);
    }
    setState(() => _tippLinie = offen.first);
    return l.handgriff_sterne_tipp_paar;
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey, s = _spiel.jetzt;
    if (s == null || _blick == null) return false;
    final pfeil = handgriffPfeile.contains(k), druck = handgriffDruck.contains(k);
    if (!pfeil && !druck) return false;
    if (e is KeyUpEvent) return true;
    final d = switch (k) { LogicalKeyboardKey.arrowLeft => const Offset(-1, 0), LogicalKeyboardKey.arrowRight => const Offset(1, 0), LogicalKeyboardKey.arrowUp => const Offset(0, -1), _ => const Offset(0, 1) };
    if (s.richtung.isNotEmpty) {
      if (druck) {
        if (e is KeyDownEvent && _feld >= 0) _waehle(_feld);
      } else {
        setState(() => _feld = (_feld < 0 ? 0 : _feld + (d.dx + d.dy).round()) % SterneSpiel.winkel);
      }
      return true;
    }
    if (s.pol) {
      if (druck) {
        if (e is KeyDownEvent) _polPruefen();
      } else {
        final (a, b) = _spiel.zeiger;
        final r = b - a;
        setState(() => _mal = (_mal + (r.dx * d.dx + r.dy * d.dy > 0 ? 0.5 : -0.5)).clamp(1, 8));
      }
      return true;
    }
    if (druck) {
      if (e is! KeyDownEvent || _feld < 0) return true;
      if (_von == null) {
        setState(() => _von = _feld);
      } else if (_von == _feld) {
        setState(() => _von = null);
      } else {
        _verbinde(_feld);
      }
      return true;
    }
    final von = _feld < 0 ? _himmel.center : _bild(_spiel.sterne[_feld].$1);
    int? beste;
    var wert = double.infinity;
    for (final (i, st) in _spiel.sterne.indexed) {
      final p = _bild(st.$1), v = p - von, vor = v.dx * d.dx + v.dy * d.dy, quer = (v.dx * d.dy - v.dy * d.dx).abs();
      if (i == _feld || !_himmel.deflate(8).contains(p) || vor < 4 || quer > vor * 1.6) continue;
      if (vor + quer * 1.8 < wert) {
        wert = vor + quer * 1.8;
        beste = i;
      }
    }
    if (beste != null) setState(() => _feld = beste!);
    return true;
  }

  // --- Aufbau ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = _spiel.jetzt;
    _band ??= _milchstrasse(_spiel);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: _spiel.schritte.length < 2 ? null : l.handgriff_sterne_stand(math.min(_spiel.schritt + 1, _spiel.schritte.length), _spiel.schritte.length),
      onZurueck: onZurueck,
      onTipp: ende || s == null ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      meldung: meldung ??
          (s == null
              ? null
              : s.pol
                  ? l.handgriff_sterne_hilfe_pol
                  : s.richtung.isNotEmpty
                      ? l.handgriff_sterne_hilfe_richtung(s.richtung)
                      : l.handgriff_sterne_hilfe_bild(s.name)),
      szene: LayoutBuilder(
        builder: (context, box) {
          final g = box.biggest, polster = MediaQuery.paddingOf(context);
          final frei = Rect.fromLTRB(12, polster.top + HandgriffRahmen.oben, g.width - 12, math.max(polster.top + HandgriffRahmen.oben + 260, g.height - polster.bottom - HandgriffRahmen.unten - 44));
          final breit = frei.width > frei.height * 1.15;
          final seite = breit ? math.min(frei.width * 0.26, frei.height * 0.62) : math.min(frei.width * 0.52, frei.height * 0.27);
          _karte = breit ? Rect.fromLTWH(frei.left + 8, frei.bottom - seite * 1.18, seite, seite * 1.18) : Rect.fromLTWH(frei.left + 4, frei.bottom - seite, seite * 1.12, seite);
          _himmel = breit ? Rect.fromLTRB(_karte.right + 18, frei.top, frei.right, frei.bottom) : Rect.fromLTRB(frei.left, frei.top, frei.right, _karte.top - 8);
          _blick ??= _ziel();
          return Semantics(
            container: true,
            label: s?.bild.isNotEmpty ?? false ? l.handgriff_sterne_ansage(_spiel.gezogen.length, _spiel.bild!.linien.length) : szene.text('titel'),
            child: GestureDetector(
              key: const Key('sternenhimmel'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onPanDown: (d) => _runter(d.localPosition),
              onPanUpdate: (d) => _zieh(d.localPosition),
              onPanEnd: (_) => _hoch(),
              onPanCancel: _hoch,
              child: CustomPaint(
                size: g,
                painter: _HimmelMaler(this, l),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Helles Band durch Schwan, Kepheus, Kassiopeia und Perseus, einmal gerastert.
  static const _bandweit = 250.0;
  static ui.Image _milchstrasse(SterneSpiel sp) {
    const k = 2.4;
    final weg = [for (final (h, g) in const [(17.5, -34.0), (18.0, -14.0), (18.6, 5.0), (19.2, 18.0), (19.8, 30.0), (20.5, 42.0), (21.5, 53.0), (22.8, 60.0), (0.4, 62.0), (1.9, 60.0), (3.2, 53.0), (4.3, 44.0), (5.2, 34.0), (6.0, 20.0), (6.8, 2.0), (7.4, -16.0)]) sp.stelle(h, g)];
    return rastere(const Size(_bandweit * k, _bandweit * k), (c) {
      c
        ..scale(k)
        ..translate(_bandweit / 2, _bandweit / 2);
      final z = math.Random(7);
      // Weich gemacht, damit beim Vergrößern kein Raster zu sehen ist.
      c.saveLayer(null, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 1, sigmaY: 1, tileMode: TileMode.decal));
      for (var i = 0; i < weg.length - 1; i++) {
        for (var n = 0; n < 26; n++) {
          final p = Offset.lerp(weg[i], weg[i + 1], z.nextDouble())! + Offset.fromDirection(z.nextDouble() * 6.3, z.nextDouble() * z.nextDouble() * 11);
          final r = 3.0 + z.nextDouble() * 7;
          final f = z.nextDouble() < 0.3 ? const Color(0xFFE8C9B0) : const Color(0xFFB8C4EE);
          c.drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p, r, [f.withValues(alpha: 0.075), f.withValues(alpha: 0)]));
        }
        // Dunkler Staub teilt das Band.
        for (var n = 0; n < 7; n++) {
          final p = Offset.lerp(weg[i], weg[i + 1], z.nextDouble())! + Offset.fromDirection(z.nextDouble() * 6.3, z.nextDouble() * 3), r = 1.5 + z.nextDouble() * 3.4;
          c.drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p, r, const [Color(0x26060A18), Color(0x00060A18)]));
        }
      }
      // Zum Rand hin läuft es aus.
      c
        ..drawPaint(Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.radial(Offset.zero, _bandweit / 2, const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], const [0, 0.7, 1]))
        ..restore();
    });
  }
}

class _HimmelMaler extends CustomPainter {
  _HimmelMaler(this.z, this.l);

  final _SterneState z;
  final L l;

  static const _gold = Color(0xFFFFD58A), _papier = Color(0xFFF1E7CF), _tinte = Color(0xFF2B2A33);

  /// Schwache Sterne, damit der Himmel voll ist: Ort in Grad, Größe.
  static final List<(Offset, double)> _staub = () {
    final r = math.Random(3);
    return [for (var i = 0; i < 4200; i++) (Offset.fromDirection(r.nextDouble() * 6.2832, 170 * math.sqrt(r.nextDouble())), r.nextDouble())];
  }();

  @override
  void paint(Canvas c, Size g) {
    final b = z._blick!, sp = z._spiel, s = sp.jetzt, m = z._himmel.center;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(m, g.longestSide * 0.75, const [Color(0xFF16204A), Color(0xFF0B1130), Color(0xFF05070F)], const [0, 0.55, 1]));
    // Milchstraße.
    if (z._band case final band?) {
      const w = _SterneState._bandweit;
      c.drawImageRect(band, Offset.zero & Size(band.width.toDouble(), band.height.toDouble()), Rect.fromCenter(center: z._bild(Offset.zero), width: w * b.$2, height: w * b.$2), Paint()..filterQuality = FilterQuality.medium);
    }
    _punkte(c, g, b);
    // Wer gerade nicht gesucht wird, ist auch ein Stern.
    final figur = s?.bild.isNotEmpty ?? false ? {for (var i = 0; i < sp.bild!.sterne.length; i++) sp.stern(s!.bild, i)} : const <int>{};
    if (figur.isNotEmpty) _linien(c, figur);
    if (s?.pol ?? false) _verlaengerung(c);
    for (final (i, (p, hell)) in sp.sterne.indexed) {
      final o = z._bild(p);
      if (o.dx < -20 || o.dy < -20 || o.dx > g.width + 20 || o.dy > g.height + 20) continue;
      _stern(c, o, hell, i);
    }
    if (s != null && s.richtung.isNotEmpty) _kompass(c);
    _schnuppe(c, g);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(m, g.longestSide * 0.8, const [Color(0x00000000), Color(0x00000000), Color(0xB3020308)], const [0, 0.5, 1]));
    if (s != null) _kartenblatt(c, s);
  }

  void _punkte(Canvas c, Size g, _Blick b) {
    final je = [<double>[], <double>[], <double>[]];
    for (final (p, gr) in _staub) {
      final o = z._bild(p);
      if (o.dx < 0 || o.dy < 0 || o.dx > g.width || o.dy > g.height) continue;
      je[gr > 0.93 ? 2 : (gr > 0.6 ? 1 : 0)]
        ..add(o.dx)
        ..add(o.dy);
    }
    for (final (i, l) in je.indexed) {
      c.drawRawPoints(ui.PointMode.points, Float32List.fromList(l), Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = const [1.1, 1.7, 2.3][i]
        ..color = const [Color(0x55BFCBEF), Color(0x88D6DDF6), Color(0xAAF2EFE6)][i]);
    }
  }

  void _stern(Canvas c, Offset o, double hell, int i) {
    // Größenklasse: je kleiner die Zahl, desto heller.
    // Je weiter man zurücktritt, desto kleiner werden sie.
    final r = ((4.9 - hell) * 0.98 + 0.5) * (z._blick!.$2 / 6).clamp(0.55, 1.12), t = z.ruhig ? 0.0 : math.sin(z._zeit * (1.6 + i % 5 * 0.4) + i * 2.1);
    final f = const [Color(0xFFFFFFFF), Color(0xFFCFDcFF), Color(0xFFFFEBCB)][i % 3];
    c
      ..drawCircle(o, r * 3.4, Paint()..shader = ui.Gradient.radial(o, r * 3.4, [f.withValues(alpha: 0.32 + 0.07 * t), f.withValues(alpha: 0)]))
      ..drawCircle(o, r * (0.62 + 0.05 * t), Paint()..color = f);
    if (hell < 2.4) {
      final p = Paint()..color = f.withValues(alpha: 0.42 + 0.14 * t)..strokeWidth = 0.9;
      c
        ..drawLine(o.translate(-r * 2.6, 0), o.translate(r * 2.6, 0), p)
        ..drawLine(o.translate(0, -r * 2.6), o.translate(0, r * 2.6), p);
    }
    final ring = i == z._von || i == z._ueber ? _gold : (i == z._feld && (z._spiel.jetzt?.bild.isNotEmpty ?? false) ? _papier : null);
    if (ring != null) c.drawCircle(o, 15, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = ring);
    if (z._tippLinie >= 0) {
      final v = z._spiel.bild?.linien[z._tippLinie], e = z._spiel.stern(z._spiel.jetzt!.bild, 0);
      if (v != null && (v.$1 + e == i || v.$2 + e == i)) c.drawCircle(o, 17 + 2 * t, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _gold.withValues(alpha: 0.75 + 0.2 * t));
    }
  }

  void _strich(Canvas c, Offset a, Offset b, Color f, double dick) {
    final v = b - a;
    if (v.distance < 24) return;
    // Die Linie lässt um jeden Stern etwas Luft.
    final e = v / v.distance * 10;
    c
      ..drawLine(a + e, b - e, Paint()..color = f.withValues(alpha: f.a * 0.25)..strokeWidth = dick * 3.6..strokeCap = StrokeCap.round)
      ..drawLine(a + e, b - e, Paint()..color = f..strokeWidth = dick..strokeCap = StrokeCap.round);
  }

  void _linien(Canvas c, Set<int> figur) {
    final sp = z._spiel, n = sp.jetzt!.bild, v = sp.bild!;
    for (final i in sp.gezogen) {
      final (a, b) = v.linien[i];
      _strich(c, z._bild(sp.sterne[sp.stern(n, a)].$1), z._bild(sp.sterne[sp.stern(n, b)].$1), _gold, 1.8);
    }
    if (z._falsch case (final a, final b, final t)) {
      _strich(c, z._bild(sp.sterne[a].$1), z._bild(sp.sterne[b].$1), const Color(0xFFE08A7A).withValues(alpha: (1 - t / 0.9).clamp(0, 1)), 1.8);
    }
    if (z._von != null && z._finger != null) {
      _strich(c, z._bild(sp.sterne[z._von!].$1), z._ueber != null ? z._bild(sp.sterne[z._ueber!].$1) : z._finger! + (z._finger! - z._bild(sp.sterne[z._von!].$1)) * 0.02, _gold.withValues(alpha: 0.7), 1.5);
    }
  }

  /// Die Zeigersterne, und davon aus ein Strich mit einer Kerbe je Sternabstand.
  void _verlaengerung(Canvas c) {
    final sp = z._spiel;
    final (a, b) = sp.zeiger;
    _strich(c, z._bild(a), z._bild(b), _gold, 2);
    final e = z._bild(sp.verlaengert(z._mal)), von = z._bild(b), v = e - von;
    if (v.distance < 2) return;
    final r = v / v.distance, quer = Offset(-r.dy, r.dx) * 7;
    for (var d = 12.0; d < v.distance - 4; d += 9) {
      c.drawLine(von + r * d, von + r * math.min(d + 5, v.distance), Paint()..color = _gold.withValues(alpha: 0.8)..strokeWidth = 1.6);
    }
    for (var i = 1; i <= z._mal + 0.02; i++) {
      final p = z._bild(sp.verlaengert(i.toDouble()));
      c.drawLine(p - quer, p + quer, Paint()..color = _gold..strokeWidth = 2);
      if (z._mal - i > 0.3) _text(c, '$i', p + quer * 2.2, 13, _gold);
    }
    c
      ..drawCircle(e, 13, Paint()..color = const Color(0x33FFD58A))
      ..drawCircle(e, 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = _gold);
  }

  void _text(Canvas c, String t, Offset m, double gross, Color f, {bool dick = true}) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: gross, height: 1.05, fontWeight: dick ? FontWeight.w800 : FontWeight.w600, color: f)), textDirection: TextDirection.ltr, textAlign: TextAlign.center)..layout(maxWidth: 190);
    p.paint(c, m - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  /// Das Schiff von unten gesehen, ringsum acht Richtungen.
  void _kompass(Canvas c) {
    final m = z._himmel.center, r = z._ring, h = r * 0.34;
    final rumpf = Path()
      ..moveTo(m.dx, m.dy - h)
      ..cubicTo(m.dx + h * 0.42, m.dy - h * 0.5, m.dx + h * 0.36, m.dy + h * 0.6, m.dx + h * 0.24, m.dy + h)
      ..lineTo(m.dx - h * 0.24, m.dy + h)
      ..cubicTo(m.dx - h * 0.36, m.dy + h * 0.6, m.dx - h * 0.42, m.dy - h * 0.5, m.dx, m.dy - h)
      ..close();
    c
      ..drawPath(rumpf, Paint()..color = const Color(0x55F1E7CF))
      ..drawPath(rumpf, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xCCF1E7CF))
      ..drawCircle(m, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0x88F1E7CF));
    // Polarstern: ein Strich vom Schiff zu ihm hin.
    final pol = z._bild(z._spiel.polarstern), v = pol - m;
    for (var d = h * 1.25; d < v.distance - 12; d += 9) {
      c.drawLine(m + v / v.distance * d, m + v / v.distance * (d + 5), Paint()..color = _gold.withValues(alpha: 0.7)..strokeWidth = 1.5);
    }
    c.drawCircle(pol, 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = _gold);
    for (var i = 0; i < SterneSpiel.winkel; i++) {
      final o = z._knopf(i), weg = z._verworfen.contains(i), an = i == z._feld;
      c
        ..drawCircle(o, 17, Paint()..color = weg ? const Color(0x55121A33) : const Color(0xDD1B2650))
        ..drawCircle(o, 17, Paint()..style = PaintingStyle.stroke..strokeWidth = an ? 3 : 1.6..color = weg ? const Color(0x55F1E7CF) : (an ? _gold : _papier));
      if (weg) {
        c
          ..drawLine(o.translate(-6, -6), o.translate(6, 6), Paint()..color = const Color(0x99F1E7CF)..strokeWidth = 1.6)
          ..drawLine(o.translate(6, -6), o.translate(-6, 6), Paint()..color = const Color(0x99F1E7CF)..strokeWidth = 1.6);
        continue;
      }
      // Pfeil nach außen.
      final a = Offset.fromDirection((o - m).direction), q = Offset(-a.dy, a.dx);
      c.drawPath(Path()..addPolygon([o + a * 8, o - a * 5 + q * 6, o - a * 5 - q * 6], true), Paint()..color = an ? _gold : _papier);
    }
    // Wer auf dem Rücken liegt, hat Backbord rechts.
    for (final (i, t) in [(0, l.handgriff_sterne_bug), (2, l.handgriff_sterne_backbord), (4, l.handgriff_sterne_heck), (6, l.handgriff_sterne_steuerbord)]) {
      final o = z._knopf(i);
      _text(c, t, o + switch (i) { 0 => const Offset(0, 28), 4 => const Offset(0, -28), _ => const Offset(0, 28) }, 12.5, _papier);
    }
  }

  void _schnuppe(Canvas c, Size g) {
    if (z.ruhig) return;
    final wild = z.ende, alle = wild ? 0.55 : 6.0, n = (z._zeit / alle).floor(), t = (z._zeit - n * alle) / (wild ? 0.5 : 0.7);
    if (t > 1.5) return;
    final r = math.Random(n * 7 + 3), a = Offset(g.width * (0.1 + 0.8 * r.nextDouble()), z._himmel.top + z._himmel.height * 0.6 * r.nextDouble());
    final v = Offset.fromDirection(0.5 + r.nextDouble() * 1.4, g.shortestSide * (0.25 + 0.2 * r.nextDouble()));
    final kopf = a + v * math.min(1.0, t), ende = a + v * math.max(0.0, t - 0.4), kraft = (1.5 - t).clamp(0.0, 1.0);
    c.drawLine(ende, kopf, Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(ende, kopf.translate(0.01, 0.01), [const Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, kraft)]));
  }

  /// Das Blatt aus dem Sternenbuch: das gesuchte Bild, so wie es dort steht.
  void _kartenblatt(Canvas c, SternSchritt s) {
    final k = z._karte, sp = z._spiel;
    c
      ..save()
      ..translate(k.center.dx, k.center.dy)
      ..rotate(-0.03)
      ..translate(-k.center.dx, -k.center.dy);
    c
      ..drawRect(k.shift(const Offset(2, 5)), Paint()..color = const Color(0x99000008)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawRect(k, Paint()..shader = ui.Gradient.linear(k.topLeft, k.bottomRight, const [Color(0xFFF7EFDC), Color(0xFFE3D6B8)]))
      ..drawRect(k.deflate(5), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x553A3040));
    final unten = k.height * 0.17, feld = Rect.fromLTRB(k.left + 16, k.top + 16, k.right - 16, k.bottom - unten - 6);
    // Für den Polarstern zeigt das Blatt den Wagen und den Pfeil, für die Richtung die Windrose.
    final n = s.pol ? 'wagen' : s.bild;
    if (n.isEmpty) {
      _windrose(c, feld);
    } else {
      final v = SterneSpiel.bilder[n]!, punkte = SterneSpiel.aufKarte(n);
      if (s.pol) punkte.add(punkte[0] + (punkte[0] - punkte[1]) * 5);
      var rand = Rect.fromPoints(punkte.first, punkte.first);
      for (final p in punkte) {
        rand = rand.expandToInclude(Rect.fromPoints(p, p));
      }
      final m = math.min(feld.width / math.max(rand.width, 1), feld.height / math.max(rand.height, 1));
      Offset o(int i) => feld.center + (punkte[i] - rand.center) * m;
      for (final (i, (a, b)) in v.linien.indexed) {
        final da = !s.pol && sp.gezogen.contains(i);
        c.drawLine(o(a), o(b), Paint()..color = da ? const Color(0xFFB07A1E) : const Color(0x992B2A33)..strokeWidth = da ? 2.6 : 1.3);
      }
      if (s.pol) {
        final a = o(0), e = o(punkte.length - 1), r = (e - a) / (e - a).distance;
        for (var d = 6.0; d < (e - a).distance - 6; d += 7) {
          c.drawLine(a + r * d, a + r * (d + 4), Paint()..color = const Color(0xFF9A2E2A)..strokeWidth = 1.4);
        }
        c.drawCircle(e, 5.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFF9A2E2A));
      }
      for (var i = 0; i < punkte.length; i++) {
        c.drawCircle(o(i), i < v.sterne.length ? (4.4 - v.sterne[i].$3) * 0.9 + 1.4 : 3, Paint()..color = _tinte);
      }
    }
    final name = s.name;
    if (name.isNotEmpty) {
      final p = TextPainter(text: TextSpan(text: name, style: MDruckSchrift.text.copyWith(fontSize: math.min(15, k.width * 0.085), height: 1, color: _tinte)), textDirection: TextDirection.ltr, textAlign: TextAlign.center, maxLines: 1, ellipsis: '…')..layout(maxWidth: k.width - 20);
      p.paint(c, Offset(k.center.dx - p.width / 2, k.bottom - unten / 2 - p.height / 2 - 4));
      p.dispose();
    }
    c.restore();
  }

  void _windrose(Canvas c, Rect f) {
    final m = f.center, r = f.shortestSide * 0.36;
    for (var i = 0; i < 8; i++) {
      final a = Offset.fromDirection(i * math.pi / 4 - math.pi / 2), q = Offset(-a.dy, a.dx), l = i.isEven ? r : r * 0.62;
      c
        ..drawPath(Path()..addPolygon([m, m + a * l * 0.28 + q * l * 0.14, m + a * l], true), Paint()..color = i == 0 ? const Color(0xFF9A2E2A) : _tinte)
        ..drawPath(Path()..addPolygon([m, m + a * l * 0.28 - q * l * 0.14, m + a * l], true), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = _tinte);
    }
    // Himmelskarten sind seitenverkehrt: Osten steht links.
    for (final (i, t) in [(0, l.handgriff_sterne_nord), (6, l.handgriff_sterne_ost), (4, l.handgriff_sterne_sued), (2, l.handgriff_sterne_west)]) {
      _text(c, t, m + Offset.fromDirection(i * math.pi / 4 - math.pi / 2, r + 11), 14, i == 0 ? const Color(0xFF9A2E2A) : _tinte);
    }
  }

  @override
  bool shouldRepaint(_HimmelMaler alt) => true;
}
