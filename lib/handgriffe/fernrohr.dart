import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/zehner.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Durch ein Fernrohr suchen: Man schwenkt über das Freibad und stellt scharf.
/// Was man in der Mitte und scharf hat, bleibt einen Augenblick stehen und ist gefunden.
class Fernrohr extends StatefulWidget {
  const Fernrohr({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Fernrohr> createState() => _FernrohrState();
}

class _FernrohrState extends AufgabeZustand<Fernrohr> {
  /// Je Ziel `id`, `ort` (ein Platz aus [Zehnerbild.plaetze]), `name` und `text`.
  late final List<Map<String, Object?>> _ziele = [for (final z in szene.liste('ziele')) if (Zehnerbild.plaetze.containsKey(z['ort'])) z];
  final _gefunden = <String>{};
  final _tasten = <LogicalKeyboardKey>{};

  Offset _blick = const Offset(64, 82);
  double _scharf = 0.72, _haelt = 0, _uhr = 0;
  Map<String, Object?>? _karte;

  static const _weit = 17.0, _halten = 0.8;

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
  Object get stand => [..._gefunden];
  @override
  bool get richtig => _gefunden.length == _ziele.length;
  @override
  String anleitung(L l) => l.handgriff_fernrohr_hilfe;

  @override
  void uebernimm() {
    if (widget.vorher case final List v) {
      _gefunden
        ..clear()
        ..addAll([for (final z in _ziele) if (v.contains(z['id'])) z.text('id')]);
    }
  }

  @override
  void initState() {
    super.initState();
    uebernimm();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  /// Der Tipp nennt die Richtung zum nächsten Ziel und dann die Schärfe.
  @override
  String? hilf(L l) {
    final z = _ziele.where((z) => !_gefunden.contains(z['id'])).firstOrNull;
    if (z == null) return null;
    final p = Zehnerbild.plaetze[z['ort']]!, d = p.ort - _blick;
    if (d.distance > 9) {
      if (d.dx.abs() > d.dy.abs()) return d.dx < 0 ? l.handgriff_fernrohr_links : l.handgriff_fernrohr_rechts;
      return d.dy < 0 ? l.handgriff_fernrohr_hoch : l.handgriff_fernrohr_runter;
    }
    return p.ebene.weite > _scharf ? l.handgriff_fernrohr_ferner : l.handgriff_fernrohr_naeher;
  }

  @override
  bool takt(double dt) {
    _uhr += dt;
    if (_karte != null || ende) return false;
    double achse(LogicalKeyboardKey minus, LogicalKeyboardKey plus) => (_tasten.contains(plus) ? 1.0 : 0) - (_tasten.contains(minus) ? 1 : 0);
    final d = Offset(achse(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight), achse(LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown));
    if (d != Offset.zero) _schwenke(d / d.distance * dt * 34);
    final z = _inDerMitte;
    if (z == null) {
      _haelt = 0;
    } else {
      _haelt += dt;
      if (_haelt >= _halten) _fund(z);
    }
    // Ein Rohr in der Hand steht nie ganz still.
    return !ruhig || _tasten.isNotEmpty || _haelt > 0;
  }

  Map<String, Object?>? get _inDerMitte {
    for (final z in _ziele) {
      final p = Zehnerbild.plaetze[z['ort']]!;
      if (_gefunden.contains(z['id']) || (_scharf - p.ebene.weite).abs() > 0.13) continue;
      if ((p.ort - Offset(0, 5 * p.gross) - _blick).distance < 6.5) return z;
    }
    return null;
  }

  void _fund(Map<String, Object?> z) {
    _haelt = 0;
    _tasten.clear();
    _gefunden.add(z.text('id'));
    Klang.instanz.spiele('erfolg', laut: 0.5);
    Haptics.medium();
    merke();
    setState(() => _karte = z);
  }

  void _weiter() {
    setState(() => _karte = null);
    if (richtig) return pruefe();
    lebe();
  }

  void _schwenke(Offset um) {
    final p = _blick + um;
    _blick = Offset(p.dx.clamp(0, Zehnerbild.groesse.width), p.dy.clamp(0, 124));
  }

  void _stelle(double um) {
    final vor = _scharf, blind = _inDerMitte == null;
    setState(() => _scharf = (_scharf + um).clamp(0, 1));
    // Das Rädchen rastet leise; steht ein Falke scharf da, klingt es hell.
    if ((vor * 14).floor() != (_scharf * 14).floor()) Klang.instanz.spiele('rad', laut: 0.3);
    if (blind && _inDerMitte != null) Klang.instanz.einmal('taste_spieluhr_81', laut: 0.35);
    lebe();
  }

  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      e is KeyUpEvent ? _tasten.remove(k) : _tasten.add(k);
      lebe();
      return true;
    }
    if (e is! KeyUpEvent) {
      if (k == LogicalKeyboardKey.add || k == LogicalKeyboardKey.numpadAdd || k == LogicalKeyboardKey.pageUp) {
        _stelle(0.04);
        return true;
      }
      if (k == LogicalKeyboardKey.minus || k == LogicalKeyboardKey.numpadSubtract || k == LogicalKeyboardKey.pageDown) {
        _stelle(-0.04);
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', l.handgriff_fernrohr_hilfe),
      stand: l.handgriff_fernrohr_stand(_gefunden.length, _ziele.length),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: [HandgriffTaste(l.handgriff_tasten_bewegen('').trim()), HandgriffTaste(l.handgriff_tasten_scharf, taste: l.handgriff_taste_blaettern, pad: 'LB RB')],
      meldung: meldung,
      leiste: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MMass.s16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Row(children: [
            Icon(Icons.pets_rounded, size: 17, color: f.papier),
            Expanded(
              child: Slider(
                key: const Key('fernrohr-schaerfe'),
                value: _scharf,
                activeColor: f.akzent,
                inactiveColor: f.papier.withValues(alpha: 0.35),
                semanticFormatterCallback: (_) => l.handgriff_fernrohr_schaerfe,
                onChanged: ende ? null : (v) => _stelle(v - _scharf),
              ),
            ),
            Icon(Icons.church_outlined, size: 20, color: f.papier),
          ]),
        ),
      ),
      auflage: switch (_karte) {
        final k? => HandgriffAuflage(
          titel: k.text('name'),
          text: k.text('text'),
          bildHoehe: 200,
          bild: CustomPaint(painter: _FalkeMaler(rechts: Zehnerbild.plaetze[k['ort']]!.rechts)),
          knopf: l.handgriff_weiter,
          onKnopf: _weiter,
        ),
        _ => null,
      },
      szene: Listener(
        onPointerSignal: (e) => nimmRad(e, (e) => _stelle(-e.scrollDelta.dy / 1400)),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (d) {
            if (ende || _karte != null) return;
            // Man schiebt das Rohr, nicht das Bild.
            setState(() => _schwenke(-d.delta / _RohrMaler.mass(context.size ?? const Size(400, 800))));
            lebe();
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _RohrMaler(
                blick: _blick + (ruhig ? Offset.zero : Offset(math.sin(_uhr * 1.1) * 0.35, math.sin(_uhr * 1.7) * 0.28)),
                scharf: _scharf,
                haelt: _haelt / _halten,
                uhr: ruhig ? 0 : _uhr,
                wer: {for (final z in _ziele) z.text('ort')},
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der runde Blick durchs Rohr: drei Ebenen, jede so unscharf, wie die Schärfe danebenliegt.
class _RohrMaler extends CustomPainter {
  _RohrMaler({required this.blick, required this.scharf, required this.haelt, required this.uhr, required this.wer});

  final Offset blick;
  final double scharf, haelt, uhr;
  final Set<String> wer;

  static final _bilder = <Ebene, ui.Picture>{};

  static double radius(Size s) => math.min(s.width * 0.47, (s.height - HandgriffRahmen.oben - HandgriffRahmen.unten) * 0.49);
  static double mass(Size s) => radius(s) / _FernrohrState._weit;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF060708));
    final r = radius(s), m = Offset(s.width / 2, HandgriffRahmen.oben + (s.height - HandgriffRahmen.oben - HandgriffRahmen.unten - 30) / 2), k = r / _FernrohrState._weit;
    final kreis = Rect.fromCircle(center: m, radius: r);
    c
      ..save()
      ..clipPath(Path()..addOval(kreis));
    for (final e in Ebene.values) {
      final weg = (scharf - e.weite).abs(), sigma = math.max(0.0, weg - 0.05) * k * 2.1;
      sigma > 0.4 ? c.saveLayer(kreis, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp)) : c.save();
      c
        ..translate(m.dx, m.dy)
        ..scale(k)
        // Was nah ist, wandert schneller vorbei.
        ..translate(-blick.dx, -blick.dy);
      c.drawPicture(_bilder[e] ??= () {
        final p = ui.PictureRecorder();
        Zehnerbild.male(Canvas(p), e);
        return p.endRecording();
      }());
      for (final MapEntry(:key, value: p) in Zehnerbild.plaetze.entries) {
        if (p.ebene != e || !wer.contains(key)) continue;
        final t = uhr * 0.8 + p.ort.dx;
        Zehnerbild.falke(c, p.ort, gross: p.gross, rechts: p.rechts, flaum: key == 'zehner', duckt: 0.1 + 0.1 * math.sin(t), nick: math.sin(t * 1.3) * 0.2);
      }
      c.restore();
    }
    c.restore();
    // Rand des Rohrs, ein wenig Farbsaum und Schatten nach innen.
    c
      ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m, r, const [Color(0x00000000), Color(0x00000000), Color(0xB3000000)], const [0, 0.74, 1]))
      ..drawCircle(m, r - 1, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x553FA7D6))
      ..drawCircle(m, r + 7, Paint()..style = PaintingStyle.stroke..strokeWidth = 14..shader = ui.Gradient.linear(kreis.topLeft, kreis.bottomRight, const [Color(0xFFC79A55), Color(0xFF5B3E1C), Color(0xFF9A733A)], const [0, 0.55, 1]));
    // Fadenkreuz, sehr fein.
    final faden = Paint()..strokeWidth = 1..color = const Color(0x55201408);
    c
      ..drawLine(m - Offset(r * 0.16, 0), m - Offset(r * 0.05, 0), faden)
      ..drawLine(m + Offset(r * 0.05, 0), m + Offset(r * 0.16, 0), faden)
      ..drawLine(m - Offset(0, r * 0.16), m - Offset(0, r * 0.05), faden)
      ..drawLine(m + Offset(0, r * 0.05), m + Offset(0, r * 0.16), faden);
    if (haelt > 0) {
      c.drawArc(Rect.fromCircle(center: m, radius: r * 0.42), -math.pi / 2, math.pi * 2 * haelt.clamp(0, 1), false, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = const Color(0xFFF2A33C));
    }
  }

  @override
  bool shouldRepaint(_RohrMaler alt) => alt.blick != blick || alt.scharf != scharf || alt.haelt != haelt || alt.uhr != uhr;
}

class _FalkeMaler extends CustomPainter {
  const _FalkeMaler({required this.rechts});

  final bool rechts;

  @override
  void paint(Canvas c, Size s) {
    final k = s.height / 13;
    c
      ..drawCircle(s.center(Offset.zero), s.height * 0.52, Paint()..shader = ui.Gradient.radial(s.center(Offset.zero), s.height * 0.52, const [Color(0xFFB9E1EE), Color(0x668CC9E3), Color(0x008CC9E3)], const [0, 0.7, 1]))
      ..save()
      ..translate(s.width / 2, s.height * 0.9)
      ..scale(k);
    Zehnerbild.falke(c, Offset.zero, rechts: rechts);
    c.restore();
  }

  @override
  bool shouldRepaint(_FalkeMaler alt) => alt.rechts != rechts;
}
