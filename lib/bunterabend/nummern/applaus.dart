import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/fokus_rahmen.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../applaus.dart';
import '../buehne.dart';

/// „0,04 s daneben“
String taktwort(L l, int ms) {
  final s = (ms / 1000).toStringAsFixed(2);
  return l.bunt_applaus_wert(l.localeName.startsWith('de') ? s.replaceAll('.', ',') : s);
}

enum _Lage { bereit, vor, nach, rueck, aus }

/// Philomena klatscht vor, du klatschst nach.
class Applausspiel extends StatefulWidget {
  const Applausspiel({super.key, required this.takt, required this.onAntwort, required this.fertig, required this.haut, required this.aermel});
  final Klatschtakt takt;
  final ValueChanged<int> onAntwort;
  final bool fertig;

  /// Die Hände der Person, die nachklatscht.
  final Color haut, aermel;

  @override
  State<Applausspiel> createState() => ApplausspielState();
}

class ApplausspielState extends State<Applausspiel> with SingleTickerProviderStateMixin {
  late final Ticker _uhr = createTicker(_tick);

  /// Zwischen zwei Bildern läuft die Stoppuhr weiter, sonst klatschten alle im Raster des Bildschirms.
  final _seitBild = Stopwatch();
  final _zeit = ValueNotifier<int>(0);
  final _fokus = FocusNode(debugLabel: 'Applaus');
  final List<Timer> _wecker = [];
  Timer? _geduld;

  _Lage _lage = _Lage.bereit;
  int _runde = 0;

  /// Was in dieser Runde schon geklatscht ist: ab wann, und wie weit jeder Abstand danebenlag.
  final List<int> _klatscher = [];
  List<int?> _fehler = [];
  final List<int> _alle = [];

  /// Wann die Hände zuletzt zusammenkamen, und wann sie es bei Philomena als Nächstes tun.
  int _zuletzt = -100000;
  List<int> _kommt = const [];

  @override
  void dispose() {
    _halt();
    _uhr.dispose();
    _zeit.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _halt() {
    for (final t in _wecker) {
      t.cancel();
    }
    _wecker.clear();
    _geduld?.cancel();
  }

  void _tick(Duration seit) {
    _seitBild
      ..reset()
      ..start();
    _zeit.value = seit.inMilliseconds;
  }

  int get _jetzt => _zeit.value + math.min(40, _seitBild.elapsedMilliseconds);

  /// Ist gerade die spielende Person dran, und was müsste sie klatschen? Danach richten sich die Tests.
  List<int>? get muster => _lage == _Lage.nach ? widget.takt.muster[_runde] : null;

  void _los() {
    unawaited(_uhr.start());
    _klatschVor();
  }

  void _klatschVor() {
    final zeiten = widget.takt.zeiten(_runde), start = _zeit.value + 700;
    setState(() {
      _lage = _Lage.vor;
      _klatscher.clear();
      _fehler = List.filled(zeiten.length - 1, null);
      _kommt = [for (final z in zeiten) start + z];
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FokusRahmen.waehle(_fokus);
    });
    for (final (i, z) in zeiten.indexed) {
      _wecker.add(Timer(Duration(milliseconds: 700 + z), () {
        Klang.instanz.spiele(_vorKlang, streuung: 0.02);
        _zuletzt = _jetzt;
        setState(() => _klatscher.add(z));
        if (i < zeiten.length - 1) return;
        _wecker.add(Timer(const Duration(milliseconds: 260), () {
          setState(() {
            _lage = _Lage.nach;
            _klatscher.clear();
            _kommt = const [];
          });
        }));
      }));
    }
  }

  void klatsch() {
    if (_lage != _Lage.nach) return;
    final t = _jetzt, m = widget.takt.muster[_runde];
    if (_klatscher.length > m.length) return;
    // Zwei Finger auf einmal sind ein Klatscher.
    if (_klatscher.isNotEmpty && t - _klatscher.last < 70) return;
    Klang.instanz.spiele(_nachKlang, streuung: 0.02);
    Haptics.light();
    _zuletzt = t;
    _geduld?.cancel();
    setState(() {
      if (_klatscher.isNotEmpty) _fehler[_klatscher.length - 1] = t - _klatscher.last - m[_klatscher.length - 1] * widget.takt.achtel;
      _klatscher.add(t);
    });
    if (_klatscher.length > m.length) {
      _wecker.add(Timer(const Duration(milliseconds: 450), _rueckblick));
    } else {
      _geduld = Timer(Duration(milliseconds: m[_klatscher.length - 1] * widget.takt.achtel + 1500), _rueckblick);
    }
  }

  void _rueckblick() {
    if (!mounted || _lage != _Lage.nach) return;
    _alle.addAll([for (final f in _fehler) f ?? Klatschtakt.fehlt]);
    final gut = Klatschtakt.daneben([for (final f in _fehler) f ?? Klatschtakt.fehlt]) <= Klatschtakt.fast;
    Klang.instanz.spiele(gut ? 'bunt_applaus' : 'bunt_buh', laut: 0.5);
    setState(() => _lage = _Lage.rueck);
    _wecker.add(Timer(const Duration(milliseconds: 2300), () {
      if (_runde + 1 < Klatschtakt.runden) {
        _runde++;
        return _klatschVor();
      }
      _uhr.stop();
      setState(() => _lage = _Lage.aus);
      widget.onAntwort(Klatschtakt.daneben(_alle));
    }));
  }

  KeyEventResult _taste(FocusNode node, KeyEvent e) {
    if (!const [LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.space].contains(e.logicalKey)) return KeyEventResult.ignored;
    if (_lage == _Lage.bereit || _lage == _Lage.aus) return KeyEventResult.ignored;
    if (e is KeyDownEvent) klatsch();
    return KeyEventResult.handled;
  }

  String _wort(L l) => switch (_lage) {
    _Lage.bereit => '',
    _Lage.vor => l.bunt_applaus_hoer,
    _Lage.nach when _klatscher.length > 1 => switch (_fehler[_klatscher.length - 2]!) { final f when f.abs() <= Klatschtakt.genau => l.bunt_applaus_genau, < 0 => l.bunt_applaus_frueh, _ => l.bunt_applaus_spaet },
    _Lage.nach => _klatscher.isNotEmpty ? l.bunt_applaus_weiter : (_fokus.hasPrimaryFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional ? (Eingabe.pad.value ? l.bunt_applaus_pad : l.bunt_applaus_tasten) : l.bunt_applaus_du),
    _Lage.rueck => _fehler.contains(null) ? l.bunt_applaus_fehlt : taktwort(l, Klatschtakt.daneben([for (final f in _fehler) f!])),
    _Lage.aus => taktwort(l, Klatschtakt.daneben(_alle)),
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), n = widget.takt.muster[_runde].length + 1, ich = _lage == _Lage.nach || _lage == _Lage.rueck && _klatscher.isNotEmpty;
    return LayoutBuilder(
      builder: (context, box) {
        const unten = 84.0, reihe = 70.0;
        final b = math.min(box.maxWidth, 620.0), h = (box.maxHeight - unten - reihe).clamp(130.0, b * 0.72);
        return Focus(
          focusNode: _fokus,
          canRequestFocus: _lage != _Lage.bereit && _lage != _Lage.aus,
          onKeyEvent: _taste,
          child: Semantics(
            button: _lage == _Lage.nach,
            label: l.bunt_applaus_flaeche,
            onTap: _lage == _Lage.nach ? klatsch : null,
            child: Listener(
              key: const ValueKey('applaus-flaeche'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: _lage == _Lage.nach ? (_) => klatsch() : null,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: b,
                      height: h,
                      child: Stack(
                        children: [
                          Positioned.fill(child: Buehne(hoehe: h, leer: true)),
                          Positioned.fill(
                            bottom: h * 0.1,
                            child: ClipRect(child: CustomPaint(
                              painter: Haendemaler(
                                _zeit,
                                zuletzt: () => _zuletzt,
                                kommt: () => _kommt,
                                haut: ich ? widget.haut : const Color(0xFFF6F1EA),
                                aermel: ich ? widget.aermel : const Color(0xFF2F6F73),
                                handschuh: !ich,
                              ),
                            )),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: b,
                      height: reihe,
                      child: _lage == _Lage.bereit || _lage == _Lage.aus
                          ? null
                          : CustomPaint(
                              painter: _lage == _Lage.rueck
                                  ? _Vergleich(widget.takt.zeiten(_runde), [for (final k in _klatscher) k - _klatscher.first], [null, ..._fehler], hell: MFarben.von(context).papierLeise)
                                  : _Lampen(n, _klatscher.length, farben: ich ? [const Color(0xFFFFD25E), for (final f in _fehler) if (f != null) _farbe(f)] : null),
                            ),
                    ),
                    SizedBox(
                      height: unten,
                      child: Center(
                        child: _lage == _Lage.bereit && !widget.fertig
                            ? MHaupttaste(child: MKnopf(key: const ValueKey('applaus-los'), text: l.bunt_applaus_los, gross: true, icon: Icons.play_arrow_rounded, onPressed: _los))
                            : ListenableBuilder(
                                listenable: _fokus,
                                builder: (context, _) => Text(_wort(l), key: const ValueKey('applaus-wort'), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 24, height: 1.1, color: MFarben.von(context).akzentHell)),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

const _vorKlang = 'bunt_klatsch', _nachKlang = 'bunt_klatsch_hand';

Color _farbe(int? fehler) => switch (fehler?.abs()) {
  null => const Color(0xFFFFD25E),
  <= Klatschtakt.genau => const Color(0xFF7ED491),
  <= Klatschtakt.fast => const Color(0xFFFFD25E),
  _ => const Color(0xFFE8604C),
};

/// So viele Lampen, wie geklatscht wird. Wo die Pausen sitzen, verraten sie nicht.
class _Lampen extends CustomPainter {
  const _Lampen(this.zahl, this.an, {this.farben});
  final int zahl, an;
  final List<Color>? farben;

  @override
  void paint(Canvas c, Size s) {
    final weit = math.min(52.0, s.width / zahl), r = math.min(12.0, weit * 0.3);
    for (var i = 0; i < zahl; i++) {
      final m = Offset(s.width / 2 + (i - (zahl - 1) / 2) * weit, s.height / 2), farbe = farben?.elementAtOrNull(i) ?? const Color(0xFFFFD25E);
      c.drawCircle(m, r * 1.25, Paint()..color = const Color(0xFF9C6F1E));
      if (i < an) {
        c
          ..drawCircle(m, r * 2.3, Paint()..shader = ui.Gradient.radial(m, r * 2.3, [farbe.withValues(alpha: 0.6), farbe.withValues(alpha: 0)]))
          ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m - Offset(r * 0.3, r * 0.3), r * 1.3, [Colors.white, farbe]));
      } else {
        c.drawCircle(m, r, Paint()..color = const Color(0xFF3A1B31));
      }
    }
  }

  @override
  bool shouldRepaint(_Lampen alt) => alt.an != an || alt.zahl != zahl || alt.farben != farben;
}

/// Oben, wie es sein sollte, darunter, wie es war.
class _Vergleich extends CustomPainter {
  const _Vergleich(this.soll, this.ist, this.fehler, {required this.hell});
  final List<int> soll, ist;
  final List<int?> fehler;
  final Color hell;

  @override
  void paint(Canvas c, Size s) {
    final lang = math.max(soll.last, ist.lastOrNull ?? 0), rand = s.width * 0.08, b = s.width - 2 * rand, oben = s.height * 0.27, unten = s.height * 0.73;
    double x(int ms) => rand + b * ms / lang;
    final linie = Paint()
      ..color = hell.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    c
      ..drawLine(Offset(rand, oben), Offset(rand + b, oben), linie)
      ..drawLine(Offset(rand, unten), Offset(rand + b, unten), linie);
    for (final (i, z) in soll.indexed) {
      if (i < ist.length) c.drawLine(Offset(x(z), oben), Offset(x(ist[i]), unten), Paint()..color = _farbe(fehler[i]).withValues(alpha: 0.55)..strokeWidth = 2);
      c
        ..drawCircle(Offset(x(z), oben), 8, Paint()..color = const Color(0xFFF6F1EA))
        ..drawCircle(Offset(x(z), oben), 8, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFF9C6F1E));
      if (i < ist.length) c.drawCircle(Offset(x(ist[i]), unten), 9, Paint()..color = _farbe(fehler[i]));
    }
  }

  @override
  bool shouldRepaint(_Vergleich alt) => alt.ist != ist || alt.soll != soll;
}

/// Philomenas Hände, wie sie gerade zusammenkommen.
class Klatschbild extends StatelessWidget {
  const Klatschbild({super.key});
  @override
  Widget build(BuildContext context) => AlsBild(child: ClipRect(child: CustomPaint(painter: Haendemaler.still(haut: const Color(0xFFF6F1EA), aermel: const Color(0xFF2F6F73)))));
}

/// Zwei Hände, die zusammenkommen, wenn es klatscht.
class Haendemaler extends CustomPainter {
  Haendemaler(this.zeit, {required this.zuletzt, required this.kommt, required this.haut, required this.aermel, required this.handschuh}) : super(repaint: zeit);

  /// Ein stilles Bild, mitten im Klatschen.
  Haendemaler.still({required Color haut, required Color aermel, bool handschuh = true}) : this(const AlwaysStoppedAnimation(40), zuletzt: () => 0, kommt: () => const [], haut: haut, aermel: aermel, handschuh: handschuh);
  final ValueListenable<int> zeit;
  final int Function() zuletzt;
  final List<int> Function() kommt;
  final Color haut, aermel;
  final bool handschuh;

  @override
  void paint(Canvas c, Size s) {
    final t = zeit.value, her = t - zuletzt(), hin = kommt().where((k) => k > t).firstOrNull;
    // Zusammen in dem Augenblick, danach federn sie auseinander. Kurz vor dem nächsten Mal holen sie aus.
    var auf = her < 0 ? 1.0 : Curves.easeOutBack.transform((her / 210).clamp(0.0, 1.0));
    if (hin != null && hin - t < 90) auf = math.min(auf, (hin - t) / 90);
    final k = s.height * 0.94, m = Offset(s.width / 2, s.height * 0.6);
    if (her >= 0 && her < 260) {
      final u = her / 260, p = Paint()
        ..color = const Color(0xFFFFE9B0).withValues(alpha: 1 - u)
        ..strokeWidth = k * 0.016
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 7; i++) {
        final w = -math.pi / 2 + (i - 3) * 0.42, d = Offset(math.cos(w), math.sin(w)), o = m - Offset(0, k * 0.12);
        c.drawLine(o + d * k * (0.34 + 0.1 * u), o + d * k * (0.41 + 0.14 * u), p);
      }
    }
    for (final links in [false, true]) {
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..scale(links ? k : -k, k)
        ..translate(-0.055 - 0.2 * auf, 0.02 * auf)
        ..rotate(0.32 - 0.12 * auf);
      _hand(c, links);
      c.restore();
    }
  }

  /// Eine Hand, die nach oben zeigt, der Daumen nach innen. Eine Einheit ist die Höhe der Bühne.
  void _hand(Canvas c, bool licht) {
    final tief = Color.lerp(haut, const Color(0xFF6A3A2A), handschuh ? 0.22 : 0.36)!, kante = Color.lerp(haut, const Color(0xFF2A1210), handschuh ? 0.55 : 0.68)!, hell = Color.lerp(haut, Colors.white, 0.35)!;
    Path strich(Offset a, Offset b, double d) {
      final v = b - a, l = v.distance, q = Offset(-v.dy, v.dx) / l * d / 2;
      return Path()
        ..moveTo(a.dx + q.dx, a.dy + q.dy)
        ..lineTo(b.dx + q.dx, b.dy + q.dy)
        ..arcToPoint(b - q, radius: Radius.circular(d / 2), clockwise: false)
        ..lineTo(a.dx - q.dx, a.dy - q.dy)
        ..arcToPoint(a + q, radius: Radius.circular(d / 2), clockwise: false)
        ..close();
    }

    // Ärmel und Manschette.
    final arm = Path()..addPolygon(const [Offset(-0.1, 0.2), Offset(0.085, 0.2), Offset(0.13, 0.62), Offset(-0.17, 0.62)], true);
    c
      ..drawPath(arm, Paint()..color = Color.lerp(aermel, Colors.black, 0.55)!..style = PaintingStyle.stroke..strokeWidth = 0.02)
      ..drawPath(arm, Paint()..shader = ui.Gradient.linear(const Offset(-0.15, 0), const Offset(0.12, 0), [Color.lerp(aermel, Colors.white, 0.18)!, aermel, Color.lerp(aermel, Colors.black, 0.45)!], const [0, 0.45, 1]));
    final teile = [
      // Vier Finger, der mittlere ist der längste, dann der Daumen.
      strich(const Offset(-0.075, -0.02), const Offset(-0.105, -0.2), 0.052),
      strich(const Offset(-0.03, -0.04), const Offset(-0.043, -0.265), 0.056),
      strich(const Offset(0.02, -0.04), const Offset(0.022, -0.28), 0.056),
      strich(const Offset(0.066, -0.02), const Offset(0.083, -0.24), 0.052),
      strich(const Offset(0.06, 0.11), const Offset(0.145, -0.035), 0.058),
    ];
    final ballen = Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-0.102, -0.07, 0.094, 0.19), topLeft: const Radius.circular(0.04), topRight: const Radius.circular(0.04), bottomLeft: const Radius.circular(0.085), bottomRight: const Radius.circular(0.075)));
    final rand = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.016
      ..strokeJoin = StrokeJoin.round
      ..color = kante;
    for (final p in [...teile, ballen]) {
      c.drawPath(p, rand);
    }
    final fuell = Paint()..shader = ui.Gradient.linear(const Offset(-0.12, -0.26), const Offset(0.14, 0.18), licht ? [hell, haut, tief] : [tief, haut, hell], const [0, 0.45, 1]);
    for (final p in [...teile, ballen]) {
      c.drawPath(p, fuell);
    }
    final falte = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.007
      ..color = kante.withValues(alpha: 0.45);
    c
      ..drawLine(const Offset(-0.054, -0.075), const Offset(-0.05, -0.02), falte)
      ..drawLine(const Offset(-0.004, -0.085), const Offset(-0.004, -0.025), falte)
      ..drawLine(const Offset(0.044, -0.08), const Offset(0.042, -0.02), falte)
      ..drawPath(Path()..moveTo(0.045, 0.02)..quadraticBezierTo(0.0, 0.06, 0.02, 0.15), falte);
    if (handschuh) {
      // Drei Nähte auf dem Handrücken und ein Bund.
      for (final x in const [-0.045, 0.0, 0.043]) {
        c.drawLine(Offset(x, 0.02), Offset(x * 0.8, 0.09), falte);
      }
    }
    final bund = RRect.fromRectAndRadius(const Rect.fromLTRB(-0.115, 0.165, 0.102, 0.235), const Radius.circular(0.02));
    c
      ..drawRRect(bund, rand..color = const Color(0xFF8D8378))
      ..drawRRect(bund, Paint()..color = const Color(0xFFFBF7F0))
      ..drawCircle(const Offset(0.055, 0.2), 0.012, Paint()..color = const Color(0xFFE3B346));
  }

  @override
  bool shouldRepaint(Haendemaler alt) => alt.haut != haut || alt.aermel != aermel || alt.handschuh != handschuh || alt.zeit != zeit;
}
