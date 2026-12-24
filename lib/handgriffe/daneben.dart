import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/klasse.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Sehen, wie Herr Kessler sieht: Wo man hinsieht, ist ein grauer Fleck, weit
/// weg nur Farbe, und scharf ist ein schmaler Ring dazwischen. Wer ein Kind
/// erkennen will, muss daran vorbeisehen.
class Daneben extends StatefulWidget {
  const Daneben({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Daneben> createState() => _DanebenState();
}

class _DanebenState extends AufgabeZustand<Daneben> {
  /// Je Frage `id` (ein Kind aus [Klassenbild.kinder]), `name`, `text` und `antwort`.
  late final List<Map<String, Object?>> _fragen = [for (final k in szene.liste('kinder')) if (Klassenbild.kinder.any((x) => x.id == k['id'])) k];
  final _tasten = <LogicalKeyboardKey>{};

  /// So viele sind erkannt.
  int _nr = 0;

  /// Wohin man sieht, als Anteil des Bildes: Beim Drehen des Geräts bleibt der Blick, wo er ist.
  Offset _blick = const Offset(0.5, 0.5);
  double _uhr = 0;
  bool _zeig = false;
  Map<String, Object?>? _karte;
  Klassenbild _bild = const Klassenbild(7);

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
  Object get stand => _nr;
  @override
  bool get richtig => _nr >= _fragen.length;
  @override
  String anleitung(L l) => l.handgriff_daneben_hilfe;

  @override
  void uebernimm() {
    if (widget.vorher case final int v) _nr = v.clamp(0, _fragen.length);
  }

  @override
  void initState() {
    super.initState();
    uebernimm();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  Map<String, Object?>? get _frage => _nr < _fragen.length ? _fragen[_nr] : null;
  int get _gesucht => Klassenbild.kinder.indexWhere((k) => k.id == _frage?['id']);

  Offset get _punkt => Offset(_blick.dx * _bild.groesse.width, _blick.dy * _bild.groesse.height);

  /// Der Tipp zeigt den Platz. Erkennen muss man das Kind trotzdem selbst.
  @override
  String? hilf(L l) {
    if (_frage == null) return null;
    _zeig = true;
    return l.handgriff_daneben_tipp;
  }

  @override
  bool takt(double dt) {
    _uhr += dt;
    if (_karte != null || ende) return false;
    double achse(LogicalKeyboardKey minus, LogicalKeyboardKey plus) => (_tasten.contains(plus) ? 1.0 : 0) - (_tasten.contains(minus) ? 1 : 0);
    final d = Offset(achse(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight), achse(LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown));
    if (d != Offset.zero) _sieh(_punkt + d / d.distance * dt * 26);
    return !ruhig || _tasten.isNotEmpty;
  }

  void _sieh(Offset p) => _blick = Offset((p.dx / _bild.groesse.width).clamp(0, 1), (p.dy / _bild.groesse.height).clamp(0, 1));

  void _zeigeAuf(Offset p) {
    final f = _frage;
    if (ende || _karte != null || f == null) return;
    final i = _bild.beiPunkt(p);
    if (i == null) return;
    if (i == _gesucht) {
      _tasten.clear();
      Klang.instanz.spiele('erfolg', laut: 0.5);
      Haptics.medium();
      setState(() {
        _nr++;
        _zeig = false;
        meldung = null;
        _karte = f;
      });
      return merke();
    }
    fehler++;
    Haptics.heavy();
    Klang.instanz.spiele('ruettel', laut: 0.5);
    melde(L.of(context).handgriff_daneben_falsch);
  }

  void _weiter() {
    setState(() => _karte = null);
    if (richtig) return pruefe();
    lebe();
  }

  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      e is KeyUpEvent ? _tasten.remove(k) : _tasten.add(k);
      lebe();
      return true;
    }
    if (e is KeyDownEvent && (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space)) {
      _zeigeAuf(_punkt);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = _frage;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: f?.text('text') ?? szene.text('auftrag', l.handgriff_daneben_hilfe),
      stand: l.handgriff_fernrohr_stand(_nr, _fragen.length),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      meldung: meldung,
      auflage: switch (_karte) {
        final k? => HandgriffAuflage(titel: k.text('name'), text: k.text('antwort'), bildHoehe: 210, bild: CustomPaint(painter: _KindMaler(Klassenbild.kinder.indexWhere((x) => x.id == k['id']))), knopf: l.handgriff_weiter, onKnopf: _weiter),
        _ => null,
      },
      szene: LayoutBuilder(builder: (context, g) {
        final s = g.biggest;
        _bild = Klassenbild(s.width > s.height ? 7 : 4);
        final feld = _BlickMaler.feld(s, _bild), k = feld.width / _bild.groesse.width;
        Offset an(Offset p) => (p - feld.topLeft) / k;
        return MouseRegion(
          onHover: (e) {
            if (e.kind != PointerDeviceKind.mouse || ende || _karte != null) return;
            setState(() => _sieh(an(e.localPosition)));
            lebe();
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _zeigeAuf(an(d.localPosition)),
            // Mit dem Finger schiebt man den Blick, sonst läge die Hand auf dem Fleck.
            onPanUpdate: (d) {
              if (ende || _karte != null) return;
              setState(() => _sieh(_punkt + d.delta / k * 1.15));
              lebe();
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _BlickMaler(bild: _bild, blick: _punkt, uhr: ruhig ? 0 : _uhr, klar: ende, zeig: _zeig ? _gesucht : null),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Die Klasse, unscharf, mit einem scharfen Ring um den Fleck.
class _BlickMaler extends CustomPainter {
  _BlickMaler({required this.bild, required this.blick, required this.uhr, required this.klar, required this.zeig});

  final Klassenbild bild;
  final Offset blick;
  final double uhr;

  /// Am Ende sieht man alle.
  final bool klar;

  /// Dieser Platz bekommt einen Kreis.
  final int? zeig;

  static const fleck = 7.6, ring = 19.0;

  static final _scharf = <int, ui.Picture>{};
  static final _trueb = <int, ui.Image>{};

  static Rect feld(Size s, Klassenbild b) {
    final platz = Rect.fromLTRB(8, HandgriffRahmen.oben, s.width - 8, s.height - HandgriffRahmen.unten);
    final k = math.min(platz.width / b.groesse.width, platz.height / b.groesse.height);
    return Rect.fromCenter(center: platz.center, width: b.groesse.width * k, height: b.groesse.height * k);
  }

  ui.Picture get _klar => _scharf[bild.spalten] ??= () {
    final p = ui.PictureRecorder();
    bild.male(Canvas(p));
    return p.endRecording();
  }();

  static const _saum = 46.0, _dicht = 3.0;

  /// Einmal weich gemalt und als Bild behalten, damit nicht jedes Bild neu verwischt wird.
  ui.Image get _weich => _trueb[bild.spalten] ??= () {
    final g = bild.groesse, r = (Offset.zero & g).inflate(_saum), p = ui.PictureRecorder(), c = Canvas(p);
    c
      ..scale(_dicht)
      ..translate(_saum, _saum)
      ..saveLayer(r, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 1.35, sigmaY: 1.35, tileMode: TileMode.clamp))
      ..drawPicture(_klar)
      ..restore();
    final fertig = p.endRecording();
    final i = fertig.toImageSync((r.width * _dicht).round(), (r.height * _dicht).round());
    fertig.dispose();
    return i;
  }();

  @override
  void paint(Canvas c, Size s) {
    final f = feld(s, bild), g = bild.groesse, k = f.width / g.width;
    c
      ..drawRect(Offset.zero & s, Paint()..color = const Color(0xFF14110E))
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(f.left, f.top)
      ..scale(k);
    final weit = (Offset.zero & g).inflate(_saum - 1);
    if (klar) {
      c.drawPicture(_klar);
      c.restore();
      return;
    }
    c.drawImageRect(_weich, Offset.zero & Size(_weich.width.toDouble(), _weich.height.toDouble()), (Offset.zero & g).inflate(_saum), Paint()..filterQuality = FilterQuality.medium);
    // Der Rand verliert sich im Dunkeln.
    c.drawRect(weit.inflate(60), Paint()..shader = ui.Gradient.radial(blick, 74, const [Color(0x00000000), Color(0x00000000), Color(0x8A0C0806)], const [0, 0.42, 1]));
    // Scharf ist nur der Ring.
    final r = Rect.fromCircle(center: blick, radius: ring);
    c
      ..saveLayer(r, Paint())
      ..clipRect(r, doAntiAlias: false)
      ..drawPicture(_klar)
      ..drawRect(r.inflate(2), Paint()..blendMode = BlendMode.dstIn..shader = ui.Gradient.radial(blick, ring, const [Color(0x00000000), Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], const [0, fleck / ring, 0.52, 0.8, 1]))
      ..restore();
    // Der Fleck: grau, weich, und er flimmert ein wenig.
    c.drawCircle(blick, fleck * 1.35, Paint()..shader = ui.Gradient.radial(blick, fleck * 1.35, const [Color(0xFF8B8C8A), Color(0xFA8B8C8A), Color(0xD08B8C8A), Color(0x008B8C8A)], const [0, 0.5, 0.72, 1]));
    for (var i = 0; i < 9; i++) {
      final a = i * 2.4 + uhr * (i.isEven ? 0.5 : -0.35), w = fleck * (0.18 + 0.08 * i);
      c.drawCircle(blick + Offset(math.cos(a), math.sin(a)) * w, 1.5 + (i % 3) * 0.7, Paint()..shader = ui.Gradient.radial(blick + Offset(math.cos(a), math.sin(a)) * w, 1.5 + (i % 3) * 0.7, [i.isEven ? const Color(0x2EFFFFFF) : const Color(0x30202224), const Color(0x00808080)]));
    }
    if (zeig case final z?) {
      c.drawCircle(bild.ort(z) + const Offset(0, 1.5), 5.4, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..color = const Color(0xFFF2C230));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_BlickMaler alt) => alt.blick != blick || alt.uhr != uhr || alt.klar != klar || alt.zeig != zeig || alt.bild.spalten != bild.spalten;
}

/// Ein Kind, scharf und groß, wenn man es erkannt hat.
class _KindMaler extends CustomPainter {
  const _KindMaler(this.nr);

  final int nr;

  @override
  void paint(Canvas c, Size s) {
    const b = Klassenbild(7);
    final k = s.height / 13.5, o = b.ort(nr);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: s.center(Offset.zero), width: s.height * 1.1, height: s.height), const Radius.circular(18)))
      ..translate(s.width / 2, s.height * 0.46)
      ..scale(k)
      ..translate(-o.dx, -o.dy);
    b.male(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_KindMaler alt) => alt.nr != nr;
}
