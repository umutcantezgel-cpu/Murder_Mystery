import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/klang.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'ansagerin.dart';
import 'vorrat.dart';

const _gold = Color(0xFFE3B346), _goldTief = Color(0xFF9C6F1E), _dunkel = Color(0xFF330B25);
const _falten = [_dunkel, Color(0xFF7A2859), Color(0xFFAA4F83), Color(0xFF6A2149), _dunkel], _stellen = [0.0, 0.36, 0.5, 0.68, 1.0];

/// Samt in Falten, unten mit goldenem Saum und Fransen.
void maleSamt(Canvas c, Rect r, {double falte = 46, bool saum = true}) {
  c
    ..save()
    ..clipRect(r)
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(r.left, 0), Offset(r.left + falte, 0), _falten, _stellen, TileMode.repeated))
    // Keine zwei Falten hängen gleich.
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(r.left, 0), Offset(r.left + falte * 2.7, 0), const [Color(0x00000000), Color(0x5C000000), Color(0x00000000)], const [0, 0.5, 1], TileMode.repeated))
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(r.left, 0), Offset(r.left + falte * 4.3, 0), const [Color(0x00FFFFFF), Color(0x1AFFC9E4), Color(0x00FFFFFF)], const [0.2, 0.5, 0.8], TileMode.repeated))
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xB3100309), Color(0x00000000), Color(0x00000000), Color(0x80100309)], const [0, 0.3, 0.75, 1]));
  if (saum) {
    final h = falte * 0.22, y = r.bottom - h * 1.9;
    c.drawRect(Rect.fromLTWH(r.left, y, r.width, h), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + h), const [Color(0xFFF7D27A), _goldTief]));
    _fransen(c, r.left, r.right, y + h, h * 0.9, falte * 0.1);
  }
  c.restore();
}

void _fransen(Canvas c, double von, double bis, double y, double laenge, double abstand) {
  final p = Paint()
    ..color = _gold
    ..strokeWidth = math.max(1, abstand * 0.45);
  for (var x = von; x < bis; x += abstand) {
    c.drawLine(Offset(x, y), Offset(x, y + laenge), p);
  }
}

/// Die Schabracke: Bögen aus Samt über der ganzen Breite.
void _schabracke(Canvas c, double breite, double hoehe) {
  final n = math.max(3, (breite / (hoehe * 2.1)).round()), b = breite / n;
  for (var i = 0; i < n; i++) {
    final bogen = Path()
      ..moveTo(i * b, 0)
      ..lineTo((i + 1) * b, 0)
      ..lineTo((i + 1) * b, hoehe * 0.45)
      ..quadraticBezierTo((i + 0.5) * b, hoehe * 1.35, i * b, hoehe * 0.45)
      ..close();
    c
      ..drawPath(bogen.shift(Offset(0, hoehe * 0.09)), Paint()..color = const Color(0x73000000))
      ..drawPath(bogen, Paint()..shader = ui.Gradient.radial(Offset((i + 0.5) * b, hoehe * 0.1), b * 0.62, const [Color(0xFFB9588F), Color(0xFF7A2859), Color(0xFF4A1335)], const [0, 0.55, 1]))
      ..drawPath(
        Path()
          ..moveTo(i * b, hoehe * 0.45)
          ..quadraticBezierTo((i + 0.5) * b, hoehe * 1.35, (i + 1) * b, hoehe * 0.45),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = hoehe * 0.075
          ..color = _gold,
      );
    if (i > 0) {
      c
        ..drawLine(Offset(i * b, hoehe * 0.45), Offset(i * b, hoehe * 0.82), Paint()..color = _gold..strokeWidth = hoehe * 0.05)
        ..drawOval(Rect.fromCenter(center: Offset(i * b, hoehe * 0.88), width: hoehe * 0.17, height: hoehe * 0.26), Paint()..color = _gold);
    }
  }
}

/// Die kleine Bühne über jeder Ansage: Der Vorhang ist zu, davor steht Philomena Samt im Licht.
class Buehne extends StatelessWidget {
  const Buehne({super.key, required this.hoehe, this.leer = false, this.ansagerin, this.look = philomena, this.wer = 'philomena'});
  final double hoehe;

  /// Wer im Licht steht, und seine Kennung unter den Stimmen.
  final LookDef look;
  final String wer;

  /// Nur Vorhang und Rampe, für Bilder ohne die Ansagerin.
  final bool leer;

  /// Solange sie redet, bewegt sich der Mund.
  final Ansagerin? ansagerin;

  Widget _bild(bool redet) {
    final stoff = SizedBox.expand(child: CustomPaint(painter: const _Buehnenmaler())), rampe = SizedBox.expand(child: CustomPaint(painter: Rampenmaler(mikrofon: !leer)));
    final wer = leer
        ? null
        : Positioned(
            left: 0,
            right: 0,
            bottom: hoehe * 0.085,
            child: Center(child: redet ? LebendesPortrait(look: look, size: hoehe * 0.72, spricht: true, stimmung: PortraitStimmung.freundlich) : Portrait(look: look, size: hoehe * 0.72, background: false, stimmung: PortraitStimmung.freundlich)),
          );
    final alles = SizedBox(
      height: hoehe,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MMass.r6),
        child: Stack(children: [Positioned.fill(child: redet ? AlsBild(child: stoff) : stoff), ?wer, Positioned.fill(child: redet ? AlsBild(child: rampe) : rampe)]),
      ),
    );
    // Still ist die ganze Bühne ein Bild; redet sie, sind es nur Stoff und Rampe.
    return redet ? alles : AlsBild(child: alles);
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (ansagerin) {
      final a? => ListenableBuilder(listenable: a, builder: (_, _) => _bild(a.redet && (a.wer ?? wer) == wer)),
      null => _bild(false),
    },
  );
}

/// Ein Bild, das ein Stück vortritt, solange seine Person zu hören ist.
class Redebild extends StatelessWidget {
  const Redebild({super.key, required this.ansagerin, required this.wer, required this.child});
  final Ansagerin? ansagerin;
  final String wer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final a = ansagerin, akzent = MFarben.von(context).akzent;
    if (a == null) return child;
    return ListenableBuilder(
      listenable: a,
      builder: (_, kind) {
        final an = a.redet && a.wer == wer;
        return AnimatedScale(
          scale: an ? 1.07 : 1,
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: an ? Border.all(color: akzent, width: 3.5) : null),
            child: kind,
          ),
        );
      },
      child: child,
    );
  }
}

class _Buehnenmaler extends CustomPainter {
  const _Buehnenmaler();

  @override
  void paint(Canvas c, Size s) {
    final h = s.height, licht = Offset(s.width / 2, h * 0.56);
    maleSamt(c, Offset.zero & s, falte: h * 0.17, saum: false);
    // Der Lichtkegel auf dem Stoff.
    c
      ..drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.radial(licht, h * 0.95, const [Color(0x00000000), Color(0x00000000), Color(0xA6090206)], const [0, 0.42, 1]))
      ..drawCircle(licht, h * 0.47, Paint()..shader = ui.Gradient.radial(licht, h * 0.47, const [Color(0x8CFFE9B8), Color(0x59FFDD9A), Color(0x33FFD27F)], const [0, 0.8, 1]))
      ..drawCircle(
        licht,
        h * 0.47,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x59FFF0CC),
      );
    _schabracke(c, s.width, h * 0.17);
  }

  @override
  bool shouldRepaint(_Buehnenmaler alt) => false;
}

/// Alles vor der Ansagerin: das Mikrofon und die Lampen an der Rampe.
class Rampenmaler extends CustomPainter {
  const Rampenmaler({this.mikrofon = true});
  final bool mikrofon;

  @override
  void paint(Canvas c, Size s) {
    final h = s.height, boden = h * 0.87;
    if (mikrofon) _mikrofon(c, h, Offset(s.width / 2 + h * 0.27, h * 0.52));
    // Die Rampe: Holz, davor Lampen in Muscheln.
    c
      ..drawRect(Rect.fromLTWH(0, boden, s.width, h - boden), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, h), const [Color(0xFF8A5230), Color(0xFF3B1F12)]))
      ..drawRect(Rect.fromLTWH(0, boden, s.width, h * 0.012), Paint()..color = const Color(0xFFE0A562));
    final n = math.max(4, (s.width / (h * 0.27)).round());
    for (var i = 0; i < n; i++) {
      final x = s.width * (i + 0.5) / n, o = Offset(x, boden + h * 0.065);
      c
        ..drawCircle(o, h * 0.2, Paint()..shader = ui.Gradient.radial(o, h * 0.2, const [Color(0x73FFD98A), Color(0x00FFD98A)]))
        ..drawArc(Rect.fromCircle(center: o, radius: h * 0.05), math.pi, math.pi, true, Paint()..color = const Color(0xFFFFF0C4))
        ..drawArc(Rect.fromCircle(center: o, radius: h * 0.062), 0, math.pi, true, Paint()..color = _goldTief)
        ..drawRect(Rect.fromLTWH(x - h * 0.066, o.dy - h * 0.006, h * 0.132, h * 0.014), Paint()..color = _gold);
    }
  }

  /// Steht leicht schräg vor ihr.
  static void _mikrofon(Canvas c, double h, Offset m) {
    c
      ..drawLine(m + Offset(h * 0.012, h * 0.06), Offset(m.dx + h * 0.06, h), Paint()..color = const Color(0xFF2A2023)..strokeWidth = h * 0.024)
      ..drawLine(m + Offset(h * 0.008, h * 0.06), Offset(m.dx + h * 0.056, h), Paint()..color = const Color(0xFFB9A7A0)..strokeWidth = h * 0.007);
    final kopf = Rect.fromCenter(center: m, width: h * 0.105, height: h * 0.15);
    c.drawRRect(RRect.fromRectAndRadius(kopf, Radius.circular(h * 0.05)), Paint()..shader = ui.Gradient.linear(kopf.centerLeft, kopf.centerRight, const [Color(0xFF6D6266), Color(0xFFF1E9E4), Color(0xFF8B7E80)], const [0, 0.4, 1]));
    final gitter = Paint()
      ..color = const Color(0x80241A1D)
      ..strokeWidth = h * 0.006;
    for (var i = 1; i < 6; i++) {
      final y = kopf.top + kopf.height * i / 6;
      c.drawLine(Offset(kopf.left + h * 0.012, y), Offset(kopf.right - h * 0.012, y), gitter);
    }
    c.drawRect(Rect.fromLTWH(kopf.left - h * 0.004, m.dy - h * 0.012, kopf.width + h * 0.008, h * 0.024), Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(Rampenmaler alt) => alt.mikrofon != mikrofon;
}

/// Was Philomena sagt, auf einer Karte mit Zipfel nach oben.
class Ansagekarte extends StatelessWidget {
  const Ansagekarte(this.text, {super.key, this.zipfel = true, this.groesse});
  final String text;

  /// Schriftgröße, wenn die Karte auf der großen Leinwand steht.
  final double? groesse;
  final bool zipfel;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    return CustomPaint(
      painter: _Kartenmaler(zipfel),
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, zipfel ? 26 : 14, 18, 16),
        child: Text(text, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: groesse ?? (breit ? 23 : 18.5), height: 1.32, color: MDruck.tinte)),
      ),
    );
  }
}

class _Kartenmaler extends CustomPainter {
  const _Kartenmaler(this.zipfel);
  final bool zipfel;

  @override
  void paint(Canvas c, Size s) {
    final oben = zipfel ? 12.0 : 0.0, form = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0, oben, s.width, s.height), const Radius.circular(3)));
    if (zipfel) {
      form.addPolygon([Offset(s.width / 2 - 15, oben + 1), Offset(s.width / 2 + 3, 0), Offset(s.width / 2 + 15, oben + 1)], true);
    }
    c
      ..drawPath(form.shift(const Offset(0, 4)), Paint()..color = const Color(0x66000000))
      ..drawPath(form, Paint()..color = MDruck.karteikarte);
  }

  @override
  bool shouldRepaint(_Kartenmaler alt) => alt.zipfel != zipfel;
}

/// Sobald sich [akt] ändert, geht über [child] der Vorhang auf.
class Vorhangwechsel extends StatefulWidget {
  const Vorhangwechsel({super.key, required this.akt, required this.child});

  /// `null`: Hier fällt kein Vorhang.
  final Object? akt;
  final Widget child;

  static const dauer = Duration(milliseconds: 1500);

  @override
  State<Vorhangwechsel> createState() => _VorhangwechselState();
}

class _VorhangwechselState extends State<Vorhangwechsel> with SingleTickerProviderStateMixin {
  late final _zug = AnimationController(vsync: this, duration: Vorhangwechsel.dauer, value: 1);

  @override
  void didUpdateWidget(Vorhangwechsel alt) {
    super.didUpdateWidget(alt);
    if (widget.akt == null || widget.akt == alt.akt || MediaQuery.disableAnimationsOf(context)) return;
    Klang.instanz.spiele('vorhang', laut: 0.8);
    _zug.forward(from: 0);
  }

  @override
  void dispose() {
    _zug.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final b = box.maxWidth / 2 + 2, h = box.maxHeight;
      Widget haelfte(bool links) => AlsBild(child: CustomPaint(size: Size(b, h), painter: _Haelfte(links)));
      final l = haelfte(true), r = haelfte(false);
      return Stack(
        children: [
          Positioned.fill(child: widget.child),
          AnimatedBuilder(
            animation: _zug,
            builder: (context, _) {
              if (_zug.value >= 1) return const SizedBox.shrink();
              // Einen Augenblick bleibt er zu, dann rafft er sich zur Seite.
              final t = Curves.easeInOutCubic.transform(((_zug.value - 0.22) / 0.78).clamp(0, 1));
              return Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned(left: -b * t * 0.62, top: 0, width: b, height: h, child: Transform.scale(scaleX: 1 - 0.4 * t, alignment: Alignment.centerLeft, child: l)),
                      Positioned(right: -b * t * 0.62, top: 0, width: b, height: h, child: Transform.scale(scaleX: 1 - 0.4 * t, alignment: Alignment.centerRight, child: r)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
    },
  );
}

class _Haelfte extends CustomPainter {
  const _Haelfte(this.links);
  final bool links;

  @override
  void paint(Canvas c, Size s) {
    maleSamt(c, Offset.zero & s, falte: math.max(44, s.width * 0.14));
    final rand = links ? s.width : 0.0, nach = links ? s.width - 26 : 26.0;
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset(rand, 0), Offset(nach, 0), const [Color(0x99000000), Color(0x00000000)]));
  }

  @override
  bool shouldRepaint(_Haelfte alt) => false;
}
