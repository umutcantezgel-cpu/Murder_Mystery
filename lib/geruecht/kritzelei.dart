import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../alibi/spiel.dart' show Skizze;
import '../alibi/stand.dart' show entpacke, glaette, packe;
import '../alibi/zeichenblatt.dart' show maleStrich;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Die Stifte im Becher, der erste ist die Tinte.
const kritzelfarben = [Color(0xFF2B2A33), Color(0xFFC8402F), Color(0xFF2F6DB3), Color(0xFF3E8E4E), Color(0xFFE2A92F), Color(0xFF8A5A33)];

/// Dünn, normal und breit wie eine Kreide zum Ausmalen.
const kritzeldicken = [0.62, 1.25, 4.2];

/// Ein Strich: welcher Stift, wie dick, und wo er entlangging. Das Blatt ist eins breit und eins hoch.
typedef Kritzel = ({int farbe, int dick, List<Offset> punkte});

/// Eine ganze Zeichnung.
class Kritzelei {
  const Kritzelei(this.striche);
  static const leer = Kritzelei([]);

  final List<Kritzel> striche;
  bool get istLeer => striche.isEmpty;

  /// Länger wird eine Zeichnung nicht verschickt, damit auch acht Leute über eine schwache Leitung spielen können.
  static const hoechstens = 6000, meisteStriche = 160;

  /// Zum Verschicken und Aufschreiben. Wer sehr viel gezeichnet hat, verliert Feinheiten, die man nicht sieht.
  List<Object?> alsJson() {
    var genau = 0.0025;
    while (true) {
      final j = [for (final s in striche.take(meisteStriche)) [s.farbe, s.dick, packe(glaette(s.punkte, genau))]];
      if (genau > 0.08 || j.fold(0, (n, s) => n + (s[2] as String).length) <= hoechstens) return j;
      genau *= 1.5;
    }
  }

  static Kritzelei? lies(Object? j) {
    if (j is! List || j.length > meisteStriche) return null;
    final aus = <Kritzel>[];
    var lang = 0;
    for (final s in j) {
      if (s case [final int f, final int d, final String p] when f >= 0 && f < kritzelfarben.length && d >= 0 && d < kritzeldicken.length && p.isNotEmpty && p.length % 4 == 0 && _zeichen.hasMatch(p)) {
        lang += p.length;
        aus.add((farbe: f, dick: d, punkte: entpacke(p)));
      } else {
        return null;
      }
    }
    return lang > hoechstens * 2 ? null : Kritzelei(aus);
  }

  static final _zeichen = RegExp(r'^[0-9a-z]+$');

  /// Wie lang alle Striche zusammen sind.
  double get laenge => striche.fold(0, (n, s) => n + _wert(s));
  static double _wert(Kritzel s) => Skizze.laenge(s.punkte) + 0.12;

  /// Der Anfang der Zeichnung, in der Reihenfolge, in der sie entstand; der letzte Strich vielleicht erst halb.
  Kritzelei bis(double anteil) {
    if (anteil >= 1) return this;
    var rest = anteil * laenge;
    final aus = <Kritzel>[];
    for (final s in striche) {
      if (rest <= 0.12) break;
      aus.add((farbe: s.farbe, dick: s.dick, punkte: Skizze.anfang(s.punkte, rest - 0.12)));
      rest -= _wert(s);
    }
    return Kritzelei(aus);
  }
}

void maleKritzel(Canvas canvas, Kritzel s, double breite) {
  if (s.dick < 2) return maleStrich(canvas, s.punkte, kritzelfarben[s.farbe], breite, dick: kritzeldicken[s.dick]);
  // Die breite Kreide liegt unter den Linien und deckt nicht ganz.
  maleStrich(canvas, s.punkte, kritzelfarben[s.farbe], breite, dick: kritzeldicken[s.dick], deckt: 0.62, weich: false);
}

/// Ein Blatt vom Notizblock: oben die Lochung, ringsum ein Schatten.
class Blockmaler extends CustomPainter {
  Blockmaler(this.bild, {this.papier = const Color(0xFFFBF7EC), this.loecher = true}) : _zahl = bild.striche.length;
  final Kritzelei bild;
  final Color papier;
  final bool loecher;

  /// Beim Zeichnen wächst die Liste; verglichen wird darum ihre Länge beim Malen.
  final int _zahl;

  @override
  void paint(Canvas canvas, Size size) {
    final b = size.width, blatt = Offset.zero & size;
    if (loecher) canvas.drawRect(blatt.shift(const Offset(0, 4)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas
      ..drawRect(blatt, Paint()..color = papier)
      ..save()
      ..clipRect(blatt);
    // Erst was ausgemalt ist, dann die Linien darüber.
    for (final s in bild.striche) {
      if (s.dick == 2) maleKritzel(canvas, s, b);
    }
    for (final s in bild.striche) {
      if (s.dick != 2) maleKritzel(canvas, s, b);
    }
    canvas.restore();
    if (!loecher) return;
    final loch = Paint()..color = const Color(0xFF3A3530), draht = Paint()..color = const Color(0xFFB9B3A6)..style = PaintingStyle.stroke..strokeWidth = math.max(1.6, b * 0.008);
    for (var i = 0; i < 12; i++) {
      final x = b * (i + 0.5) / 12;
      canvas
        ..drawCircle(Offset(x, b * 0.024), b * 0.009, loch)
        ..drawArc(Rect.fromCenter(center: Offset(x, b * 0.004), width: b * 0.016, height: b * 0.05), math.pi * 0.9, math.pi * 1.5, false, draht);
    }
  }

  @override
  bool shouldRepaint(Blockmaler alt) => alt._zahl != _zahl || !identical(alt.bild, bild);
}

/// Eine fertige Zeichnung, die noch einmal entsteht, sobald sie auftaucht.
class Kritzelfilm extends StatefulWidget {
  const Kritzelfilm(this.bild, {super.key, required this.breite, this.sofort = false});
  final Kritzelei bild;
  final double breite;
  final bool sofort;

  @override
  State<Kritzelfilm> createState() => _KritzelfilmState();
}

class _KritzelfilmState extends State<Kritzelfilm> with SingleTickerProviderStateMixin {
  late final _zeichnet = AnimationController(vsync: this, duration: Duration(milliseconds: (900 + 260 * widget.bild.striche.length).clamp(900, 4200)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_zeichnet.isDismissed) return;
    if (widget.sofort || MediaQuery.disableAnimationsOf(context)) {
      _zeichnet.value = 1;
    } else {
      Klang.instanz.spiele('buntstift', laut: 0.5, varianten: 6, spuerbar: false);
      unawaited(_zeichnet.forward());
    }
  }

  @override
  void dispose() {
    _zeichnet.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: L.of(context).geruecht_blatt(widget.bild.striche.length),
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _zeichnet,
        builder: (_, _) => CustomPaint(size: Size.square(widget.breite), painter: Blockmaler(widget.bild.bis(Curves.easeInOutSine.transform(_zeichnet.value)))),
      ),
    ),
  );
}

/// Das Blatt, auf dem gerade jemand zeichnet. [bild] gehört der Seite und wächst mit jedem Strich.
///
/// Mit den Tasten: Eingabe nimmt den Stift zur Hand, die Pfeile führen ihn, Eingabe setzt ihn auf und wieder ab, Escape legt
/// ihn weg.
class Kritzelblatt extends StatefulWidget {
  const Kritzelblatt({super.key, required this.bild, required this.breite, required this.farbe, required this.dick, required this.onStrich});
  final Kritzelei bild;
  final double breite;
  final int farbe, dick;
  final ValueChanged<Kritzel> onStrich;

  @override
  State<Kritzelblatt> createState() => _KritzelblattState();
}

class _KritzelblattState extends State<Kritzelblatt> with SingleTickerProviderStateMixin {
  final _punkte = ValueNotifier<List<Offset>>(const []);
  final _fokus = FocusNode(debugLabel: 'Kritzelblatt');
  int? _finger;

  /// Der Stift am Controller: wo er ist, ob er in der Hand liegt und ob er das Papier berührt.
  final _feder = ValueNotifier<Offset?>(null);
  bool _schreibt = false;
  late final Ticker _takt = createTicker(_fuehre);
  Duration _zuletzt = Duration.zero;

  static final _pfeile = {LogicalKeyboardKey.arrowUp: const Offset(0, -1), LogicalKeyboardKey.arrowDown: const Offset(0, 1), LogicalKeyboardKey.arrowLeft: const Offset(-1, 0), LogicalKeyboardKey.arrowRight: const Offset(1, 0)};

  @override
  void dispose() {
    _takt.dispose();
    _punkte.dispose();
    _feder.dispose();
    _fokus.dispose();
    super.dispose();
  }

  static Offset _rein(Offset p) => Offset(p.dx.clamp(0.0, 1.0), p.dy.clamp(0.0, 1.0));

  void _setzeAn(PointerDownEvent e) {
    if (_finger != null) return;
    _legWeg();
    _finger = e.pointer;
    _beginne(_rein(e.localPosition / widget.breite));
  }

  void _beginne(Offset p) {
    _punkte.value = [p];
    Klang.instanz.spiele('buntstift', laut: 0.5, varianten: 6, spuerbar: false);
  }

  void _zieh(PointerMoveEvent e) {
    if (e.pointer == _finger) _weiter(_rein(e.localPosition / widget.breite));
  }

  void _weiter(Offset p) {
    if ((p - _punkte.value.last).distance >= 0.004) _punkte.value = [..._punkte.value, p];
  }

  void _setzeAb(int finger) {
    if (finger != _finger) return;
    _finger = null;
    _fertig();
  }

  void _fertig() {
    final p = _punkte.value;
    _punkte.value = const [];
    if (p.isNotEmpty) widget.onStrich((farbe: widget.farbe, dick: widget.dick, punkte: glaette(p)));
  }

  // --- Mit Tasten ------------------------------------------------------------------

  void _legWeg() {
    if (_feder.value == null) return;
    if (_schreibt) _fertig();
    _schreibt = false;
    _takt.stop();
    setState(() => _feder.value = null);
  }

  KeyEventResult _taste(FocusNode n, KeyEvent e) {
    final eingabe = e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.numpadEnter || e.logicalKey == LogicalKeyboardKey.space;
    if (_feder.value == null) {
      if (!eingabe || e is! KeyDownEvent) return KeyEventResult.ignored;
      setState(() => _feder.value = const Offset(0.5, 0.5));
      return KeyEventResult.handled;
    }
    if (_pfeile.containsKey(e.logicalKey)) {
      if (e is KeyDownEvent && !_takt.isActive) {
        _zuletzt = Duration.zero;
        unawaited(_takt.start());
      }
      return KeyEventResult.handled;
    }
    if (eingabe) {
      if (e is KeyDownEvent) {
        _schreibt ? _fertig() : _beginne(_feder.value!);
        setState(() => _schreibt = !_schreibt);
      }
      return KeyEventResult.handled;
    }
    if (e is KeyDownEvent && (e.logicalKey == LogicalKeyboardKey.escape || e.logicalKey == LogicalKeyboardKey.keyL)) {
      _legWeg();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _fuehre(Duration t) {
    final dt = (t - _zuletzt).inMicroseconds / 1e6;
    _zuletzt = t;
    var hin = Offset.zero;
    for (final MapEntry(key: k, value: o) in _pfeile.entries) {
      if (HardwareKeyboard.instance.isLogicalKeyPressed(k)) hin += o;
    }
    if (hin == Offset.zero || _feder.value == null) return _takt.stop();
    final neu = _rein(_feder.value! + hin / hin.distance * dt * 0.42);
    _feder.value = neu;
    if (_schreibt) _weiter(neu);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.breite, l = L.of(context), inDerHand = _feder.value != null;
    return Semantics(
      image: true,
      label: l.geruecht_blatt(widget.bild.striche.length),
      child: Focus(
        focusNode: _fokus,
        onKeyEvent: _taste,
        onFocusChange: (da) => da ? setState(() {}) : _legWeg(),
        child: MouseRegion(
          cursor: SystemMouseCursors.precise,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _setzeAn,
            onPointerMove: _zieh,
            onPointerUp: (e) => _setzeAb(e.pointer),
            onPointerCancel: (e) => _setzeAb(e.pointer),
            // Sonst rollte die Seite unter dem Finger weg.
            child: GestureDetector(
              excludeFromSemantics: true,
              onVerticalDragUpdate: (_) {},
              onHorizontalDragUpdate: (_) {},
              child: SizedBox.square(
                dimension: b,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(child: CustomPaint(painter: Blockmaler(widget.bild))),
                    RepaintBoundary(child: CustomPaint(painter: _Zugmaler(_punkte, _feder, widget.farbe, widget.dick, () => _schreibt))),
                    if (_fokus.hasFocus)
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: IgnorePointer(
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: const Color(0xD91E1A22), borderRadius: BorderRadius.circular(MMass.r6)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Text(!inDerHand ? l.geruecht_stift_nimm : (_schreibt ? l.geruecht_stift_ab : l.geruecht_stift_auf), textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 15, height: 1.2, color: Colors.white)),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Strich, der gerade entsteht, und der Stift, wenn ihn die Tasten führen.
class _Zugmaler extends CustomPainter {
  _Zugmaler(this.punkte, this.feder, this.farbe, this.dick, this.schreibt) : super(repaint: Listenable.merge([punkte, feder]));
  final ValueNotifier<List<Offset>> punkte;
  final ValueNotifier<Offset?> feder;
  final int farbe, dick;
  final bool Function() schreibt;

  @override
  void paint(Canvas canvas, Size size) {
    if (punkte.value.isNotEmpty) maleKritzel(canvas, (farbe: farbe, dick: dick, punkte: punkte.value), size.width);
    final f = feder.value;
    if (f == null) return;
    final p = f * size.width, r = schreibt() ? 7.0 : 11.0;
    canvas
      ..drawCircle(p, r, Paint()..color = kritzelfarben[farbe].withValues(alpha: schreibt() ? 1 : 0.35))
      ..drawCircle(p, r + 3, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFF1E1A22));
  }

  @override
  bool shouldRepaint(_Zugmaler alt) => alt.farbe != farbe || alt.dick != dick;
}
