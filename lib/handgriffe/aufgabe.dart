import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'handgriff.dart';
import 'vorleser.dart';

/// Was die Denkaufgaben teilen, die man mit der Hand löst (Reihe, Fäden,
/// Stempel, Zahlenschloss, Scheibe): die Aufgabe auf einem Blatt, Tipps in der
/// Reihenfolge aus `hilfen`, prüfen, rütteln, wenn es nicht stimmt, und ein Ende.
abstract class AufgabeZustand<T extends StatefulWidget> extends State<T> with SingleTickerProviderStateMixin<T> {
  late final Ticker _ticker = createTicker(_tick);
  Duration _letzter = Duration.zero;
  Timer? _meldungAus, _endeUhr;
  int _wach = 0, _hilfe = 0;

  /// Sekunden seit dem letzten Stoß; bis dahin schwingt noch etwas aus.
  double stoss = 9;
  int fehler = 0, tipps = 0;
  String? meldung;
  bool ende = false;

  // Das füllt jede Aufgabe selbst aus.

  Map<String, Object?> get szene;
  ValueChanged<HandgriffErgebnis> get onFertig;
  VoidCallback get onZurueck;
  ValueChanged<Object>? get onStand;
  String anleitung(L l);

  /// Was man sich merken muss, damit es nach einer Pause weitergeht.
  Object get stand;

  /// Der Stand von außen, wie ihn die Seite zuletzt gegeben hat.
  Object? get vorher;

  /// Stellt alles so hin, wie es in [vorher] steht. Passt der Stand nicht zur
  /// Aufgabe, bleibt alles, wie es ist.
  void uebernimm();

  /// Hält gerade jemand etwas fest? Dann wartet ein Stand von außen.
  bool get beschaeftigt => false;

  /// Kam ein Stand von außen, während hier jemand zog: wie es dabei stand.
  Object? _dabei;

  /// Darf man prüfen?
  bool get bereit => true;
  bool get richtig;

  /// Ein Bild weiter. Wahr, solange sich noch etwas bewegt.
  bool takt(double dt);

  /// Hilft bei einer Sache und sagt, wobei. `null`, wenn es nichts mehr gibt.
  String? hilf(L l);

  /// Falsch geprüft.
  void ruettle() {}

  /// Gelöst: spielt das Ende und ruft dann [danach].
  void feiere(VoidCallback danach) => danach();

  // Der Rest ist für alle gleich.

  bool get ruhig => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Spielt jemand mit, kommt der Stand auch von dort. Wer hier gerade zieht,
  /// zieht erst zu Ende; danach gilt, was zuletzt gesetzt wurde.
  @override
  void didUpdateWidget(T alt) {
    super.didUpdateWidget(alt);
    if (vorher case final v? when !ende && !_gleich(v, _zuletzt)) {
      _zuletzt = v;
      if (_gleich(v, stand)) return;
      if (beschaeftigt) {
        _dabei = stand;
      } else {
        _nimm();
      }
    }
  }

  Object? _zuletzt;
  static bool _gleich(Object? a, Object? b) => a is List && b is List ? listEquals(a, b) : a == b;

  void _nimm() {
    _dabei = null;
    uebernimm();
    lebe();
  }

  @override
  void initState() {
    super.initState();
    _zuletzt = vorher;
  }

  @override
  void dispose() {
    _meldungAus?.cancel();
    _endeUhr?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration t) {
    final dt = ((t - _letzter).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _letzter = t;
    stoss += dt;
    if (_dabei != null && !beschaeftigt && !ende) _nimm();
    final wach = stoss < 1.6 || --_wach > 0;
    if (!takt(dt) && !wach) {
      _ticker.stop();
      _letzter = Duration.zero;
    }
    setState(() {});
  }

  /// Weckt die Bewegung. Neue Ziele stehen oft erst nach dem nächsten Aufbau
  /// fest, darum läuft sie mindestens ein paar Bilder lang.
  void lebe() {
    _wach = 3;
    if (_ticker.isActive) return;
    _letzter = Duration.zero;
    _ticker.start();
  }

  /// [wer]: Das sagt jemand, der eine Stimme hat.
  void melde(String? t, {int sekunden = 6, String? wer}) {
    _meldungAus?.cancel();
    setState(() => meldung = t);
    if (t == null) return;
    final ms = math.max(sekunden * 1000, (Vorleser.lies(context, t, wer: wer)?.inMilliseconds ?? 0) + 900);
    _meldungAus = Timer(Duration(milliseconds: ms), () => mounted ? setState(() => meldung = null) : null);
  }

  void merke() {
    final d = _dabei;
    _dabei = null;
    if (d != null && _gleich(d, stand)) return _nimm();
    onStand?.call(stand);
  }

  /// Erst die geschriebenen Hilfen, dann legt der Tipp selbst Hand an.
  void tipp() {
    if (ende) return;
    final hilfen = szene.worte('hilfen');
    if (_hilfe < hilfen.length) {
      tipps++;
      return melde(hilfen[_hilfe++], sekunden: 14);
    }
    final was = hilf(L.of(context));
    if (was == null) {
      if (hilfen.isNotEmpty) melde(hilfen.last, sekunden: 14);
      return;
    }
    tipps++;
    Haptics.light();
    // Der letzte Griff kann die Aufgabe schon gelöst haben, dann ist nichts mehr zu sagen.
    if (!ende) melde(was);
    merke();
    lebe();
  }

  void pruefe() {
    if (ende || !bereit) return;
    if (!richtig) {
      fehler++;
      stoss = 0;
      ruettle();
      Haptics.heavy();
      Klang.instanz.spiele('ruettel', laut: 0.6);
      melde(L.of(context).handgriff_wand_nicht);
      return lebe();
    }
    setState(() {
      ende = true;
      meldung = null;
    });
    lebe();
    feiere(() {
      if (!mounted) return;
      Klang.instanz.spiele('erfolg', laut: 0.7);
      _endeUhr = Timer(Duration(milliseconds: ruhig ? 200 : 750), () {
        final patzer = fehler + tipps;
        if (mounted) onFertig(HandgriffErgebnis(geschafft: true, guete: patzer == 0 ? 3 : (patzer <= 2 ? 2 : 1)));
      });
    });
  }
}

/// Ein laufender Zug mit dem Finger.
class WandZug extends Drag {
  WandZug(this._ort, {required this.ziehe, required this.los});

  /// Selbst mitgezählt: Die erste Meldung nennt als Ort noch den Anfang des Zugs.
  Offset _ort;
  final ValueChanged<Offset> ziehe;
  final VoidCallback los;

  @override
  void update(DragUpdateDetails details) => ziehe(_ort += details.delta);
  @override
  void end(DragEndDetails details) => los();
  @override
  void cancel() => los();
}

/// Die Aufgabe auf einem Blatt mit Klebestreifen, darunter Hinweise zum Durchstreichen.
class AufgabenBlatt extends StatefulWidget {
  const AufgabenBlatt(this.text, this.hinweise, {super.key, this.gross = false});

  final List<String> text, hinweise;
  final bool gross;

  static TextStyle _stil(bool hinweis, bool gross) => (hinweis ? MDruckSchrift.maschine : MDruckSchrift.text).copyWith(fontSize: (hinweis ? 13.5 : 14.5) + (gross ? 1.5 : 0), height: 1.3, color: const Color(0xFF2F251E));

  /// Wie hoch das Blatt bei [breite] wird.
  static double hoehe(List<String> text, List<String> hinweise, double breite, TextScaler scaler, {bool gross = false}) {
    var h = 30.0;
    for (final (i, t) in [...text, ...hinweise].indexed) {
      final hinweis = i >= text.length;
      final p = TextPainter(text: TextSpan(text: t, style: AufgabenBlatt._stil(hinweis, gross)), textDirection: TextDirection.ltr, textScaler: scaler)..layout(maxWidth: breite - (hinweis ? 56 : 36));
      h += p.height + (hinweis ? 10 : 6);
      p.dispose();
    }
    return h;
  }

  @override
  State<AufgabenBlatt> createState() => _AufgabenBlattState();
}

class _AufgabenBlattState extends State<AufgabenBlatt> {
  final _gestrichen = <int>{};

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return CustomPaint(
      painter: const BlattMaler(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final t in widget.text)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: RichText(text: TextSpan(text: t, style: AufgabenBlatt._stil(false, widget.gross)), textScaler: scaler),
              ),
            for (final (i, h) in widget.hinweise.indexed)
              Semantics(
                container: true,
                button: true,
                checked: _gestrichen.contains(i),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Klang.instanz.spiele('stift', laut: 0.5);
                    setState(() => _gestrichen.remove(i) || _gestrichen.add(i));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 20,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: _gestrichen.contains(i) ? const Color(0x669A2E2A) : const Color(0xFF9A2E2A))),
                            ),
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: h,
                              style: AufgabenBlatt._stil(true, widget.gross).copyWith(
                                color: _gestrichen.contains(i) ? const Color(0x882F251E) : null,
                                decoration: _gestrichen.contains(i) ? TextDecoration.lineThrough : null,
                                decorationColor: const Color(0xFF9A2E2A),
                                decorationThickness: 1.6,
                              ),
                            ),
                            textScaler: scaler,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class BlattMaler extends CustomPainter {
  const BlattMaler();

  @override
  void paint(Canvas c, Size g) {
    final r = Offset.zero & g;
    c
      ..drawRect(r.shift(const Offset(2, 4)), Paint()..color = const Color(0x77080402)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
      ..drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFCF7EA), Color(0xFFF1E8D2)]).createShader(r));
    // Klebestreifen oben.
    for (final x in [g.width * 0.12, g.width * 0.88]) {
      c
        ..save()
        ..translate(x, 1)
        ..rotate(x < g.width / 2 ? -0.09 : 0.07);
      final b = Rect.fromCenter(center: Offset.zero, width: 58, height: 17);
      c
        ..drawRect(b.shift(const Offset(0.6, 1)), Paint()..color = const Color(0x33000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1))
        ..drawRect(b, Paint()..color = const Color(0xB3E4D3A0))
        ..drawLine(b.topLeft + const Offset(0, 3), b.topRight + const Offset(0, 3), Paint()..color = const Color(0x55FFFFFF))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(BlattMaler alt) => false;
}
