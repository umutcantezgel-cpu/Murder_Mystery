import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../zwischen.dart';

/// Zehntelsekunden, so wie man sie in der Sprache schreibt.
String sekundenwort(L l, int ms) {
  final s = (ms / 1000).toStringAsFixed(1);
  return l.localeName.startsWith('de') ? s.replaceAll('.', ',') : s;
}

/// „0,4 s zu früh“
String abweichung(L l, int ms) => ms.abs() < 50 ? l.bunt_zwoelf_genau : (ms < 0 ? l.bunt_zwoelf_frueh : l.bunt_zwoelf_spaet)(sekundenwort(l, ms.abs()));

/// Die Bahnhofsuhr: Der Zeiger läuft an, dann geht das Licht aus, und man tippt nach Gefühl.
class Zwoelfuhr extends StatefulWidget {
  const Zwoelfuhr({super.key, required this.umlauf, required this.onAntwort, required this.fertig});
  final Umlauf umlauf;

  /// Millisekunden daneben, zu früh ist kleiner als null.
  final ValueChanged<int> onAntwort;
  final bool fertig;

  @override
  State<Zwoelfuhr> createState() => ZwoelfuhrState();
}

class ZwoelfuhrState extends State<Zwoelfuhr> with SingleTickerProviderStateMixin {
  late final Ticker _uhr = createTicker(_weiter);
  final _wo = ValueNotifier<double>(0);
  Duration _seit = Duration.zero;
  bool _dunkel = false;

  @override
  void dispose() {
    _uhr.dispose();
    _wo.dispose();
    super.dispose();
  }

  void _weiter(Duration seit) {
    _seit = seit;
    final anteil = seit.inMicroseconds / 1e6 / widget.umlauf.sekunden;
    if (!_dunkel) {
      _wo.value = math.min(anteil, Umlauf.sichtbar);
      if (anteil >= Umlauf.sichtbar) {
        Klang.instanz.spiele('lampen_aus', laut: 0.8);
        setState(() => _dunkel = true);
      }
    }
    // Nach zwei Umläufen hat es jemand verschlafen.
    if (anteil >= 2) _jetzt();
  }

  void _los() {
    Klang.instanz.spiele('ding_pendel');
    unawaited(_uhr.start());
    setState(() {});
  }

  void _jetzt() {
    if (!_uhr.isActive) return;
    _uhr.stop();
    Klang.instanz.spiele('tisch_glocke', laut: 0.8);
    setState(() {});
    widget.onAntwort(_seit.inMilliseconds - (widget.umlauf.sekunden * 1000).round());
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), laeuft = _uhr.isActive, breit = MRahmen.doppelseite(context);
    return LayoutBuilder(
      builder: (context, box) {
        const knopf = 84.0;
        final d = math.max(150.0, math.min(math.min(box.maxWidth, 480.0), box.maxHeight - knopf));
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                excludeFromSemantics: true,
                onTapDown: laeuft ? (_) => _jetzt() : null,
                child: SizedBox.square(
                  dimension: d,
                  child: Stack(
                    children: [
                      const Positioned.fill(child: AlsBild(child: CustomPaint(painter: Zifferblatt()))),
                      Positioned.fill(child: CustomPaint(painter: _Zeiger(_wo))),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 260),
                            opacity: _dunkel || widget.fertig ? 1 : 0,
                            child: const CustomPaint(painter: _Dunkel()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: knopf,
                child: Center(
                  child: widget.fertig || _dunkel && !laeuft
                      ? null
                      : laeuft
                      ? SizedBox(width: math.min(d, breit ? 360 : 320), child: MKnopf(key: const ValueKey('zwoelf-jetzt'), text: l.bunt_zwoelf_jetzt, gross: true, icon: Icons.touch_app_rounded, onPressed: _jetzt))
                      : MHaupttaste(child: MKnopf(key: const ValueKey('zwoelf-los'), text: l.bunt_zwoelf_los, gross: true, icon: Icons.play_arrow_rounded, onPressed: _los)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Alle Zeiger auf einem Zifferblatt: wo jeder Tipp gelandet wäre.
class Zeigerblatt extends StatelessWidget {
  const Zeigerblatt({super.key, required this.umlauf, required this.zeiger});
  final Umlauf umlauf;

  /// Farbe und Abweichung, die Besten zuletzt, damit sie oben liegen.
  final List<(Color, int)> zeiger;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: SizedBox.square(
        dimension: math.min(box.maxWidth, 300),
        child: AlsBild(
          child: CustomPaint(
            painter: const Zifferblatt(),
            foregroundPainter: _AlleZeiger([for (final (farbe, ms) in zeiger) (farbe, ms / 1000 / umlauf.sekunden)]),
          ),
        ),
      ),
    ),
  );
}

void _zeiger(Canvas c, Offset m, double r, double anteil, Color farbe) {
  c
    ..save()
    ..translate(m.dx, m.dy)
    ..rotate(anteil * math.pi * 2);
  final form = Path()
    ..moveTo(-r * 0.035, r * 0.2)
    ..lineTo(-r * 0.022, -r * 0.62)
    ..lineTo(0, -r * 0.8)
    ..lineTo(r * 0.022, -r * 0.62)
    ..lineTo(r * 0.035, r * 0.2)
    ..close();
  c
    ..drawPath(form.shift(Offset(r * 0.015, r * 0.02)), Paint()..color = const Color(0x55000000))
    ..drawPath(form, Paint()..color = farbe)
    ..restore();
}

class _Zeiger extends CustomPainter {
  _Zeiger(this.wo) : super(repaint: wo);
  final ValueNotifier<double> wo;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.shortestSide / 2;
    _zeiger(c, m, r, wo.value, MDruck.rot);
    c
      ..drawCircle(m, r * 0.07, Paint()..color = const Color(0xFF2A2023))
      ..drawCircle(m, r * 0.035, Paint()..color = const Color(0xFFE3B346));
  }

  @override
  bool shouldRepaint(_Zeiger alt) => alt.wo != wo;
}

class _AlleZeiger extends CustomPainter {
  const _AlleZeiger(this.zeiger);
  final List<(Color, double)> zeiger;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.shortestSide / 2;
    for (final (farbe, anteil) in zeiger) {
      _zeiger(c, m, r, anteil, Color.lerp(farbe, Colors.black, 0.18)!);
    }
    c
      ..drawCircle(m, r * 0.07, Paint()..color = const Color(0xFF2A2023))
      ..drawCircle(m, r * 0.035, Paint()..color = const Color(0xFFE3B346));
  }

  @override
  bool shouldRepaint(_AlleZeiger alt) => true;
}

/// Eine Bahnhofsuhr, nur mit der Zwölf.
class Zifferblatt extends CustomPainter {
  const Zifferblatt();

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.shortestSide / 2 * 0.97;
    c
      ..drawCircle(m + Offset(0, r * 0.02), r, Paint()..color = const Color(0x80000000))
      ..drawCircle(m, r * 0.99, Paint()..shader = ui.Gradient.linear(m - Offset(r, r), m + Offset(r, r), const [Color(0xFFF2CF7B), Color(0xFF9C6F1E), Color(0xFFE3B346), Color(0xFF6B4A12)], const [0, 0.4, 0.7, 1]))
      ..drawCircle(m, r * 0.9, Paint()..color = const Color(0xFF2A2023))
      ..drawCircle(m, r * 0.87, Paint()..shader = ui.Gradient.radial(m - Offset(r * 0.25, r * 0.3), r * 1.4, const [Color(0xFFFFFAEB), Color(0xFFF0E3C4), Color(0xFFCDB98E)], const [0, 0.55, 1]));
    for (var i = 0; i < 60; i++) {
      final stunde = i % 5 == 0, w = i * math.pi / 30, richtung = Offset(math.sin(w), -math.cos(w));
      if (i == 0) continue;
      c.drawLine(
        m + richtung * r * (stunde ? 0.68 : 0.77),
        m + richtung * r * 0.82,
        Paint()
          ..color = MDruck.tinte
          ..strokeWidth = r * (stunde ? 0.035 : 0.011),
      );
    }
    final t = TextPainter(text: TextSpan(text: '12', style: MRohSchrift.titel.copyWith(fontSize: r * 0.3, height: 1, color: MDruck.rot)), textDirection: TextDirection.ltr)..layout();
    t
      ..paint(c, m - Offset(t.width / 2, r * 0.84))
      ..dispose();
  }

  @override
  bool shouldRepaint(Zifferblatt alt) => false;
}

/// Licht aus: Vom Blatt bleibt nur der Rand.
class _Dunkel extends CustomPainter {
  const _Dunkel();

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.shortestSide / 2 * 0.97;
    c
      ..drawCircle(m, r * 1.005, Paint()..color = const Color(0xFF150C17))
      ..drawCircle(
        m,
        r * 0.94,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.02
          ..color = const Color(0x66E3B346),
      );
    final t = TextPainter(text: TextSpan(text: '?', style: MRohSchrift.titel.copyWith(fontSize: r * 0.9, height: 1, color: const Color(0x40FFE9B0))), textDirection: TextDirection.ltr)..layout();
    t
      ..paint(c, m - Offset(t.width / 2, t.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_Dunkel alt) => false;
}
