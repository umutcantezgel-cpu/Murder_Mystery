import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import 'rahmen.dart';
import 'vorleser.dart';

/// Ein kurzer Effekt auf der Fläche: Ring nach einem Fehlgriff, Funkeln beim Gelingen.
class HandgriffEffekt {
  HandgriffEffekt(this.ort, this.seit, {this.funkeln = false});

  final Offset ort;
  final double seit;
  final bool funkeln;

  static const dauer = 0.9;
}

/// Zwei Finger bewegen sich: um wie viel weiter sie auseinander sind und wo ihre Mitte war und jetzt ist.
typedef ZweiFinger = void Function(double weiter, Offset vorher, Offset nachher);

/// Was alle Handgriffe teilen: eine Fläche in Einheiten der Szene, ein Zeiger
/// (gleich für Finger, Maus und Tasten), eine Uhr, die nur läuft, solange sich
/// etwas bewegt, und kurze Meldungen.
abstract class HandgriffZustand<T extends StatefulWidget> extends State<T> with SingleTickerProviderStateMixin<T> {
  late final Ticker _ticker = createTicker(_tick);
  final _tasten = <LogicalKeyboardKey>{};
  Timer? _meldungAus;
  Duration _letzter = Duration.zero, _untenUm = Duration.zero;
  Offset? _unten, _raste;

  /// Wohin die Pfeile zuletzt führten: Eingerastet wird nur nach vorn oder zur Seite, sonst käme man von einem Ding nicht mehr weg.
  Offset _weg = Offset.zero;
  Offset _letzterOrt = Offset.zero;

  /// Sekunden, in denen die Uhr lief.
  final zeit = ValueNotifier<double>(0);
  final effekte = <HandgriffEffekt>[];

  /// Bildpunkte je Einheit der Szene.
  double einheit = 6;
  Size flaeche = const Size(84, 84);
  String? meldung;

  /// Der Zeiger wird mit Tasten gelenkt und muss sichtbar sein.
  bool zeigerSichtbar = false;

  /// Zuletzt kam ein Finger, keine Maus.
  bool finger = false;
  bool gezogen = false;

  bool get gedrueckt => _unten != null;

  /// Ein fingerbreiter Rand in Einheiten.
  double get rand => 22 / einheit;

  // Das füllt jede Szene selbst aus.

  Offset get zeiger;

  /// Einheiten je Sekunde, mit denen die Pfeiltasten den Zeiger führen.
  double get tastenTempo => 46;

  /// Neue Maße: die ganze Fläche und der Teil, den keine Leiste verdeckt.
  void vermessen(Rect frei, Size pixel, double dichte);
  void druecke(Offset p) {}
  void bewege(Offset p);

  /// Losgelassen. [kurz] heißt: angetippt, nicht gezogen.
  void lasse(Offset p, {required bool kurz});
  void verwerfe() {}

  /// Ein Bild weiter. Wahr, solange sich noch etwas bewegt.
  bool schritt(double dt) => false;

  /// Was bei [p] liegt und sich gerade anfassen lässt, sonst `null`. Darüber leuchtet das
  /// Fadenkreuz, und wer die Pfeile knapp daneben loslässt, rückt von selbst darauf ([raste]).
  Object? dingBei(Offset p) => null;

  /// Wohin das Fadenkreuz von [p] aus rücken darf: auf die Mitte des nächsten Dings nach vorn
  /// oder zur Seite. Kleines trifft man mit Tasten sonst schwer.
  Offset? raste(Offset p) {
    if (dingBei(p) != null) return null;
    for (var r = 1.0; r <= 6; r += 1) {
      for (var i = 0; i < 16; i++) {
        final q = p + Offset.fromDirection(i * math.pi / 8, r);
        if ((q.dx - p.dx) * _weg.dx + (q.dy - p.dy) * _weg.dy < -0.25 * r) continue;
        final ding = dingBei(q);
        if (ding == null) continue;
        return _mitteVon(ding, q);
      }
    }
    return null;
  }

  /// Die Mitte dessen, was von [ding] rund um [q] liegt.
  Offset _mitteVon(Object ding, Offset q) {
    var summe = Offset.zero, n = 0;
    for (var x = -4.0; x <= 4; x += 1) {
      for (var y = -4.0; y <= 4; y += 1) {
        final o = q + Offset(x, y);
        if (dingBei(o) != ding) continue;
        summe += o;
        n++;
      }
    }
    final m = n == 0 ? q : summe / n.toDouble();
    return dingBei(m) == ding ? m : q;
  }

  /// Wer mit der Taste ins Leere drückt, wird zum nächsten Ding geführt ([dingBei]), wie weit es auch weg liegt: So kommt
  /// niemand ins Stocken, der die Pfeile noch nicht kennt. `false`, wo ein Druck neben die Dinge auch etwas tut oder
  /// das Suchen selbst die Aufgabe ist.
  bool get springt => true;

  /// Was der letzte Tipp zeigt: dasselbe wie bei [dingBei] oder gleich die Stelle. Siehe [mitTipp].
  Object? get getippt => null;

  /// Für [HandgriffRahmen.onTipp]: Wer mit Tasten spielt, den führt ein Tipp gleich hin. Sonst leuchtet es irgendwo,
  /// und man fährt erst mit den Pfeilen dorthin.
  VoidCallback mitTipp(VoidCallback tipp) => () {
    tipp();
    if (!mounted || gedrueckt || _tasten.isNotEmpty || !(zeigerSichtbar || FokusRahmen.sichtbar)) return;
    final was = getippt, ziel = was is Offset ? was : (was == null ? null : _ortVon(was));
    if (ziel == null || was is! Offset && dingBei(zeiger) == was) return;
    if (!zeigerSichtbar) setState(() => zeigerSichtbar = true);
    _raste = Offset(ziel.dx.clamp(0, flaeche.width), ziel.dy.clamp(0, flaeche.height));
    lebe();
  };

  Offset? _ortVon(Object ding) {
    for (var y = 1.0; y < flaeche.height; y += 2) {
      for (var x = 1.0; x < flaeche.width; x += 2) {
        if (dingBei(Offset(x, y)) == ding) return _mitteVon(ding, _mitteVon(ding, Offset(x, y)));
      }
    }
    return null;
  }

  /// Lag unter dem Fadenkreuz nichts, als gedrückt wurde?
  bool _insLeere = false;

  void _springe() {
    if (!mounted || !springt || gedrueckt || _tasten.isNotEmpty || _raste != null || dingBei(zeiger) != null) return;
    final weit = math.max(flaeche.width, flaeche.height);
    for (var r = 3.0; r < weit; r += 2.5) {
      final n = (r * 1.6).ceil();
      for (var i = 0; i < n; i++) {
        final q = zeiger + Offset.fromDirection(i * 2 * math.pi / n, r);
        if (!(Offset.zero & flaeche).contains(q)) continue;
        if (dingBei(q) case final ding?) {
          _raste = _mitteVon(ding, q);
          return lebe();
        }
      }
    }
  }

  /// Weitere Tasten der Szene.
  bool taste(KeyEvent e) => false;

  @override
  void dispose() {
    _meldungAus?.cancel();
    _ticker.dispose();
    zeit.dispose();
    super.dispose();
  }

  void _tick(Duration t) {
    final dt = ((t - _letzter).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _letzter = t;
    zeit.value += dt;
    if (_tasten.isNotEmpty) {
      double achse(LogicalKeyboardKey minus, LogicalKeyboardKey plus) => (_tasten.contains(plus) ? 1.0 : 0) - (_tasten.contains(minus) ? 1 : 0);
      final d = Offset(achse(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight), achse(LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown));
      if (d != Offset.zero) {
        _weg = d / d.distance;
        final p = zeiger + _weg * dt * tastenTempo;
        _ziehe(Offset(p.dx.clamp(0, flaeche.width), p.dy.clamp(0, flaeche.height)));
      }
    } else if (_raste case final ziel?) {
      final rest = ziel - zeiger, weit = dt * math.max(tastenTempo * 0.6, rest.distance * 7);
      if (rest.distance <= weit) _raste = null;
      _ziehe(rest.distance <= weit ? ziel : zeiger + rest / rest.distance * weit);
    }
    final lebt = schritt(dt);
    effekte.removeWhere((e) => zeit.value - e.seit > HandgriffEffekt.dauer);
    if (!lebt && effekte.isEmpty && _tasten.isEmpty && _raste == null) {
      _ticker.stop();
      _letzter = Duration.zero;
    }
  }

  /// Lässt die Uhr laufen, bis nichts mehr in Bewegung ist.
  void lebe() {
    if (_ticker.isActive) return;
    _letzter = Duration.zero;
    _ticker.start();
  }

  void ruheTasten() {
    _tasten.clear();
    _raste = null;
  }

  void _rasteEin() {
    if (gedrueckt || _tasten.isNotEmpty) return;
    final ziel = raste(zeiger);
    if (ziel == null) return;
    final hin = ziel - zeiger;
    if (hin.distance < 0.1 || (hin.dx * _weg.dx + hin.dy * _weg.dy) < -0.25 * hin.distance) return;
    _raste = ziel;
    lebe();
  }

  /// Der Finger, der gerade gilt. Ein zweiter, der daneben aufliegt, zieht nichts mit.
  int? _finger;

  /// Zwei Finger auf einmal, mit ihren Orten, solange beide liegen.
  final _zwei = <int, Offset>{};

  final _strichUhr = Stopwatch();

  /// Ein Pinselstrich ist zu hören, beim Hin und Her höchstens alle 180 ms.
  void streicht() {
    if (_strichUhr.isRunning && _strichUhr.elapsedMilliseconds < 180) return;
    _strichUhr
      ..reset()
      ..start();
    Klang.instanz.spiele('pinsel', laut: 0.8);
  }

  void zeigeEffekt(Offset ort, {bool funkeln = false}) {
    effekte.add(HandgriffEffekt(ort, zeit.value, funkeln: funkeln));
    lebe();
  }

  /// [wer]: Das sagt jemand, der eine Stimme hat.
  void melde(String? t, {String? wer}) {
    _meldungAus?.cancel();
    setState(() => meldung = t);
    if (t == null) return;
    // Wird sie vorgelesen, bleibt sie so lange stehen.
    final ms = math.max(5000, (Vorleser.lies(context, t, wer: wer)?.inMilliseconds ?? 0) + 900);
    _meldungAus = Timer(Duration(milliseconds: ms), () => mounted ? setState(() => meldung = null) : null);
  }

  void _drueckeAn(Offset p, Duration um) {
    _unten = p;
    _untenUm = um;
    gezogen = false;
    druecke(p);
  }

  void _ziehe(Offset p) {
    if (_unten != null && (p - _unten!).distance * einheit > 9) gezogen = true;
    bewege(p);
  }

  void _lasseLos(Offset p, Duration um) {
    if (_unten == null) return;
    final kurz = !gezogen && um - _untenUm < const Duration(milliseconds: 600);
    _unten = null;
    lasse(p, kurz: kurz);
  }

  /// Für [HandgriffRahmen.onTaste].
  bool verarbeiteTaste(KeyEvent e) {
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) {
        if (_tasten.remove(k)) _rasteEin();
      } else {
        finger = false;
        _raste = null;
        _tasten.add(k);
        if (!zeigerSichtbar) setState(() => zeigerSichtbar = true);
        lebe();
      }
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) {
        // Wer mit der Taste drückt, muss sehen, worauf.
        if (!zeigerSichtbar) setState(() => zeigerSichtbar = true);
        // Wer schon drückt, während es noch einrastet, meint das Ding.
        if (_raste case final ziel?) _ziehe(ziel);
        _raste = null;
        _insLeere = dingBei(zeiger) == null;
        _drueckeAn(zeiger, e.timeStamp);
      }
      if (e is KeyUpEvent) {
        final kurz = !gezogen;
        _lasseLos(zeiger, e.timeStamp);
        if (_insLeere && kurz) _springe();
        _insLeere = false;
      }
      return true;
    }
    return taste(e);
  }

  /// Die Spielfläche: misst sich aus und reicht Finger und Maus weiter.
  Widget spielflaeche({required Key flaechenKey, required CustomPainter Function() maler, MouseCursor cursor = SystemMouseCursors.basic, void Function(double)? onRad, ZweiFinger? onZwei}) => LayoutBuilder(
    builder: (context, box) {
      final s = box.biggest, polster = MediaQuery.paddingOf(context);
      einheit = math.sqrt(s.width * s.height) / 84;
      final u = einheit, oben = polster.top + HandgriffRahmen.oben;
      flaeche = s / u;
      vermessen(
        Rect.fromLTRB(MMass.s16 / u, oben / u, (s.width - MMass.s16) / u, math.max(s.height - polster.bottom - HandgriffRahmen.unten, oben + 80) / u),
        s,
        MediaQuery.devicePixelRatioOf(context),
      );
      return MouseRegion(
        cursor: cursor,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerHover: (e) {
            finger = false;
            _raste = null;
            if (zeigerSichtbar) setState(() => zeigerSichtbar = false);
            _ziehe(e.localPosition / einheit);
          },
          onPointerDown: (e) {
            if (_unten != null) {
              // Der zweite Finger macht aus dem Ziehen ein Spreizen.
              if (onZwei == null || _finger == null || _zwei.isNotEmpty || e.kind != PointerDeviceKind.touch) return;
              _zwei
                ..[_finger!] = _letzterOrt
                ..[e.pointer] = e.localPosition / einheit;
              _unten = null;
              verwerfe();
              return;
            }
            if (_zwei.isNotEmpty) return;
            finger = e.kind == PointerDeviceKind.touch;
            _finger = e.pointer;
            _letzterOrt = e.localPosition / einheit;
            _drueckeAn(e.localPosition / einheit, e.timeStamp);
          },
          onPointerMove: (e) {
            final p = e.localPosition / einheit;
            if (_zwei.length == 2) {
              if (!_zwei.containsKey(e.pointer)) return;
              final a = _zwei.values.first, b = _zwei.values.last;
              _zwei[e.pointer] = p;
              final c = _zwei.values.first, d = _zwei.values.last;
              onZwei?.call((c - d).distance / math.max(1, (a - b).distance), (a + b) / 2, (c + d) / 2);
              return;
            }
            // Einer von zweien liegt noch: Der wartet, bis er auch gehoben ist. Eine Maus ohne Taste schwebt nur.
            if (_zwei.isNotEmpty || (_finger != null && e.pointer != _finger)) return;
            _letzterOrt = p;
            _ziehe(p);
          },
          onPointerUp: (e) {
            if (_zwei.isNotEmpty) {
              _zwei.remove(e.pointer);
              if (_zwei.isEmpty) _finger = null;
              return;
            }
            if (e.pointer != _finger) return;
            _finger = null;
            _lasseLos(e.localPosition / einheit, e.timeStamp);
          },
          onPointerCancel: (e) {
            if (_zwei.isNotEmpty) {
              _zwei.remove(e.pointer);
              if (_zwei.isEmpty) _finger = null;
              return;
            }
            if (e.pointer != _finger) return;
            _finger = null;
            _unten = null;
            verwerfe();
          },
          onPointerSignal: onRad == null ? null : (e) => nimmRad(e, (e) => onRad(e.scrollDelta.dy)),
          child: RepaintBoundary(child: CustomPaint(key: flaechenKey, painter: maler(), size: Size.infinite)),
        ),
      );
    },
  );
}

/// Fadenkreuz für den Zeiger, den die Tasten lenken. [an]: Darunter liegt etwas, das man anfassen kann.
void maleZeiger(Canvas c, Offset o, {bool an = false}) {
  final p = Paint()..style = PaintingStyle.stroke..strokeWidth = an ? 0.42 : 0.3..color = an ? const Color(0xFFFFD682) : const Color(0xE6FFFFFF);
  c
    ..drawCircle(o, 1.8, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0x88000000))
    ..drawCircle(o, 1.8, p);
  for (final d in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)]) {
    c.drawLine(o + d * 1.2, o + d * 2.7, p);
  }
}

void maleEffekte(Canvas c, List<HandgriffEffekt> effekte, double t) {
  for (final e in effekte) {
    final a = ((t - e.seit) / HandgriffEffekt.dauer).clamp(0.0, 1.0);
    if (e.funkeln) {
      for (var i = 0; i < 12; i++) {
        final w = i / 12 * math.pi * 2 + 0.3, r = 2 + 7 * Curves.easeOutCubic.transform(a);
        c.drawCircle(e.ort + Offset(math.cos(w), math.sin(w)) * r * (i.isEven ? 1 : 0.7), 0.34 * (1 - a), Paint()..color = const Color(0xFFFFDC8C));
      }
    } else if (a < 0.6) {
      c.drawCircle(e.ort, 1 + 4 * a, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.28..color = Color.fromRGBO(255, 255, 255, 0.55 * (1 - a / 0.6)));
    }
  }
}

/// Pulsierender Ring um die Stelle, auf die ein Tipp zeigt.
void maleTippRing(Canvas c, Offset o, double t, {double r = 10}) {
  final k = (t * 0.8) % 1, w = r * (1 - 0.6 * k);
  c
    ..drawCircle(o, w, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = Color.fromRGBO(255, 214, 130, 0.9 * math.sin(k * math.pi)))
    ..drawCircle(o, r * 0.9, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0x40FFD682), Color(0x00FFD682)]).createShader(Rect.fromCircle(center: o, radius: r * 0.9)));
}
