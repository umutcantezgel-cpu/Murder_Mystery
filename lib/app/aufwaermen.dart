import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geschichte/schattenriss.dart';
import '../handgriffe/bild/fundstuecke.dart';
import '../kabinett/schrank.dart';
import '../kabinett/werkstatt.dart';
import '../karten/widgets/spielkarte.dart';
import '../stil/stil.dart';
import '../ui/abseits.dart';

/// Zeichnet im Browser vor, was andere Seiten gleich brauchen.
///
/// Für jede Mischung aus Form, Füllung und Ausschnitt braucht die Grafikkarte ein eigenes kleines Programm, und der
/// Browser übersetzt es erst, wenn die Mischung zum ersten Mal vorkommt. Eine neue Seite verlangt schnell fünfzig auf
/// einmal, und solange steht alles, unter Windows auch andere Fenster. Darum zeichnet [Aufwaermen] echte Dinge aus dem
/// Spiel vorab, winzig in der Ecke: immer nur eins, nur solange niemand etwas tut, und jedes nur einmal.
class Aufwaermen extends StatefulWidget {
  const Aufwaermen({super.key, required this.child});
  final Widget child;

  /// Nur mit eigenem Zeichenfaden. Ohne ihn stünde bei jeder Probe kurz die Seite.
  static bool an = kIsWeb && const bool.fromEnvironment('dart.tool.dart2wasm');

  /// So lange muss alles ruhen, und so lange ist zwischen zwei Proben Pause.
  static const ruhe = Duration(milliseconds: 1500), pause = Duration(milliseconds: 90);

  /// Fundstücke, die zusammen fast alles enthalten, was Zeitung, Schubladen und Suchbilder brauchen
  /// (ausgezählt am 24.12.2026 über 23 Seiten).
  static const funde = [
    'brief', 'stempel', 'taschentuch', 'umschlag', 'telegramm', 'schattenriss', 'pille', 'nadel', 'schachtel', 'brandrest', 'halbblatt', 'tintenfass', 'siegel', 'kette', 'handschuh',
    'kerze', 'draht', 'reisepass', 'zeitung', 'streichholz', 'flaeschchen', 'brieföffner', 'wachs', 'filmrolle', 'tonband', 'mikrofon', 'tuch', 'laub', 'bluete', 'feder', 'samen', 'schildkroete', 'basilikum',
    'staubklinge', 'tonkassette', 'kuvert', 'sonnenanhaenger', 'buegel', 'ladenschild', 'lineal', 'rezeptheft', 'scheckheft', 'mehrfachsteckdose', //
  ];

  static const _look = LookDef(coat: '#5C2630', skin: '#D9A57C', hair: '#3A2418', hat: 'fedora', build: 'normal', outfit: 'suit');

  /// Alle Proben, das Wichtigste zuerst.
  static List<Future<ui.Image> Function(BuildContext)> proben() => [
    for (final wer in schattenrisse.keys.take(2)) (c) => _bauteil(c, Schattenriss(wer: wer), const Size(96, 127)),
    (c) => _bauteil(c, const MPortrait(look: _look, groesse: 96), const Size.square(96)),
    for (final (i, was) in funde.indexed) (_) async => _fund(was, i),
    (c) => _bauteil(
      c,
      Schrank(
        laden: [for (final (i, was) in const ['brille', 'zahnrad', 'schluessel'].indexed) (fach: Fach('probe$i', 'Probe', '', was, null), gestempelt: 1, gesamt: 2, rang: i)],
        schild: (_) => '1',
        semantik: (_) => '',
        ueberraschung: '',
        ueberraschungText: '',
        onLade: (_) {},
        onUeberraschung: () {},
      ),
      const Size(640, 420),
    ),
    (c) => _bauteil(c, Tablett(dinge: [for (final was in const ['brille', 'zahnrad', 'schluessel', 'tasse', 'feder']) Fach(was, '', '', was, null)], stempel: const [3, 2, 1, 0, 0], breite: 420), const Size(420, 130)),
    (c) => _bauteil(c, KartenGrund(breite: 126, farbe: const Color(0xFF8A2F1C), kante: const Color(0xFFE3B346), glanz: const Color(0xFFE3B346), motiv: const MPortrait(look: _look, groesse: 126)), const Size(140, 190)),
  ];

  static ui.Image _fund(String was, int samen) {
    final f = fundstuecke[was] ?? fundstuecke['knopf']!, rekorder = ui.PictureRecorder();
    final c = Canvas(rekorder)
      ..translate(48, 36)
      ..rotate(samen.isEven ? -0.09 : 0.12)
      ..scale(math.min(80 / f.breite, 60 / f.hoehe));
    maleFundstueck(c, was, samen);
    final bild = rekorder.endRecording(), fertig = bild.toImageSync(96, 72);
    bild.dispose();
    return fertig;
  }

  static Future<ui.Image> _bauteil(BuildContext context, Widget was, Size groesse) => abseitsGezeichnet(context, was, groesse: groesse, nimm: (f) async => f.toImageSync());

  @override
  State<Aufwaermen> createState() => _AufwaermenState();
}

class _AufwaermenState extends State<Aufwaermen> {
  static bool _fertig = false;

  final _uhr = Stopwatch()..start();
  Duration _zuletzt = Duration.zero;
  final _probe = ValueNotifier<ui.Image?>(null);
  bool _lauscht = false;

  @override
  void initState() {
    super.initState();
    if (!Aufwaermen.an || _fertig) return;
    _lauscht = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_beruehrt);
    HardwareKeyboard.instance.addHandler(_getippt);
    unawaited(_los());
  }

  @override
  void dispose() {
    _hoerAuf();
    _probe.dispose();
    super.dispose();
  }

  void _hoerAuf() {
    if (!_lauscht) return;
    _lauscht = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_beruehrt);
    HardwareKeyboard.instance.removeHandler(_getippt);
  }

  void _beruehrt(PointerEvent _) => _zuletzt = _uhr.elapsed;

  bool _getippt(KeyEvent _) {
    _zuletzt = _uhr.elapsed;
    return false;
  }

  /// Niemand tut etwas, nichts bewegt sich, und der Tab ist zu sehen.
  bool get _ruht {
    final s = SchedulerBinding.instance;
    if (s.hasScheduledFrame || s.transientCallbackCount > 0) _zuletzt = _uhr.elapsed;
    return _uhr.elapsed - _zuletzt >= Aufwaermen.ruhe && (s.lifecycleState ?? AppLifecycleState.resumed) == AppLifecycleState.resumed;
  }

  Future<void> _los() async {
    for (final probe in Aufwaermen.proben()) {
      while (mounted && !_ruht) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      if (!mounted) return;
      final bild = await probe(context);
      if (!mounted) return bild.dispose();
      final bisher = _zuletzt;
      _probe.value = bild;
      // Erst im Bild danach ist die Probe wirklich gezeichnet.
      await SchedulerBinding.instance.endOfFrame;
      await Future<void>.delayed(Aufwaermen.pause);
      if (!mounted) return bild.dispose();
      _probe.value = null;
      await SchedulerBinding.instance.endOfFrame;
      bild.dispose();
      if (_zuletzt == bisher) _zuletzt = _uhr.elapsed - Aufwaermen.ruhe;
    }
    _fertig = true;
    if (mounted) _hoerAuf();
  }

  @override
  Widget build(BuildContext context) => !Aufwaermen.an || _fertig
      ? widget.child
      : Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned(
              left: 0,
              top: 0,
              width: 1,
              height: 1,
              child: IgnorePointer(child: CustomPaint(painter: _Ecke(_probe))),
            ),
          ],
        );
}

class _Ecke extends CustomPainter {
  _Ecke(this.probe) : super(repaint: probe);
  final ValueNotifier<ui.Image?> probe;

  @override
  void paint(Canvas canvas, Size size) {
    final b = probe.value;
    if (b != null) canvas.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Offset.zero & size, Paint()..color = const Color(0x02000000));
  }

  @override
  bool shouldRepaint(_Ecke alt) => false;
}
