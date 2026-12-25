import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'fahrt.dart';
import 'nacht.dart';
import 'stadt.dart';
import 'stadt_bild.dart';

/// Was auf dem Plan gewählt ist: eine Ecke zum Hinfahren oder ein Haus zum Läuten.
sealed class Ziel {
  const Ziel();
  Offset get ort;
  String get id;
}

class EckenZiel extends Ziel {
  const EckenZiel(this.ecke);
  final Ecke ecke;
  @override
  Offset get ort => ecke.ort;
  @override
  String get id => ecke.id;
}

class HausZiel extends Ziel {
  const HausZiel(this.haus);
  final Haus haus;
  @override
  Offset get ort => haus.ort;
  @override
  String get id => haus.id;
}

/// Der Stadtplan: Tippen wählt, was am nächsten liegt. Am PC wandern die Pfeiltasten von Ziel zu
/// Ziel, die Eingabetaste tut, was unten steht. Mit zwei Fingern oder dem Rad wird er größer.
class Karte extends StatefulWidget {
  const Karte({super.key, required this.fahrt, this.ziel, this.onZiel, this.onTat, this.kreis, this.lichter = const {}, this.nah = false, this.fokus, this.vorschau = true, this.ecken, this.malt, this.wagen = true, this.mitte, this.bereich});
  final Fahrt fahrt;
  final Ziel? ziel;
  final ValueChanged<Ziel>? onZiel;

  /// Eingabetaste oder zweiter Tipp auf dasselbe Ziel.
  final VoidCallback? onTat;

  /// Frau Vrbas Fingerzeig.
  final Offset? kreis;

  /// Häuser, in denen in der letzten Nacht Licht angeht.
  final Set<String> lichter;

  /// Auf dem Handy beginnt der Plan vergrößert, mit dem Wagen in der Mitte.
  final bool nah;
  final FocusNode? fokus;

  /// Ob der Strich, den der Rahmen gerade zeigt, zu sehen ist.
  final bool vorschau;

  /// Nur diese Ecken kann man wählen, und keine Häuser; ohne Angabe alles.
  final Set<String>? ecken;

  /// Was sonst noch auf den Plan gehört, in Feldern der Stadt gezeichnet, unter dem eigenen Wagen.
  final void Function(Canvas c)? malt;

  /// Ob der eigene Wagen zu sehen ist.
  final bool wagen;

  /// Welche Stelle der vergrößerte Plan zeigt, wenn es nicht der Wagen ist; ändert sie sich, rückt er nach.
  final Offset? mitte;

  /// Was der vergrößerte Plan ganz zeigen soll, in Feldern der Stadt; ohne Angabe die Gegend um den Wagen.
  final Rect? bereich;

  static const verhaeltnis = Stadt.breite / Stadt.hoehe;

  @override
  State<Karte> createState() => _KarteState();
}

class _KarteState extends State<Karte> with TickerProviderStateMixin {
  late final AnimationController _faehrt = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100), value: 1)..addListener(_folge);
  late final AnimationController _blick = AnimationController(vsync: this, duration: const Duration(milliseconds: 420))..addListener(_schwenke);
  final TransformationController _sicht = TransformationController();
  Matrix4? _von, _nach;
  List<Offset> _weg = const [];
  String? _ecke;
  Size _feld = Size.zero, _fenster = Size.zero;
  bool _gestellt = false;
  Freund? _freund;

  /// So klein kann man den Plan ziehen: bis er ganz zu sehen ist.
  double _klein = 1;

  Stadt get _s => widget.fahrt.stadt;

  @override
  void initState() {
    super.initState();
    _ecke = widget.fahrt.ecke.id;
    _weg = [widget.fahrt.ecke.ort];
  }

  @override
  void didUpdateWidget(Karte alt) {
    super.didUpdateWidget(alt);
    if (widget.nah && widget.fahrt.freund != _freund) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _stelle() : null);
    if (widget.nah && widget.mitte != alt.mitte) WidgetsBinding.instance.addPostFrameCallback((_) => mounted && _feld != Size.zero ? _insBild(widget.mitte ?? widget.fahrt.ecke.ort) : null);
    final neu = widget.fahrt.ecke;
    if (widget.nah && widget.bereich != alt.bereich) WidgetsBinding.instance.addPostFrameCallback((_) => mounted && _feld != Size.zero ? _schwenkt(_stelle) : null);
    // Ein anderer Wagen: Dorthin wird nicht gefahren, sondern umgeblättert.
    if (widget.fahrt != alt.fahrt) {
      _ecke = neu.id;
      _weg = [neu.ort];
      _faehrt.value = 1;
      return;
    }
    if (neu.id == _ecke) return;
    _weg = [for (final e in widget.fahrt.wegVon(_ecke!, neu.id)) _s.ecken[e]!.ort];
    if (_weg.isEmpty) _weg = [neu.ort];
    _ecke = neu.id;
    if (MediaQuery.disableAnimationsOf(context) || _weg.length < 2) {
      _faehrt.value = 1;
    } else {
      _faehrt.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _faehrt.dispose();
    _blick.dispose();
    _sicht.dispose();
    super.dispose();
  }

  /// Wo der Wagen auf seinem Weg gerade ist und wohin er schaut.
  (Offset, double) get _wagen {
    if (_weg.length < 2) return (_weg.last, 0);
    var l = 0.0;
    for (var i = 1; i < _weg.length; i++) {
      l += (_weg[i] - _weg[i - 1]).distance;
    }
    var s = Curves.easeInOut.transform(_faehrt.value) * l;
    for (var i = 1; i < _weg.length; i++) {
      final d = _weg[i] - _weg[i - 1];
      if (s <= d.distance || i == _weg.length - 1) return (_weg[i - 1] + d * (s / d.distance).clamp(0.0, 1.0), d.direction);
      s -= d.distance;
    }
    return (_weg.last, 0);
  }

  /// Vergrößert folgt der Ausschnitt dem Wagen.
  void _folge() {
    if (widget.nah && _feld != Size.zero) _mitte(_wagen.$1, _sicht.value.getMaxScaleOnAxis());
    setState(() {});
  }

  /// Womit der Plan auf dem Handy beginnt: mit dem Wagen in der Mitte. Sagt ein Freund etwas an,
  /// sind sein Haus und das, wohin er zeigt, beide im Bild, und zum Schluss die Stelle, an der sich alles kreuzt.
  void _stelle() {
    final f = widget.fahrt;
    _freund = f.freund;
    if (_freund case final x?) {
      final a = f.standort, b = _s.zeichen[x.zeichen]!.ort, u = _feld.width / Stadt.breite, weit = a - b;
      final passt = math.min(_fenster.width / ((weit.dx.abs() + 22) * u), _fenster.height / ((weit.dy.abs() + 26) * u));
      _mitte((a + b) / 2 - const Offset(0, 3), passt.clamp(_klein, 1.55));
    } else if (widget.bereich case final r?) {
      _passe(r);
    } else {
      _mitte(widget.mitte ?? (f.nacht.freunde.isEmpty ? f.ecke.ort : f.kreuz ?? f.ecke.ort), 1.55);
    }
  }

  void _passe(Rect r) {
    final u = _feld.width / Stadt.breite;
    _mitte(r.center, math.min(_fenster.width / ((r.width + 18) * u), _fenster.height / ((r.height + 20) * u)).clamp(_klein, 1.55));
  }

  /// Führt [zu] aus, aber als Schwenk statt als Sprung.
  void _schwenkt(VoidCallback zu) {
    final von = _sicht.value.clone();
    _blick.stop();
    zu();
    if (MediaQuery.disableAnimationsOf(context)) return;
    _von = von;
    _nach = _sicht.value.clone();
    _sicht.value = von;
    _blick.forward(from: 0);
  }

  void _schwenke() {
    if ((_von, _nach) case (final a?, final b?)) _sicht.value = Matrix4Tween(begin: a, end: b).transform(Curves.easeInOutCubic.transform(_blick.value));
  }

  /// Ob gerade der ganze Plan zu sehen ist.
  bool get _ganz => _sicht.value.getMaxScaleOnAxis() < _klein * 1.1;

  /// Der Knopf auf dem Plan: ganz heraus oder wieder heran.
  void _wechsle() => _schwenkt(() => _ganz ? _stelle() : _mitte(const Offset(Stadt.breite / 2, Stadt.hoehe / 2), _klein));

  void _mitte(Offset ort, double mal) {
    final u = _feld.width / Stadt.breite, p = ort * u * mal;
    _schiebe(Offset(_fenster.width / 2 - p.dx, _fenster.height / 2 - p.dy), mal);
  }

  void _schiebe(Offset zu, double mal) {
    // Ist der Plan kleiner als sein Feld, steht er in der Mitte.
    double an(double wo, double feld, double plan) => plan <= feld ? (feld - plan) / 2 : wo.clamp(feld - plan, 0.0).toDouble();
    final x = an(zu.dx, _fenster.width, _feld.width * mal), y = an(zu.dy, _fenster.height, _feld.height * mal);
    _sicht.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      // Auch die dritte Achse: getMaxScaleOnAxis nimmt die größte, und unter eins wäre das sonst immer sie.
      ..scaleByDouble(mal, mal, mal, 1);
  }

  /// Rückt den Plan so weit, dass ein gewähltes Ziel mitsamt seinem Namen zu sehen ist.
  void _insBild(Offset ort) {
    final mal = _sicht.value.getMaxScaleOnAxis(), da = _sicht.value.getTranslation(), p = ort * (_feld.width / Stadt.breite) * mal + Offset(da.x, da.y);
    final rx = math.min(110.0, _fenster.width / 3), ry = math.min(70.0, _fenster.height / 3);
    final soll = Offset(p.dx.clamp(rx, _fenster.width - rx), p.dy.clamp(ry, _fenster.height - ry));
    if (soll != p) _schiebe(Offset(da.x, da.y) + soll - p, mal);
  }

  List<Ziel> get _ziele => [
    for (final e in _s.ecken.values)
      if (widget.ecken?.contains(e.id) ?? true) EckenZiel(e),
    if (widget.ecken == null)
      for (final h in _s.haeuser.values) HausZiel(h),
  ];

  void _tippe(Offset lokal) {
    if (widget.onZiel == null || _ziele.isEmpty) return;
    final u = _feld.width / Stadt.breite, p = lokal / u, mal = _sicht.value.getMaxScaleOnAxis();
    final z = _ziele.reduce((a, b) => (a.ort - p).distance <= (b.ort - p).distance ? a : b);
    if ((z.ort - p).distance * u * mal > math.max(26, 4 * u * mal)) return;
    widget.fokus?.requestFocus();
    if (z.id == widget.ziel?.id && z.runtimeType == widget.ziel.runtimeType) return widget.onTat?.call();
    widget.onZiel!(z);
    _insBild(z.ort);
  }

  KeyEventResult _taste(FocusNode k, KeyEvent e) {
    if (e is KeyUpEvent || widget.onZiel == null || !k.hasPrimaryFocus) return KeyEventResult.ignored;
    final hin = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowLeft => const Offset(-1, 0),
      LogicalKeyboardKey.arrowRight => const Offset(1, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -1),
      LogicalKeyboardKey.arrowDown => const Offset(0, 1),
      _ => null,
    };
    if (hin == null) {
      if (e is KeyDownEvent && (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.space || e.logicalKey == LogicalKeyboardKey.numpadEnter)) {
        widget.onTat?.call();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final von = widget.ziel?.ort ?? widget.fahrt.ecke.ort;
    Ziel? best;
    var gut = double.infinity;
    for (final z in _ziele) {
      final d = z.ort - von, vor = d.dx * hin.dx + d.dy * hin.dy, quer = (d.dx * hin.dy - d.dy * hin.dx).abs();
      if (vor < 0.8 || quer > vor * 1.6) continue;
      final wert = vor + 1.8 * quer;
      if (wert < gut) (gut, best) = (wert, z);
    }
    // Am Rand des Plans geht es zu den Knöpfen weiter.
    if (best == null) return KeyEventResult.ignored;
    widget.onZiel!(best);
    _insBild(best.ort);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), fahrt = widget.fahrt;
    return Focus(
      focusNode: widget.fokus,
      onKeyEvent: _taste,
      child: Semantics(
            label: l.peil_karte,
            value: switch (widget.ziel) { EckenZiel(:final ecke) => ecke.name.text, HausZiel(:final haus) => '${haus.name.text}. ${haus.was.text}', null => fahrt.ecke.name.text },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(MMass.r14),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(MMass.r14),
                  border: Border.all(color: f.linie),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    // Der Plan füllt sein Feld; was übersteht, erreicht man durch Schieben.
                    final breite = math.max(box.maxWidth, box.maxHeight * Karte.verhaeltnis), groesse = Size(breite, breite / Karte.verhaeltnis);
                    if (_fenster != Size.zero && _fenster != box.biggest) {
                      // Der Platz hat sich geändert: dieselbe Stelle in der Mitte behalten.
                      final da = _sicht.value.getTranslation(), mal = _sicht.value.getMaxScaleOnAxis(), alt = _feld.width / Stadt.breite * mal;
                      final mitte = Offset((_fenster.width / 2 - da.x) / alt, (_fenster.height / 2 - da.y) / alt);
                      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _mitte(mitte, mal) : null);
                    }
                    _feld = groesse;
                    _fenster = box.biggest;
                    _klein = math.min(1, box.maxWidth / breite);
                    if (!_gestellt && widget.nah) {
                      _gestellt = true;
                      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _stelle() : null);
                    }
                    final u = breite / Stadt.breite;
                    final plan = InteractiveViewer(
                      transformationController: _sicht,
                      onInteractionStart: (_) => _blick.stop(),
                      constrained: false,
                      minScale: _klein,
                      boundaryMargin: EdgeInsets.symmetric(vertical: math.max(0, (box.maxHeight / _klein - groesse.height) / 2)),
                      maxScale: 4,
                      child: GestureDetector(
                        onTapUp: (d) => _tippe(d.localPosition),
                        child: SizedBox.fromSize(
                          size: groesse,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AlsBild(
                                feinheit: widget.nah ? 1.6 : 1,
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    isComplex: true,
                                    painter: StadtMaler(
                                      _s,
                                      schnee: fahrt.nacht.schnee,
                                      gesperrt: fahrt.nacht.gesperrt,
                                      schrift: s.marke.copyWith(fontSize: (2 * u).clamp(9.0, 17.0), height: 1, color: const Color(0xFFD9CDB2)),
                                      richtung: Directionality.of(context),
                                    ),
                                  ),
                                ),
                              ),
                              CustomPaint(
                                painter: _PlanMaler(
                                  fahrt: fahrt,
                                  wagen: _wagen,
                                  ziel: widget.ziel,
                                  weg: switch (widget.ziel) {
                                    EckenZiel(:final id) => [for (final e in fahrt.wegNach(id)) _s.ecken[e]!.ort],
                                    HausZiel(:final haus) => [for (final e in fahrt.wegNach(_s.eckeBei(haus.ort).id)) _s.ecken[e]!.ort, haus.ort],
                                    null => const [],
                                  },
                                  kreis: widget.kreis,
                                  lichter: widget.lichter,
                                  vorschau: widget.vorschau && _faehrt.value == 1,
                                  schrift: s.marke.copyWith(fontSize: (2.1 * u).clamp(10.0, 17.0), height: 1.05, color: const Color(0xFFFFF3D6)),
                                  richtung: Directionality.of(context),
                                  malt: widget.malt,
                                  mitWagen: widget.wagen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (!widget.nah) return plan;
                    return Stack(
                      children: [
                        Positioned.fill(child: plan),
                        Positioned(
                          bottom: 6,
                          right: 6,
                          child: ValueListenableBuilder(
                            valueListenable: _sicht,
                            builder: (context, _, _) => IconButton(
                              key: const ValueKey('plan-ganz'),
                              tooltip: _ganz ? l.peil_plan_nah : l.peil_plan_ganz,
                              style: IconButton.styleFrom(backgroundColor: const Color(0xCC0B151B), foregroundColor: f.akzentHell),
                              icon: Icon(_ganz ? Icons.zoom_in_rounded : Icons.zoom_out_map_rounded, size: 24),
                              onPressed: _wechsle,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
      ),
    );
  }
}

/// Alles, was sich auf dem Plan ändert: Striche, Wagen, Weg und Ziel.
class _PlanMaler extends CustomPainter {
  _PlanMaler({required this.fahrt, required this.wagen, required this.ziel, required this.weg, required this.kreis, required this.lichter, required this.vorschau, required this.schrift, required this.richtung, this.malt, this.mitWagen = true});
  final Fahrt fahrt;
  final (Offset, double) wagen;
  final Ziel? ziel;
  final List<Offset> weg;
  final Offset? kreis;
  final Set<String> lichter;
  final bool vorschau;
  final TextStyle schrift;
  final TextDirection richtung;
  final void Function(Canvas c)? malt;
  final bool mitWagen;

  static (Offset, Offset) _quer(Offset p, double w) {
    final r = Offset(math.sin(w * math.pi / 180), -math.cos(w * math.pi / 180)) * 160;
    return (p - r, p + r);
  }

  static void _gestrichelt(Canvas c, Offset a, Offset b, Paint p, double an, double aus) {
    final d = b - a, n = d / d.distance;
    for (var s = 0.0; s < d.distance; s += an + aus) {
      c.drawLine(a + n * s, a + n * math.min(s + an, d.distance), p);
    }
  }

  @override
  void paint(Canvas c, Size g) {
    final u = g.width / Stadt.breite, stadt = fahrt.stadt;
    c
      ..save()
      ..clipRect(Offset.zero & g)
      ..scale(u);
    for (final id in lichter) {
      final o = stadt.haeuser[id]!.ort;
      c
        ..drawCircle(o, 9, Paint()..shader = const RadialGradient(colors: [Color(0xB3FFD98C), Color(0x33FFC25A), Color(0x00FFC25A)], stops: [0, 0.35, 1]).createShader(Rect.fromCircle(center: o, radius: 9)))
        ..drawRect(Rect.fromCenter(center: o, width: 2.4, height: 1.8), Paint()..color = const Color(0xFFFFF0C0));
    }
    if (kreis case final k?) {
      c
        ..drawCircle(k, 11, Paint()..color = const Color(0x26FFD98C))
        ..drawCircle(
          k,
          11,
          Paint()
            ..color = const Color(0xCCFFD98C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.45,
        );
    }
    if (weg.length > 1) {
      c.drawPath(
        Path()..addPolygon(weg, false),
        Paint()
          ..color = const Color(0xFFFFF3D6).withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final s in fahrt.striche) {
      final (a, b) = _quer(s.von, s.winkel);
      // Wer sich bewegt, dessen alte Striche verblassen.
      final alt = fahrt.nacht.sender.any((x) => x.wandert) ? (1 - (fahrt.minute - s.minute) / 24).clamp(0.25, 1.0) : 1.0;
      final p = Paint()
        ..color = (!s.sicher && s.wer == null ? StadtFarbe.zweifel : (s.wer == null ? StadtFarbe.strich : StadtFarbe.freund)).withValues(alpha: 0.9 * alt)
        ..strokeWidth = 0.42;
      final schein = Paint()
        ..color = p.color.withValues(alpha: 0.16 * alt)
        ..strokeWidth = 1.8;
      if (s.sicher || s.wer != null) {
        c
          ..drawLine(a, b, schein)
          ..drawLine(a, b, p);
      } else {
        _gestrichelt(c, a, b, p, 1.4, 1.2);
      }
      c.drawCircle(s.von, 0.75, p);
    }
    if (vorschau) {
      final (a, b) = _quer(fahrt.freund == null ? wagen.$1 : fahrt.standort, fahrt.winkel);
      _gestrichelt(
        c,
        a,
        b,
        Paint()
          ..color = const Color(0xFFFFF3D6).withValues(alpha: 0.75)
          ..strokeWidth = 0.26,
        0.9,
        0.9,
      );
    }
    if (fahrt.freund case final f?) {
      final o = stadt.haeuser[f.haus]!.ort;
      c.drawCircle(
        o,
        3.4,
        Paint()
          ..color = StadtFarbe.freund
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6,
      );
    }
    malt?.call(c);
    if (mitWagen) maleWagen(c, wagen.$1, wagen.$2, fahrt.winkel);
    if (ziel case final z?) {
      c.drawCircle(
        z.ort,
        z is HausZiel ? 3.1 : 2.1,
        Paint()
          ..color = const Color(0xFFFFF3D6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.55,
      );
    }
    c.restore();
    if (ziel case final z?) {
      final t = TextPainter(text: TextSpan(text: switch (z) { EckenZiel(:final ecke) => ecke.name.text, HausZiel(:final haus) => haus.name.text }, style: schrift), textDirection: richtung, maxLines: 1)..layout();
      final o = Offset((z.ort.dx * u - t.width / 2).clamp(6.0, math.max(6.0, g.width - t.width - 6)), z.ort.dy * u - 4.2 * u - t.height < 4 ? z.ort.dy * u + 3.8 * u : z.ort.dy * u - 4.2 * u - t.height);
      c.drawRRect(RRect.fromRectAndRadius((o & t.size).inflate(5), const Radius.circular(5)), Paint()..color = const Color(0xE6101A21));
      t.paint(c, o);
    }
  }

  @override
  bool shouldRepaint(_PlanMaler a) => true;
}

/// Ein Peilwagen von oben, in Feldern der Stadt; der Rahmen auf dem Dach zeigt nach [winkel].
void maleWagen(Canvas c, Offset o, double blick, double winkel, {Color rahmen = const Color(0xFFF2B04E)}) {
  c
    ..save()
    ..translate(o.dx, o.dy);
  // Der Rahmen auf dem Dach dreht sich mit.
  c
    ..drawCircle(Offset.zero, 4.4, Paint()..shader = const RadialGradient(colors: [Color(0x66FFE2A0), Color(0x00FFE2A0)]).createShader(Rect.fromCircle(center: Offset.zero, radius: 4.4)))
    ..save()
    ..rotate(blick)
    ..drawPath(
      Path()..addPolygon(const [Offset(1.6, -0.7), Offset(6.4, -2.4), Offset(6.4, 2.4), Offset(1.6, 0.7)], true),
      Paint()..shader = const LinearGradient(colors: [Color(0x88FFE9B0), Color(0x00FFE9B0)]).createShader(const Rect.fromLTRB(1.6, -2.4, 6.4, 2.4)),
    )
    ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.1, -1.2, 2.1, 1.2), const Radius.circular(0.5)), Paint()..color = const Color(0xFF0A1014))
    ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.9, -1, 1.9, 1), const Radius.circular(0.4)), Paint()..color = const Color(0xFFB9C2C7))
    ..drawRect(const Rect.fromLTRB(0.7, -0.8, 1.3, 0.8), Paint()..color = const Color(0xFF2C4654))
    ..restore()
    ..rotate(winkel * math.pi / 180)
    ..drawOval(
      const Rect.fromLTRB(-1.5, -0.36, 1.5, 0.36),
      Paint()
        ..color = rahmen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.34,
    )
    ..restore();
}
