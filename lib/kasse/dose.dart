import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../detektei/filmplakat.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'angebot.dart';
import 'karte.dart';

/// Ein abgerissener Abschnitt: welche Karte es war, zu wievielt und an welchem Tag.
@immutable
class Abriss {
  const Abriss({required this.karte, required this.leute, required this.tag});

  /// [Angebot.id]
  final String karte;
  final int leute;
  final DateTime tag;

  /// So viele passen in die Dose. Danach fallen die ältesten heraus.
  static const hoechstens = 60;

  String get alsText => '${tag.toIso8601String().substring(0, 10)} $leute $karte';

  static Abriss? ausText(String text) => switch (text.split(' ')) {
    [final tag, final leute, final karte] when karte.isNotEmpty => switch ((DateTime.tryParse(tag), int.tryParse(leute))) {
      (final t?, final n?) when n >= 1 && n <= Wunsch.viele => Abriss(karte: karte, leute: n, tag: t),
      _ => null,
    },
    _ => null,
  };
}

/// Ein Abschnitt, wie er in der Dose liegt.
typedef Dosenkarte = ({Abriss abriss, Kartendruck druck, VoidCallback nochmal});

/// „Die Keksdose“: Kassandra Knips hebt jeden abgerissenen Abschnitt auf. Tippt man einen an, geht es noch einmal in
/// dasselbe Spiel. Der neueste liegt vorn.
Future<void> zeigeKeksdose(BuildContext context, List<Dosenkarte> karten) {
  Klang.instanz.spiele('schublade', laut: 0.5);
  Klang.instanz.spiele('blatt', laut: 0.6, nach: const Duration(milliseconds: 180));
  final farben = Theme.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.8),
    transitionDuration: MBewegung.normal(context),
    transitionBuilder: (_, an, _, kind) => FadeTransition(
      opacity: an,
      child: SlideTransition(position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(CurvedAnimation(parent: an, curve: Curves.easeOutCubic)), child: kind),
    ),
    pageBuilder: (seite, _, _) => Theme(data: farben, child: _Dose(karten: karten)),
  );
}

class _Dose extends StatelessWidget {
  const _Dose({required this.karten});
  final List<Dosenkarte> karten;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), g = MediaQuery.sizeOf(context), breit = g.width >= 700;
    void zu() => Navigator.of(context).pop();
    return Material(
      type: MaterialType.transparency,
      child: MFokusFang(
        onZurueck: zu,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(breit ? 36 : 12, 14, breit ? 36 : 12, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48),
                          child: Text(l.kasse_dose, textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: breit ? 52 : 38, height: 1, color: MFarben.von(context).papier)),
                        ),
                        const SizedBox(height: 8),
                        Text(l.kasse_dose_text(karten.length), textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 19 : 17, height: 1.3)),
                        const SizedBox(height: 14),
                        Flexible(
                          child: CustomPaint(
                            painter: const _Dosenmaler(),
                            child: Padding(
                              padding: const EdgeInsets.all(_Dosenmaler.rand),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(_Dosenmaler.ecke - _Dosenmaler.rand),
                                child: LayoutBuilder(
                                  builder: (context, box) {
                                    final spalten = math.max(1, (box.maxWidth - 12) ~/ 268), weite = math.min(340.0, (box.maxWidth - 24) / spalten - 10);
                                    return SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Wrap(
                                          alignment: WrapAlignment.center,
                                          spacing: 10,
                                          runSpacing: 10,
                                          children: [
                                            for (final (i, k) in karten.indexed)
                                              Transform.rotate(
                                                // Hineingeworfen, nicht eingeklebt.
                                                angle: math.sin(i * 2.4 + 0.7) * 0.035,
                                                child: _Abschnitt(
                                                  key: ValueKey('abriss-$i'),
                                                  karte: k,
                                                  breite: weite,
                                                  onTap: () {
                                                    zu();
                                                    k.nochmal();
                                                  },
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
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
              Positioned(top: 8, right: 10, child: ZuKnopf(onZu: zu)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Abschnitt extends StatelessWidget {
  const _Abschnitt({super.key, required this.karte, required this.breite, required this.onTap});
  final Dosenkarte karte;
  final double breite;
  final VoidCallback onTap;

  static const hoehe = 92.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), d = karte.druck, tag = DateFormat.yMMMMd(sprache.value).format(karte.abriss.tag);
    return Semantics(
      container: true,
      button: true,
      label: '${d.titel}. ${d.leute}, $tag.',
      hint: l.kasse_nochmal,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: SizedBox(
          width: breite,
          height: hoehe,
          child: AlsBild(
            rand: 6,
            child: CustomPaint(
              painter: const Kartenpapier(rechts: true),
              child: ClipPath(
                clipper: const Kartenrand(rechts: true),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 64, child: Plakatkunst(akte: d.film, breite: 64)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(11, 8, 14, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.topLeft,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: math.max(150, breite - 89)),
                                  child: MAktentitel(akte: d.film, titel: d.titel, groesse: 22, fugen: false, farbe: Einlasskarte.tinte, schatten: false),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${d.leute} · $tag',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                              style: MRohSchrift.marke.copyWith(fontSize: 14, letterSpacing: 0.2, height: 1.15, color: Einlasskarte.tinte),
                            ),
                          ],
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

/// Eine eckige Blechdose von oben: Rand, Boden, und an den Ecken kleine Kekse als Muster.
class _Dosenmaler extends CustomPainter {
  const _Dosenmaler();
  static const rand = 20.0, ecke = 34.0;

  @override
  void paint(Canvas c, Size s) {
    final aussen = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(ecke)), innen = aussen.deflate(rand - 5);
    c
      ..drawRRect(aussen.shift(const Offset(0, 9)), Paint()..color = Colors.black.withValues(alpha: 0.4))
      ..drawRRect(aussen, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFD9705A), Color(0xFFA83A30), Color(0xFF7E2622)]).createShader(Offset.zero & s))
      ..drawRRect(aussen.deflate(3.5), _linie(const Color(0xFFF2C879), 1.6))
      ..drawRRect(innen, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5B4636), Color(0xFF8F765B)]).createShader(Offset.zero & s))
      ..drawRRect(innen, _linie(const Color(0xFFF7DDA6), 2));
    // Kringel auf dem Blechrand, gleichmäßig verteilt.
    final kringel = _linie(const Color(0xCCF2C879), 1.5), n = math.max(3, (s.width - ecke * 2) ~/ 46);
    for (var i = 0; i <= n; i++) {
      final x = ecke + (s.width - ecke * 2) * i / n;
      c
        ..drawCircle(Offset(x, 9.5), 2.6, kringel)
        ..drawCircle(Offset(x, s.height - 9.5), 2.6, kringel);
    }
  }

  static Paint _linie(Color farbe, double breite) => Paint()
    ..color = farbe
    ..style = PaintingStyle.stroke
    ..strokeWidth = breite;

  @override
  bool shouldRepaint(_Dosenmaler alt) => false;
}
