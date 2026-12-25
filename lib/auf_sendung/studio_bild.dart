import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../l10n/lookup.dart';
import '../ohrenzeuge/poldi.dart' show Poldi;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'stueck.dart';

/// Die Leute im Studio.
abstract final class Gesichter {
  static const _alle = {
    'poldi': Poldi.look,
    'leni': LookDef(coat: '#b8576a', skin: '#ecc6ab', hair: '#a59a90', hat: 'bun', build: 'small', outfit: 'dress', gender: 'w', clothing: 'Weinrote Strickjacke über einem geblümten Kleid', feature: 'Lachfalten, runde Brille an einer Kette'),
    'ferdl': LookDef(coat: '#4f7396', skin: '#e9c0a0', hair: '#8a5a2c', build: 'slim', gender: 'm', clothing: 'Blauer Pullunder, Hemdsärmel', feature: 'Sommersprossen, jung, glatt rasiert'),
    'brandl': LookDef(coat: '#5a4a86', skin: '#e4b896', hair: '#2a1d18', hat: 'beret', build: 'slim', outfit: 'dress', gender: 'w', clothing: 'Violettes Kostüm mit Tintenfleck', feature: 'Eckige Brille, Bleistift hinter dem Ohr'),
    'lamprecht': LookDef(coat: '#2c3038', skin: '#dcb090', hair: '#6d6a66', build: 'tall', gender: 'm', clothing: 'Dunkler Dreiteiler, Fliege', feature: 'Randlose Brille, schmaler Oberlippenbart'),
    'wessely': LookDef(coat: '#6b5236', skin: '#d9a884', hair: '#3a2c24', hat: 'fedora', build: 'broad', gender: 'm', clothing: 'Trenchcoat, Seidenschal', feature: 'Markantes Kinn, glatt rasiert'),
    'horn': LookDef(coat: '#c98b32', skin: '#f0c9ac', hair: '#a4482a', build: 'slim', outfit: 'dress', gender: 'w', clothing: 'Senfgelbe Bluse, Halstuch', feature: 'Kurze rote Locken'),
    'pichler': LookDef(coat: '#7c3f36', skin: '#dba884', hair: '#4a3a2c', hat: 'cap', build: 'small', gender: 'm', clothing: 'Rostrote Strickweste', feature: 'Buschiger Schnurrbart, rote Nase'),
    'kovacs': LookDef(coat: '#2f6b6a', skin: '#e6bb9c', hair: '#1f1a22', hat: 'cloche', build: 'normal', outfit: 'dress', gender: 'w', clothing: 'Smaragdgrünes Kleid, Perlen', feature: 'Perlenohrringe, dunkler Lippenstift'),
  };

  static LookDef von(String id) => _alle[id]!;
}

/// Studio 2 im Funkhaus: die Scheibe, dahinter Ferdl; vorn das Mikrofon und alle, die sprechen;
/// rechts die Tür mit dem roten Licht, und daneben sitzen zwei.
class Studiobild extends StatelessWidget {
  const Studiobild({super.key, required this.folge, required this.ensemble, this.spricht, this.rot = false, this.gross = true, this.poldiFehlt = false});
  final Folge folge;
  final Ensemble ensemble;

  /// Wer gerade redet.
  final String? spricht;
  final bool rot, gross, poldiFehlt;

  bool get _leni => folge.mitLeni;

  /// Als er im Herbst 1959 aus dem Archiv heraufkommt, bleibt er in der Tür stehen. Jede Woche traut er sich ein Stück weiter,
  /// einmal bis an den Tisch. In der letzten Folge sitzt er auf ihrem Sessel.
  Offset get _poldi => switch (folge.zweite ? folge.nr : 0) {
        11 || 12 => const Offset(0.893, 0.47),
        13 || 14 => const Offset(0.862, 0.58),
        17 => const Offset(0.765, 0.76),
        20 => const Offset(0.945, 0.7),
        _ => const Offset(0.83, 0.7),
      };

  List<String> get _amMikrofon {
    final spielen = {for (final r in folge.rollen.values) r.stimme};
    return [for (final s in const ['lamprecht', 'wessely', 'horn', 'pichler', 'kovacs']) if (spielen.contains(s)) s];
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight, mitte = _amMikrofon, d = math.min(h * (gross ? 0.36 : 0.44), w * (gross ? 0.132 : 0.12));
          final plaetze = <String, Offset>{
            'ferdl': const Offset(0.082, 0.335),
            'brandl': const Offset(0.2, 0.64),
            for (final (i, s) in mitte.indexed) s: Offset(0.335 + 0.4 * (mitte.length < 2 ? 0.5 : i / (mitte.length - 1)), i.isEven ? 0.5 : 0.59),
            if (_leni) 'leni': const Offset(0.93, 0.72),
            if (!poldiFehlt) 'poldi': _poldi,
          };
          return ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(MMass.r6)),
            child: Stack(
              children: [
                Positioned.fill(child: ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(painter: _StudioMaler(rot: rot, wort: L.of(context).send_auf_sendung.toUpperCase(), frei: !_leni))))),
                for (final MapEntry(key: id, value: o) in plaetze.entries)
                  Positioned(
                    left: o.dx * w - d / 2,
                    top: o.dy * h - d / 2,
                    child: _Kopf(id: id, name: ensemble.stimmen[id]!.name.text, d: d * (id == 'ferdl' ? 0.86 : 1), spricht: spricht == id),
                  ),
                const Positioned.fill(child: IgnorePointer(child: ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(painter: _MikrofonMaler()))))),
              ],
            ),
          );
        },
      );
}

class _Kopf extends StatelessWidget {
  const _Kopf({required this.id, required this.name, required this.d, required this.spricht});
  final String id, name;
  final double d;
  final bool spricht;

  @override
  Widget build(BuildContext context) {
    final look = Gesichter.von(id), f = MFarben.von(context), ruhig = MBewegung.ruhig(context);
    return Semantics(
      label: name,
      child: AnimatedScale(
        scale: spricht ? 1.24 : 1,
        duration: ruhig ? Duration.zero : const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: Container(
          width: d,
          height: d,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF1E3431), border: Border.all(color: spricht ? f.akzentHell : const Color(0xAA0A0F10), width: spricht ? 3 : 2)),
          child: OverflowBox(
            maxWidth: d * 1.16,
            maxHeight: d * 1.16,
            alignment: const Alignment(0, 0.1),
            // Nur wer spricht, bewegt sich.
            child: spricht && !ruhig ? LebendesPortrait(look: look, size: d * 1.16, spricht: true, stimmung: PortraitStimmung.freundlich) : RepaintBoundary(child: Portrait(look: look, size: d * 1.16, background: false)),
          ),
        ),
      ),
    );
  }
}

class _StudioMaler extends CustomPainter {
  const _StudioMaler({required this.rot, required this.wort, required this.frei});
  final bool rot, frei;
  final String wort;

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    Paint f(Color x) => Paint()..color = x;
    Paint v(Rect r, List<Color> x) => Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: x).createShader(r);
    final wand = Rect.fromLTRB(0, 0, w, h * 0.8);
    c
      ..drawRect(wand, v(wand, rot ? const [Color(0xFF2C2A2C), Color(0xFF43302C)] : const [Color(0xFF24403D), Color(0xFF3B5A50)]))
      ..drawRect(Rect.fromLTRB(0, h * 0.8, w, h), v(Rect.fromLTRB(0, h * 0.8, w, h), const [Color(0xFF7A4E2E), Color(0xFF3E2414)]));
    // Schallschluckende Polster, abgesteppt.
    final naht = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 1.4;
    final feld = h * 0.16;
    for (var y = 0.0; y < h * 0.62; y += feld) {
      for (var x = -feld; x < w + feld; x += feld) {
        final o = ((y / feld).round().isOdd ? feld / 2 : 0.0) + x;
        c
          ..drawLine(Offset(o, y), Offset(o + feld / 2, y + feld), naht)
          ..drawLine(Offset(o + feld, y), Offset(o + feld / 2, y + feld), naht)
          ..drawCircle(Offset(o + feld / 2, y + feld), 1.8, f(const Color(0x55FFE3B0)));
      }
    }
    // Holz bis zur Hüfte.
    final holz = Rect.fromLTRB(0, h * 0.62, w, h * 0.8);
    c.drawRect(holz, v(holz, const [Color(0xFF8A5630), Color(0xFF5A341A)]));
    for (var x = 0.0; x < w; x += h * 0.22) {
      c.drawRect(Rect.fromLTRB(x + 5, h * 0.65, x + h * 0.22 - 5, h * 0.775), Paint()
        ..color = const Color(0x55301808)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6);
    }
    // Die Scheibe zur Regie: dahinter ist es warm.
    final scheibe = Rect.fromLTRB(w * 0.018, h * 0.1, w * 0.265, h * 0.56);
    c
      ..drawRRect(RRect.fromRectAndRadius(scheibe.inflate(5), const Radius.circular(6)), f(const Color(0xFF2A170C)))
      ..drawRect(scheibe, v(scheibe, const [Color(0xFFB9813E), Color(0xFF6B4522)]));
    final pult = Rect.fromLTRB(scheibe.left + scheibe.width * 0.5, scheibe.top + scheibe.height * 0.16, scheibe.right - 6, scheibe.bottom - scheibe.height * 0.18);
    c.drawRect(pult, f(const Color(0xFF39424B)));
    for (final x in const [0.27, 0.73]) {
      final o = Offset(pult.left + pult.width * x, pult.top + pult.height * 0.36), r = pult.width * 0.19;
      c
        ..drawCircle(o, r, f(const Color(0xFF1B1418)))
        ..drawCircle(o, r * 0.72, f(const Color(0xFFB07A44)))
        ..drawCircle(o, r * 0.26, f(const Color(0xFFE9EEF2)));
    }
    for (var i = 0; i < 6; i++) {
      final x = pult.left + pult.width * (0.14 + 0.145 * i);
      c.drawCircle(Offset(x, pult.bottom - pult.height * 0.17), 2.2, f(i == 2 && rot ? const Color(0xFFFF5A3C) : const Color(0xFFE9DCC0)));
    }
    c
      ..drawPath(Path()
        ..moveTo(scheibe.left + scheibe.width * 0.62, scheibe.top)
        ..lineTo(scheibe.left + scheibe.width * 0.82, scheibe.top)
        ..lineTo(scheibe.left + scheibe.width * 0.42, scheibe.bottom)
        ..lineTo(scheibe.left + scheibe.width * 0.22, scheibe.bottom)
        ..close(), f(const Color(0x1AFFFFFF)))
      ..drawRect(Rect.fromLTRB(scheibe.left, scheibe.bottom - 5, scheibe.right, scheibe.bottom), f(const Color(0xFF3A2010)));

    // Die Uhr.
    final uhr = Offset(w * 0.33, h * 0.2), ur = h * 0.085;
    c
      ..drawCircle(uhr, ur + 3, f(const Color(0xFF2A170C)))
      ..drawCircle(uhr, ur, f(const Color(0xFFF7F1E0)));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawLine(uhr + Offset(math.cos(a), math.sin(a)) * ur * 0.78, uhr + Offset(math.cos(a), math.sin(a)) * ur * 0.92, naht..color = const Color(0xFF2A211B));
    }
    c
      ..drawLine(uhr, uhr + Offset(-ur * 0.44, ur * 0.02), Paint()
        ..color = const Color(0xFF2A211B)
        ..strokeWidth = 2.6)
      ..drawLine(uhr, uhr + Offset(0, -ur * 0.7), Paint()
        ..color = const Color(0xFF2A211B)
        ..strokeWidth = 1.8);

    // Die Tür und das Licht darüber.
    final tuer = Rect.fromLTRB(w * 0.84, h * 0.26, w * 0.95, h * 0.8);
    c
      ..drawRect(tuer.inflate(4), f(const Color(0xFF2A170C)))
      ..drawRect(tuer, v(tuer, const [Color(0xFF6E4322), Color(0xFF4A2A14)]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(tuer.left + tuer.width * 0.26, tuer.top + h * 0.05, tuer.right - tuer.width * 0.26, tuer.top + h * 0.17), const Radius.circular(4)), f(const Color(0xFF1B2A2A)))
      ..drawCircle(Offset(tuer.left + tuer.width * 0.14, tuer.top + tuer.height * 0.52), 3, f(const Color(0xFFDFAE4C)));
    final lampe = Rect.fromCenter(center: Offset(w * 0.86, h * 0.13), width: math.max(w * 0.2, 88), height: math.max(h * 0.13, 20));
    if (rot) {
      c.drawRect(Rect.fromLTRB(w * 0.4, 0, w, h * 0.7), Paint()..shader = RadialGradient(center: Alignment.center, radius: 0.62, colors: const [Color(0x66FF4A2C), Color(0x00FF4A2C)]).createShader(Rect.fromCenter(center: lampe.center, width: w * 0.62, height: h * 1.1)));
    }
    c
      ..drawRRect(RRect.fromRectAndRadius(lampe.inflate(3), const Radius.circular(7)), f(const Color(0xFF1A1210)))
      ..drawRRect(RRect.fromRectAndRadius(lampe, const Radius.circular(5)), v(lampe, rot ? const [Color(0xFFFF7A5A), Color(0xFFD6281A)] : const [Color(0xFF5A2A26), Color(0xFF3A1A18)]));
    final t = TextPainter(text: TextSpan(text: wort, style: TextStyle(fontFamily: 'Plakat', fontSize: lampe.height * 0.62, letterSpacing: 1.2, fontWeight: FontWeight.w700, color: rot ? const Color(0xFFFFFFFF) : const Color(0xFF9A6A62))), textDirection: TextDirection.ltr, maxLines: 1)..layout();
    final eng = math.min(1.0, (lampe.width - 10) / t.width);
    c
      ..save()
      ..translate(lampe.center.dx, lampe.center.dy)
      ..scale(eng);
    t.paint(c, Offset(-t.width / 2, -t.height / 2));
    c.restore();
    t.dispose();

    if (frei) {
      // Ihr Sessel. Das Strickzeug liegt noch darauf.
      final s = Rect.fromLTRB(w * 0.905, h * 0.56, w * 0.985, h * 0.94);
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(s.left, s.top, s.right, s.top + s.height * 0.62), const Radius.circular(8)), f(const Color(0xFF7E3A44)))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(s.left - 3, s.top + s.height * 0.5, s.right + 3, s.top + s.height * 0.72), const Radius.circular(6)), f(const Color(0xFF9A4A56)))
        ..drawRect(Rect.fromLTRB(s.left + 3, s.top + s.height * 0.72, s.left + 7, s.bottom), f(const Color(0xFF3A2010)))
        ..drawRect(Rect.fromLTRB(s.right - 7, s.top + s.height * 0.72, s.right - 3, s.bottom), f(const Color(0xFF3A2010)))
        ..drawCircle(Offset(s.center.dx, s.top + s.height * 0.46), s.width * 0.17, f(const Color(0xFFE0B45A)))
        ..drawLine(Offset(s.center.dx - s.width * 0.26, s.top + s.height * 0.28), Offset(s.center.dx + s.width * 0.14, s.top + s.height * 0.5), Paint()
          ..color = const Color(0xFFE9EEF2)
          ..strokeWidth = 1.6);
    }
  }

  @override
  bool shouldRepaint(_StudioMaler alt) => alt.rot != rot || alt.wort != wort || alt.frei != frei;
}

/// Das Mikrofon steht vor allen, die sprechen.
class _MikrofonMaler extends CustomPainter {
  const _MikrofonMaler();

  @override
  void paint(Canvas c, Size size) {
    final h = size.height, x = size.width * 0.535, kopf = Rect.fromCenter(center: Offset(x, h * 0.8), width: h * 0.115, height: h * 0.19);
    c
      ..drawOval(Rect.fromCenter(center: Offset(x, h * 0.965), width: h * 0.26, height: h * 0.05), Paint()..color = const Color(0xFF1B2024))
      ..drawLine(Offset(x, h * 0.965), kopf.center, Paint()
        ..color = const Color(0xFF8E9AA6)
        ..strokeWidth = h * 0.02)
      ..drawRRect(RRect.fromRectAndRadius(kopf.inflate(h * 0.008), Radius.circular(h * 0.066)), Paint()..color = const Color(0xFF1B2024))
      ..drawRRect(RRect.fromRectAndRadius(kopf, Radius.circular(h * 0.058)), Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF2F5F7), Color(0xFF7A8590)]).createShader(kopf));
    for (var i = -3; i <= 3; i++) {
      final y = kopf.center.dy + i * h * 0.021, b = kopf.width * (i.abs() == 3 ? 0.3 : 0.4);
      c.drawLine(Offset(x - b, y), Offset(x + b, y), Paint()
        ..color = const Color(0xAA2A3138)
        ..strokeWidth = math.max(1, h * 0.005));
    }
  }

  @override
  bool shouldRepaint(_MikrofonMaler alt) => false;
}
