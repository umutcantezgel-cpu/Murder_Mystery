import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../geschichte/schattenriss.dart';
import '../handgriffe/rahmen.dart' show FundBild;
import '../stil/stil.dart';
import 'bausteine.dart';
import 'fundbilder.dart';
import 'kapitel.dart';

const kartenPapier = Color(0xFFF3ECDD);
const _tinte = Color(0xFF211B17), _tinteLeise = Color(0xFF5B5047);

// Ohne geerbte Abstände, damit die Karten genau so hoch werden wie vorher gemessen.
TextStyle get _titelStil => TextStyle(inherit: false, textBaseline: TextBaseline.alphabetic, fontFamily: MSchriftFamilie.maschine, fontSize: 15.5, height: 1.16, fontWeight: FontWeight.w700, color: _tinte);
/// Der Titel wird so klein, dass kein Wort in der Mitte bricht.
TextStyle _titel(String text, double weit, TextScaler skala) {
  var breit = 0.0;
  for (final wort in text.split(' ')) {
    final p = TextPainter(text: TextSpan(text: wort, style: _titelStil), textDirection: TextDirection.ltr, textScaler: skala)..layout();
    if (p.width > breit) breit = p.width;
    p.dispose();
  }
  return breit <= weit ? _titelStil : _titelStil.copyWith(fontSize: (_titelStil.fontSize! * weit / breit - 0.2).clamp(9.5, _titelStil.fontSize!));
}

TextStyle get _textStil => TextStyle(inherit: false, textBaseline: TextBaseline.alphabetic, fontFamily: MSchriftFamilie.maschine, fontSize: 13, height: 1.2, fontWeight: FontWeight.w500, color: _tinteLeise);
TextStyle get _unterStil => _textStil.copyWith(fontSize: 12);

/// Worauf ein Fakt steht: Fotopapier, Zettel oder das schräge Rot eines Gedankens.
class Beweispapier extends StatelessWidget {
  const Beweispapier({super.key, required this.art, required this.hell, required this.child});
  final FaktArt art;
  final bool hell;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final schatten = [
      BoxShadow(color: Colors.black.withValues(alpha: hell ? 0.62 : 0.5), blurRadius: hell ? 18 : 8, offset: Offset(2, hell ? 9 : 5)),
      if (hell) BoxShadow(color: f.signal, spreadRadius: 2.5),
    ];
    return AnimatedContainer(
      duration: MBewegung.schnell(context),
      decoration: art == FaktArt.gedanke
          ? ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 10), shadows: schatten)
          : BoxDecoration(color: art == FaktArt.ding ? Colors.white : kartenPapier, boxShadow: schatten),
      child: child,
    );
  }
}

/// Was auf der Karte eines Fakts steht: ein Foto, eine Aussage, ein Schriftstück oder ein Gedanke.
/// An der Fallwand hängt sie an der Nadel, beim Vorlegen liegt sie in der Hand.
class Beweiskarte extends StatelessWidget {
  const Beweiskarte(this.fakt, {super.key, this.unter, this.wer, required this.nummer});
  final Fakt fakt;

  /// Wo es gefunden wurde.
  final String? unter;

  /// Wer es gesagt hat.
  final Sprecher? wer;

  /// Steht auf dem Schild, wenn es keine Zeichnung gibt.
  final int nummer;

  static const breite = 156.0;

  /// So hoch wird die Karte, wenn nichts abgeschnitten werden soll.
  static double hoehe(Fakt f, String? unter, TextScaler skala) {
    double text(String t, TextStyle stil, double weit, int zeilen) {
      final p = TextPainter(text: TextSpan(text: t, style: stil), textDirection: TextDirection.ltr, textScaler: skala, maxLines: zeilen, ellipsis: '…')..layout(maxWidth: weit);
      final h = p.height;
      p.dispose();
      return h;
    }

    final innen = breite - 24, platz = f.art == FaktArt.gedanke ? innen - 12 : innen;
    final titel = text(f.titel, _titel(f.titel, platz, skala), platz, 4);
    if (f.id.startsWith('riss_') && schattenrisse.containsKey(f.id.substring(5))) return 150 + titel + 16;
    return 24 +
        titel +
        switch (f.art) {
          FaktArt.gedanke => 8,
          FaktArt.ding => 104 + (unter == null ? 0 : text(unter, _unterStil, innen, 1)),
          FaktArt.schrift => 62,
          FaktArt.aussage => f.text.isEmpty ? 4 : 5 + text(f.text, _textStil, innen, 3),
        };
  }

  @override
  Widget build(BuildContext context) {
    final x = fakt;
    final riss = x.id.startsWith('riss_') ? x.id.substring(5) : null;
    final titel = _titel(x.titel, breite - (x.art == FaktArt.gedanke ? 36 : 24), MediaQuery.textScalerOf(context));
    if (schattenrisse.containsKey(riss)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
        child: Column(children: [Schattenriss(wer: riss!, breite: 98), const SizedBox(height: 8), Text(x.titel, maxLines: 4, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: titel)]),
      );
    }
    return switch (x.art) {
      FaktArt.gedanke => Padding(
        padding: const EdgeInsets.fromLTRB(13, 10, 23, 18),
        child: Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: titel.copyWith(color: MFarben.von(context).signalAuf)),
      ),
      FaktArt.aussage => Stack(
        children: [
          if (wer case final p?) Positioned(left: 0, top: 0, bottom: 0, width: 5, child: ColoredBox(color: sprecherFarbe(p.look))),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 17, 10, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: titel),
                if (x.text.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(x.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: _textStil)),
              ],
            ),
          ),
        ],
      ),
      FaktArt.schrift => Padding(
        padding: const EdgeInsets.fromLTRB(12, 17, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: titel),
            const SizedBox(height: 7),
            Expanded(
              child: ClipRect(
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Colors.white, Colors.transparent], stops: [0, 0.5, 1]).createShader(r),
                  child: Text((x.zeilen.isEmpty ? [x.text] : x.zeilen).join('\n'), overflow: TextOverflow.clip, textScaler: TextScaler.noScaling, style: MDruckSchrift.maschine.copyWith(fontSize: 8.5, height: 1.35, color: _tinteLeise)),
                ),
              ),
            ),
          ],
        ),
      ),
      FaktArt.ding => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: ClipRect(
                clipBehavior: Clip.antiAlias,
                child: ColoredBox(
                  color: const Color(0xFF1B1612),
                  child: switch (fundbild(x.id)) {
                    null => CustomPaint(painter: _Spurenschild(nummer)),
                    final was => FundBild(was, x.id.length),
                  },
                ),
              ),
            ),
            const SizedBox(height: 7),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: titel)),
            if (unter case final u?) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(u, maxLines: 1, overflow: TextOverflow.ellipsis, style: _unterStil)),
          ],
        ),
      ),
    };
  }
}

/// Wo es keine Zeichnung gibt: das gelbe Schild der Spurensicherung am Fundort.
class _Spurenschild extends CustomPainter {
  const _Spurenschild(this.nummer);
  final int nummer;

  @override
  void paint(Canvas canvas, Size size) {
    final m = Offset(size.width / 2, size.height * 0.56);
    canvas.drawRect(Offset.zero & size, Paint()..shader = ui.Gradient.radial(m, size.width * 0.6, const [Color(0xFF6E5B45), Color(0xFF2C231B)]));
    canvas.drawOval(Rect.fromCenter(center: m + const Offset(4, 29), width: 84, height: 13), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawPath(Path()..addPolygon([m + const Offset(20, -31), m + const Offset(33, -27), m + const Offset(43, 28), m + const Offset(32, 30)], true), Paint()..color = const Color(0xFFB57F0B));
    canvas.drawPath(Path()..addPolygon([m + const Offset(-22, -31), m + const Offset(21, -31), m + const Offset(32, 30), m + const Offset(-33, 30)], true), Paint()..color = const Color(0xFFF3BE1A));
    final t = TextPainter(
      text: TextSpan(text: '$nummer', style: const TextStyle(fontFamily: MSchriftFamilie.titel, fontWeight: FontWeight.w900, fontSize: 44, height: 1, color: Color(0xFF1B1204))),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, m - Offset(t.width / 2, t.height / 2));
    t.dispose();
  }

  @override
  bool shouldRepaint(_Spurenschild alt) => alt.nummer != nummer;
}
