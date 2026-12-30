import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'handgriff.dart';
import 'magnet_spiel.dart';
import 'magnet_ufer.dart';
import 'rahmen.dart';

/// Mit einem Magneten im trüben Wasser angeln ([MagnetSpiel]). Der Magnet folgt
/// dem Finger, seine Lampe zeigt nur, was nah ist, und wer zu schnell zieht,
/// verliert den Fund wieder.
class Magnet extends StatefulWidget {
  const Magnet({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Magnet> createState() => _MagnetState();
}

class _MagnetState extends AufgabeZustand<Magnet> {
  late final MagnetSpiel _spiel = MagnetSpiel(widget.szene)..uebernimm(widget.vorher);

  /// Am Kanal in der Altstadt sieht es anders aus als auf dem See bei Nacht.
  late final Ufer _ufer = Ufer(widget.szene['kanal'] as Map?);
  ui.Image? _grund;
  Size _grundMass = Size.zero;
  Rect _wasser = Rect.zero;
  double _dichte = 1;

  double _zeit = 0;
  Offset? _finger;
  final Set<LogicalKeyboardKey> _tasten = {};

  /// Ringe an der Oberfläche: Ort (Hundertstel) und Alter.
  final List<(double, double)> _ringe = [];

  /// Fund, der gerade herausgehoben wird, und seit wann.
  (int, double)? _gehoben;

  /// Fund, auf den der Tipp zeigt.
  int? _tippFund;
  double _tippZeit = 0, _knarrt = 0;
  bool _getaucht = false;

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
  bool get beschaeftigt => _finger != null || _spiel.haengt != null;
  @override
  bool get richtig => _spiel.fertig;
  @override
  String anleitung(L l) => l.handgriff_magnet_hilfe;
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _grund?.dispose();
    super.dispose();
  }

  double get _form => _wasser.isEmpty ? 1 : _wasser.width / _wasser.height;
  Offset _bild(Offset p) => Offset(_wasser.left + p.dx / 100 * _wasser.width, _wasser.top + p.dy / 100 * _wasser.height);
  Offset _ort(Offset o) => Offset(((o.dx - _wasser.left) / _wasser.width * 100).clamp(2, 98), ((o.dy - _wasser.top) / _wasser.height * 100).clamp(2, MagnetSpiel.boden));

  @override
  bool takt(double dt) {
    _zeit += dt;
    for (var i = _ringe.length - 1; i >= 0; i--) {
      final (x, t) = _ringe[i];
      t + dt > 1.6 ? _ringe.removeAt(i) : _ringe[i] = (x, t + dt);
    }
    if (_tippZeit > 0) _tippZeit -= dt;
    if (_gehoben case (final i, final t)) _gehoben = t + dt > 1.1 ? null : (i, t + dt);
    if (_wasser.isEmpty || ende) return !ruhig || _ringe.isNotEmpty || _gehoben != null;
    if (_tasten.isNotEmpty) {
      // Mit Tasten geht es immer im gleichen, ruhigen Tempo.
      final h = _spiel.haengt, hoch = h == null ? 62.0 : MagnetSpiel.hoechstens(_spiel.funde[h].schwer) * 0.72;
      var v = Offset.zero;
      if (_tasten.contains(LogicalKeyboardKey.arrowLeft)) v += const Offset(-46, 0);
      if (_tasten.contains(LogicalKeyboardKey.arrowRight)) v += const Offset(46, 0);
      if (_tasten.contains(LogicalKeyboardKey.arrowUp)) v += Offset(0, -hoch);
      if (_tasten.contains(LogicalKeyboardKey.arrowDown)) v += const Offset(0, 62);
      final z = _spiel.ziel + v * dt;
      _spiel.ziel = Offset(z.dx.clamp(2, 98), z.dy.clamp(2, MagnetSpiel.boden));
    }
    final was = _spiel.schritt(dt, form: _form, pendeln: !ruhig);
    if (was != null) _geschehen(was);
    final taucht = _spiel.magnet.dy > 4;
    if (taucht != _getaucht) {
      _getaucht = taucht;
      _ringe.add((_spiel.magnet.dx, 0));
    }
    if (_spiel.zug > 0.72 && _zeit - _knarrt > 0.5) {
      _knarrt = _zeit;
      Haptics.selection();
      Klang.instanz.spiele('rasten', laut: 0.35, tonhoehe: 0.8);
    }
    return !ruhig || (_spiel.ziel - _spiel.magnet).distance > 0.05 || _spiel.orteBewegt || _tasten.isNotEmpty || _ringe.isNotEmpty || _gehoben != null || _tippZeit > 0;
  }

  void _geschehen(MagnetEreignis was) {
    final l = L.of(context);
    switch (was) {
      case MagnetEreignis.haftet:
        Haptics.medium();
        Klang.instanz.spiele('riegel', laut: 0.3, tonhoehe: 1.25);
        Klang.instanz.einmal('szene_magnetklack', laut: 0.9);
        _tippFund = null;
        melde(l.handgriff_magnet_hilfe_hoch, sekunden: 5);
      case MagnetEreignis.faellt:
        fehler++;
        Haptics.heavy();
        Klang.instanz.spiele('stiftfall', laut: 0.7);
        melde(l.handgriff_magnet_ab);
      case MagnetEreignis.oben:
        _oben(_spiel.geangelt.last);
    }
  }

  void _oben(int i) {
    final f = _spiel.funde[i];
    _gehoben = (i, 0);
    _ringe.add((_spiel.magnet.dx, 0));
    Haptics.medium();
    Klang.instanz.einmal('szene_ausdemwasser', laut: 0.9);
    Klang.instanz.spiele('stiftsitz', laut: 0.6);
    _finger = null;
    _tasten.clear();
    merke();
    if (_spiel.fertig) return pruefe();
    if (f.text.isNotEmpty) melde(f.text, sekunden: 10);
  }

  void _fuehre(Offset o) {
    if (ende || _wasser.isEmpty) return;
    _finger = o;
    _spiel.ziel = _ort(o);
    lebe();
  }

  @override
  String? hilf(L l) {
    final h = _spiel.haengt;
    if (h != null) {
      _spiel.hebe(h);
      _oben(h);
      final t = _spiel.funde[h].text;
      return t.isEmpty ? l.handgriff_magnet_tipp_langsam : t;
    }
    final i = _spiel.naechster;
    if (i == null) return null;
    if (_tippFund == i) {
      // Beim zweiten Mal führt der Tipp den Magneten selbst hin.
      _spiel.ziel = _spiel.orte[i];
      return l.handgriff_magnet_tipp_langsam;
    }
    _tippFund = i;
    _tippZeit = 9;
    return l.handgriff_magnet_tipp_wo;
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey;
    if (!handgriffPfeile.contains(k)) return false;
    if (e is KeyUpEvent) {
      _tasten.remove(k);
      if (_tasten.isEmpty) _spiel.ziel = _spiel.magnet;
    } else {
      _tasten.add(k);
      lebe();
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), m = _spiel.magnet, h = _spiel.haengt;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: _spiel.noetig < 2 ? null : l.handgriff_magnet_stand(_spiel.davonOben, _spiel.noetig),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: [HandgriffTaste(l.handgriff_tasten_bewegen('').trim())],
      meldung: meldung ?? (ende ? null : (h == null ? l.handgriff_magnet_hilfe_suchen : l.handgriff_magnet_hilfe_hoch)),
      szene: LayoutBuilder(
        builder: (context, box) {
          final g = box.biggest, polster = MediaQuery.paddingOf(context);
          final oben = polster.top + HandgriffRahmen.oben, unten = math.max(oben + 260, g.height - polster.bottom - HandgriffRahmen.unten - 38);
          final breit = math.min(g.width - 24, (unten - oben) * 1.7);
          _wasser = Rect.fromLTRB((g.width - breit) / 2, oben + 74, (g.width + breit) / 2, unten - 6);
          final dichte = math.min(2.0, MediaQuery.devicePixelRatioOf(context));
          if (_grund == null || _grundMass != g || _dichte != dichte) {
            _grund?.dispose();
            _grundMass = g;
            _dichte = dichte;
            _grund = _maleGrund(g, dichte);
          }
          return Semantics(
            container: true,
            label: l.handgriff_magnet_ansage(h != null ? 'ja' : 'nein', m.dx < 34 ? 'links' : (m.dx > 66 ? 'rechts' : 'mitte'), m.dy < 20 ? 'oben' : (m.dy < 75 ? 'mitte' : 'unten')),
            child: GestureDetector(
              key: const Key('see'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onPanDown: (d) => _fuehre(d.localPosition),
              onPanUpdate: (d) => _fuehre(d.localPosition),
              onPanEnd: (_) => _finger = null,
              onPanCancel: () => _finger = null,
              child: CustomPaint(size: g, painter: _SeeMaler(this)),
            ),
          );
        },
      ),
    );
  }

  /// Höhe des Grundes unter einem Ort, als Bildpunkt.
  double _bodenBei(double x) => _wasser.top + _wasser.height * (0.965 + 0.018 * math.sin(x / _wasser.width * 7.1) + 0.012 * math.sin(x / _wasser.width * 17 + 1.3));

  /// Himmel, Wasser, Kraut und Schlamm. Alles, was stillhält.
  ui.Image _maleGrund(Size g, double k) => rastere(g * k, (c) {
    c.scale(k);
    final w = _wasser, z = math.Random(5);
    c
      ..drawRect(Rect.fromLTRB(0, 0, g.width, w.top), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, w.top), _ufer.himmel))
      ..drawRect(Rect.fromLTRB(0, w.top, g.width, g.height), Paint()..shader = ui.Gradient.linear(Offset(0, w.top), Offset(0, w.bottom), _ufer.wasser, const [0, 0.3, 0.72, 1]));
    if (_ufer.stadt) _ufer.haeuser(c, g, w);
    for (var i = 0; i < (_ufer.sterne ? 60 : 0); i++) {
      c.drawCircle(Offset(z.nextDouble() * g.width, z.nextDouble() * (w.top - 30)), 0.5 + z.nextDouble(), Paint()..color = Colors.white.withValues(alpha: 0.2 + 0.5 * z.nextDouble()));
    }
    // Licht der Laterne fällt in Streifen ins Wasser.
    for (var i = 0; i < 7; i++) {
      final x = w.center.dx + (i - 3) * w.width * 0.09, e = x + (i - 3) * w.width * 0.09, b = w.width * (0.02 + 0.02 * z.nextDouble());
      c.drawPath(
        Path()..addPolygon([Offset(x - b, w.top), Offset(x + b, w.top), Offset(e + b * 3, w.bottom), Offset(e - b * 3, w.bottom)], true),
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9)
          ..shader = ui.Gradient.linear(Offset(0, w.top), Offset(0, w.top + w.height * 0.75), [_ufer.strahl, _ufer.strahl.withValues(alpha: 0)]),
      );
    }
    // Schlamm und Steine.
    Path boden(double tiefer) {
      final p = Path()..moveTo(0, g.height);
      for (var x = 0.0; x <= g.width + 8; x += 8) {
        p.lineTo(x, _bodenBei(x - w.left) + tiefer);
      }
      return p..lineTo(g.width, g.height)..close();
    }

    c.drawPath(boden(-10), Paint()..color = const Color(0xFF16302F)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    c.drawPath(boden(0), Paint()..shader = ui.Gradient.linear(Offset(0, w.bottom - 20), Offset(0, g.height), const [Color(0xFF4A4A38), Color(0xFF1C1F1A)]));
    for (var i = 0; i < 46; i++) {
      final x = z.nextDouble() * g.width, r = 2 + z.nextDouble() * z.nextDouble() * 13, o = Offset(x, _bodenBei(x - w.left) + r * 0.2 + z.nextDouble() * 12);
      final f = Color.lerp(const Color(0xFF3C4038), const Color(0xFF77725F), z.nextDouble())!;
      c
        ..drawOval(Rect.fromCenter(center: o.translate(0, r * 0.3), width: r * 2.3, height: r * 1.3), Paint()..color = const Color(0x66000000))
        ..drawOval(Rect.fromCenter(center: o, width: r * 2.1, height: r * 1.25), Paint()..shader = ui.Gradient.radial(o.translate(-r * 0.4, -r * 0.4), r * 1.6, [ton(f, 0.2), ton(f, -0.35)]));
    }
    if (_ufer.stadt) _ufer.wrack(c, w, _bodenBei);
    // Wasserkraut in Büscheln.
    for (var b = 0; b < 9; b++) {
      final x = (b + 0.15 + 0.7 * z.nextDouble()) / 9 * g.width, n = 4 + z.nextInt(5), u = _bodenBei(x - w.left) + 5;
      for (var i = 0; i < n; i++) {
        final h = w.height * (0.08 + 0.2 * z.nextDouble()), d = (z.nextDouble() - 0.5) * 34, a = x + (i - n / 2) * 5;
        final f = Color.lerp(const Color(0xFF1F5A3C), const Color(0xFF5B8A3E), z.nextDouble())!;
        final p = Path()
          ..moveTo(a, u)
          ..cubicTo(a - d * 0.6, u - h * 0.4, a + d, u - h * 0.6, a + d * 0.5, u - h)
          ..cubicTo(a + d + 5, u - h * 0.55, a - d * 0.6 + 6, u - h * 0.35, a + 4, u)
          ..close();
        c.drawPath(p, Paint()..color = f.withValues(alpha: 0.82));
      }
    }
    // Was nicht bis zum Grund gesunken ist, hängt in einer langen Wasserpflanze.
    for (final f in _spiel.funde.where((f) => f.ort.dy < 88)) {
      final o = _bild(f.ort), u = Offset(o.dx - 5, _bodenBei(o.dx - w.left) + 6), h = (u.dy - o.dy) * 1.14;
      final farbe = Color.lerp(const Color(0xFF2B6A44), const Color(0xFF6B9648), z.nextDouble())!;
      Offset stiel(double t) => Offset(u.dx + 7 * math.sin(t * 5.2 + f.ort.dx) * t + 5 * t, u.dy - h * t);
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..color = farbe.withValues(alpha: 0.9);
      final n = (h / 9).ceil();
      for (var i = 0; i < n; i++) {
        final a = stiel(i / n), b = stiel((i + 1) / n), l = 13 * (1 - 0.55 * i / n);
        c.drawLine(a, b, p..strokeWidth = 2.4 - 1.2 * i / n);
        for (final seite in const [-1.0, 1.0]) {
          c.drawLine(a, a + Offset(seite * l, -l * 0.55), p..strokeWidth = 1.5);
        }
      }
    }
    // Seerosen von unten.
    for (var i = 0; i < 6; i++) {
      final links = i.isEven, x = links ? w.width * 0.02 + z.nextDouble() * w.width * 0.17 : w.width * 0.98 - z.nextDouble() * w.width * 0.17, r = 12 + z.nextDouble() * 13;
      final o = Offset(w.left + x, w.top + 3);
      c
        ..drawPath(
          Path()
            ..moveTo(o.dx, o.dy)
            ..cubicTo(o.dx + 14, o.dy + w.height * 0.3, o.dx - 18, o.dy + w.height * 0.6, o.dx + 6, w.bottom),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = const Color(0x885B7A45),
        )
        ..drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 0.42), Paint()..color = const Color(0xFF2F6B3D))
        ..drawOval(Rect.fromCenter(center: o.translate(0, -1.4), width: r * 1.9, height: r * 0.28), Paint()..color = const Color(0xFF56914D));
    }
  });
}

class _SeeMaler extends CustomPainter {
  _SeeMaler(this.z);

  final _MagnetState z;

  @override
  void paint(Canvas c, Size g) {
    final w = z._wasser, sp = z._spiel, t = z.ruhig ? 0.0 : z._zeit;
    if (z._grund case final b?) c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.low);
    _fische(c, w, t);
    final spitze = z._bild(sp.spitze(z._form)), k = _groesse(w);
    for (var i = 0; i < sp.funde.length; i++) {
      if (sp.geangelt.contains(i) || sp.haengt == i) continue;
      _fund(c, i, z._bild(sp.orte[i]).translate(0, sp.funde[i].ort.dy > 86 ? -4 : 0), k, liegt: true);
    }
    if (sp.haengt case final h?) _fund(c, h, spitze.translate(0, 12 + (fundstuecke[sp.funde[h].was]?.hoehe ?? 10) * k * sp.funde[h].gross / 2), k);
    _blasen(c, w, t);
    // Es ist dunkel da unten; nur die Lampe am Magneten hilft.
    final licht = math.max(96.0, w.shortestSide * 0.3);
    c.drawRect(
      Rect.fromLTRB(0, w.top, g.width, g.height),
      Paint()..shader = ui.Gradient.radial(spitze.translate(0, 8), licht, [const Color(0x00030D12), Color.fromRGBO(3, 13, 18, 0.1 * z._ufer.truebe), Color.fromRGBO(3, 13, 18, 0.7 * z._ufer.truebe)], const [0, 0.5, 1]),
    );
    c.drawCircle(spitze.translate(0, 8), licht, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(spitze.translate(0, 8), licht, const [Color(0x3AFFE3A6), Color(0x00FFE3A6)]));
    _blinken(c, spitze, licht, t);
    // Oberfläche: dunkler Rand, Glanz, Ringe.
    final welle = Path()..moveTo(-10, w.top);
    for (var x = 0.0; x <= g.width + 10; x += 10) {
      welle.lineTo(x, w.top + math.sin(x * 0.045 + t * 1.3) * 1.6 + math.sin(x * 0.017 - t * 0.8) * 1.8);
    }
    c.drawPath(welle, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..color = const Color(0xAAC9E4E2));
    for (final (x, a) in z._ringe) {
      final m = z._bild(Offset(x, 0)), r = 8 + a * 46;
      c.drawOval(Rect.fromCenter(center: m, width: r * 2, height: r * 0.34), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..color = const Color(0xFFDDF2EE).withValues(alpha: (0.8 - a / 2).clamp(0, 1)));
    }
    z._ufer.stadt ? z._ufer.kaimauer(c, g, w, t) : _bordwand(c, g, w, t);
    _leine(c, w, spitze);
    _ablage(c, g, w, k);
  }

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;
  static double _groesse(Rect w) => (w.shortestSide / 125).clamp(2.5, 4.4);

  void _fund(Canvas c, int i, Offset o, double k, {bool liegt = false}) {
    final f = z._spiel.funde[i];
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k * f.gross);
    if (liegt && f.ort.dy > 86) c.rotate(((i * 37) % 11 - 5) * 0.13);
    maleFundstueck(c, f.was, 11 + i * 7, farbe: _farbe(f.farbe));
    c.restore();
  }

  /// Metall im Dunkeln verrät sich mit einem Blinken, das schwächer wird, je weiter weg die Lampe ist.
  void _blinken(Canvas c, Offset lampe, double licht, double t) {
    final sp = z._spiel;
    for (var i = 0; i < sp.funde.length; i++) {
      if (sp.geangelt.contains(i) || sp.haengt == i) continue;
      final o = z._bild(sp.orte[i]).translate(0, -6), tipp = z._tippFund == i && z._tippZeit > 0;
      final nah = (1 - (o - lampe).distance / (licht * 2.4)).clamp(0.0, 1.0), puls = z.ruhig ? 0.7 : math.pow(math.max(0, math.sin(t * 1.7 + i * 2.3)), 6).toDouble();
      final a = tipp ? 0.95 : nah * puls * 0.8;
      if (a < 0.03) continue;
      final r = tipp ? 13.0 + 2 * math.sin(t * 5) : 7.0, p = Paint()..color = const Color(0xFFFFF3CF).withValues(alpha: a)..strokeWidth = 1.4..strokeCap = StrokeCap.round;
      c
        ..drawLine(o.translate(-r, 0), o.translate(r, 0), p)
        ..drawLine(o.translate(0, -r), o.translate(0, r), p)
        ..drawCircle(o, r * 1.4, Paint()..shader = ui.Gradient.radial(o, r * 1.4, [const Color(0xFFFFF3CF).withValues(alpha: a * 0.5), const Color(0x00FFF3CF)]));
    }
  }

  void _fische(Canvas c, Rect w, double t) {
    for (var i = 0; i < 5; i++) {
      final r = 9.0 + i * 2.4, tempo = 9.0 + i * 3.5, weit = w.width + 160, links = i.isOdd;
      final x = ((t * tempo + i * 211) % weit) - 80, o = Offset(links ? w.right - x : w.left + x, w.top + w.height * (0.22 + i * 0.13) + math.sin(t * 0.5 + i) * 9);
      if (o.dx < 0 || o.dx > w.right + w.left) continue;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(links ? -1 : 1, 1);
      final schwanz = math.sin(t * 5 + i * 2) * r * 0.22, f = Paint()..color = Color.lerp(const Color(0xFF20424A), const Color(0xFF7D6A3E), i / 5)!;
      c
        ..drawPath(Path()..moveTo(r * 1.5, 0)..cubicTo(r * 0.8, -r * 0.62, -r * 0.6, -r * 0.5, -r * 1.3, 0)..cubicTo(-r * 0.6, r * 0.5, r * 0.8, r * 0.62, r * 1.5, 0)..close(), f)
        ..drawPath(Path()..addPolygon([Offset(-r * 1.1, 0), Offset(-r * 2, -r * 0.5 + schwanz), Offset(-r * 1.8, schwanz), Offset(-r * 2, r * 0.5 + schwanz)], true), f)
        ..drawCircle(Offset(r * 0.95, -r * 0.12), r * 0.09, Paint()..color = const Color(0xFFE8E2C8))
        ..restore();
    }
  }

  void _blasen(Canvas c, Rect w, double t) {
    for (var i = 0; i < 9; i++) {
      final a = (t * (0.07 + i * 0.008) + i * 0.137) % 1, x = w.left + w.width * ((i * 0.31 + 0.08) % 1) + math.sin(t * 1.4 + i) * 4;
      c.drawCircle(Offset(x, w.bottom - a * w.height), 1.3 + i % 3 * 0.8, Paint()..style = PaintingStyle.stroke..color = const Color(0x55CFEAE6));
    }
  }

  /// Kante des Schiffs mit Rolle und Laterne, über der Wasserlinie.
  void _bordwand(Canvas c, Size g, Rect w, double t) {
    final y = w.top - 34;
    c
      ..drawRect(Rect.fromLTRB(0, y, g.width, y + 11), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + 11), const [Color(0xFF9A6C40), Color(0xFF5A3A20)]))
      ..drawRect(Rect.fromLTRB(0, y + 11, g.width, y + 14), Paint()..color = const Color(0x77000000))
      ..drawLine(Offset(0, y + 1), Offset(g.width, y + 1), Paint()..color = const Color(0x66FFE2B0)..strokeWidth = 1.4);
    for (var x = 30.0; x < g.width; x += 92) {
      c.drawLine(Offset(x, y + 1), Offset(x, y + 10), Paint()..color = const Color(0x55301C0E)..strokeWidth = 1.2);
    }
    final m = Offset(w.center.dx, y - 11);
    c
      ..drawCircle(m, 74, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(m, 74, const [Color(0x55FFC873), Color(0x00FFC873)]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 15, height: 19), const Radius.circular(3)), Paint()..color = const Color(0xFFFFD98C))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 15, height: 19), const Radius.circular(3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0xFF2C2A2E))
      ..drawArc(Rect.fromCenter(center: m.translate(0, -10), width: 11, height: 13), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFF2C2A2E));
  }

  void _leine(Canvas c, Rect w, Offset s) {
    final sp = z._spiel, oben = Offset(z._bild(sp.magnet).dx, w.top - 34), zug = sp.zug;
    // Je straffer, desto wärmer: Vor dem Abfallen wird sie rot.
    final f = zug < 0.55 ? Color.lerp(const Color(0xFFE9E2CC), const Color(0xFFF2C14E), zug / 0.55)! : Color.lerp(const Color(0xFFF2C14E), const Color(0xFFE4572E), ((zug - 0.55) / 0.4).clamp(0, 1))!;
    final zittern = zug > 0.6 && !z.ruhig ? math.sin(z._zeit * 70) * (zug - 0.6) * 4 : 0.0;
    c
      ..drawPath(Path()..moveTo(oben.dx, oben.dy)..quadraticBezierTo((oben.dx + s.dx) / 2 + zittern - (s.dx - oben.dx) * 0.12, (oben.dy + s.dy) / 2, s.dx, s.dy - 14), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8 + zug * 0.8..color = f)
      ..drawCircle(oben.translate(0, 3), 8, Paint()..color = const Color(0xFF3A3430))
      ..drawCircle(oben.translate(0, 3), 5, Paint()..color = const Color(0xFFB98A4A))
      ..drawCircle(oben.translate(0, 3), 1.6, Paint()..color = const Color(0xFF3A3430));
    // Der Magnet: Öse, rote Fassung, blanke Fläche.
    c
      ..save()
      ..translate(s.dx, s.dy)
      ..rotate(-z._spiel.winkel)
      ..scale(1.3);
    c
      ..drawCircle(const Offset(0, -13), 3.4, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFC4C8CC))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-11, -10, 11, 3), const Radius.circular(3)), Paint()..shader = ui.Gradient.linear(const Offset(-11, 0), const Offset(11, 0), const [Color(0xFF8E2420), Color(0xFFE2564A), Color(0xFF7A1C1A)], const [0, 0.4, 1]))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-12, 3, 12, 8), const Radius.circular(1.6)), Paint()..shader = ui.Gradient.linear(const Offset(-12, 0), const Offset(12, 0), const [Color(0xFF7D838B), Color(0xFFE8ECEF), Color(0xFF6D737B)], const [0, 0.42, 1]))
      ..drawCircle(const Offset(0, -3.5), 2.4, Paint()..color = const Color(0xFFFFF1C2))
      ..restore();
  }

  /// Was schon oben ist, steht auf der Bordkante.
  void _ablage(Canvas c, Size g, Rect w, double k) {
    final sp = z._spiel, y = w.top - 36;
    for (final (n, i) in sp.geangelt.indexed) {
      final links = n.isEven, x = links ? w.left + 22 + (n ~/ 2) * 42 : w.right - 22 - (n ~/ 2) * 42;
      var o = Offset(x, y - 2 - (fundstuecke[sp.funde[i].was]?.hoehe ?? 10) * 1.9 * sp.funde[i].gross / 2), s = 1.9;
      if (z._gehoben case (final j, final a) when j == i && !z.ruhig) {
        final e = Curves.easeInOutCubic.transform((a / 1.1).clamp(0, 1));
        o = Offset.lerp(z._bild(Offset(sp.magnet.dx, 3)), o, e)!.translate(0, -math.sin(e * math.pi) * 34);
        s = k + (1.9 - k) * e;
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(s * sp.funde[i].gross);
      maleFundstueck(c, sp.funde[i].was, 11 + i * 7, farbe: _farbe(sp.funde[i].farbe));
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_SeeMaler alt) => true;
}
