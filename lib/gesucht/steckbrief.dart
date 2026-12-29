import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geschichte/bildkarte.dart';
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Was auf dem Steckbrief der Gewinner steht.
class Steckbriefangaben {
  const Steckbriefangaben({required this.gesichter, required this.name, required this.treffer, required this.spezialitaet, required this.zuletzt, required this.belohnung});
  final List<LookDef> gesichter;
  final String name, spezialitaet, zuletzt, belohnung;
  final int treffer;
}

/// Der Steckbrief, so groß wie verschickt.
class Steckbrief extends StatelessWidget {
  const Steckbrief(this.wer, {super.key});
  final Steckbriefangaben wer;

  /// Vier zu fünf, dreifach aufgenommen ergibt 1080 mal 1350 Punkte.
  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;

  static const _tinte = Color(0xFF3A1E0C);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), klein = MDruckSchrift.text.copyWith(fontSize: 14, height: 1.22, color: _tinte), n = wer.gesichter.length;
    // Immer gleich groß, egal welche Schriftgröße auf dem Gerät gilt.
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: groesse,
        child: CustomPaint(
          painter: const _Packpapier(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 62,
                  child: FittedBox(child: Text(l.gesucht_steckbrief.toUpperCase(), style: MRohSchrift.titel.copyWith(fontSize: 60, height: 1, letterSpacing: 3, color: _tinte))),
                ),
                const SizedBox(height: 6),
                const _Zierlinie(),
                const SizedBox(height: 8),
                SizedBox(
                  height: 126,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final look in wer.gesichter)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: const Color(0xFFD9B27A), border: Border.all(color: _tinte, width: 2)),
                                child: Brustbild(look, breite: n == 1 ? 156 : 288 / n - 8, hoehe: 122),
                              ),
                            ),
                        ],
                      ),
                      Positioned(
                        right: n == 1 ? 26 : 0,
                        bottom: 2,
                        child: Transform.rotate(
                          angle: -0.2,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(9, 4, 9, 4),
                            decoration: BoxDecoration(color: const Color(0xD9F0DDB6), border: Border.all(color: const Color(0xFFB3261E), width: 2.5), borderRadius: BorderRadius.circular(4)),
                            child: Text(l.gesucht_stempel.toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 14, height: 1.05, letterSpacing: 1, color: const Color(0xFFB3261E))),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  height: 36,
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(wer.name, style: MRohSchrift.titel.copyWith(fontSize: 32, height: 1.05, color: _tinte))),
                ),
                Text(l.gesucht_wegen(wer.treffer), textAlign: TextAlign.center, style: klein.copyWith(fontSize: 15.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(width: 312, child: Text('${wer.spezialitaet}\n${wer.zuletzt}', textAlign: TextAlign.center, style: klein)),
                    ),
                  ),
                ),
                const _Zierlinie(),
                const SizedBox(height: 5),
                Text(l.gesucht_belohnung.toUpperCase(), textAlign: TextAlign.center, style: MRohSchrift.marke.copyWith(fontSize: 13, letterSpacing: 2.5, color: _tinte)),
                SizedBox(
                  height: 41,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 312),
                        child: Text(wer.belohnung, textAlign: TextAlign.center, style: MRohSchrift.ueberschrift.copyWith(fontSize: 20, height: 1.08, letterSpacing: 0, color: _tinte)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Zierlinie extends StatelessWidget {
  const _Zierlinie();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: SizedBox(height: 2, child: ColoredBox(color: Steckbrief._tinte))),
      Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.star_rounded, size: 13, color: Steckbrief._tinte)),
      Expanded(child: SizedBox(height: 2, child: ColoredBox(color: Steckbrief._tinte))),
    ],
  );
}

/// Vergilbtes Papier mit dunklen Rändern und vier Nagellöchern.
class _Packpapier extends CustomPainter {
  const _Packpapier();

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c
      ..drawRect(r, Paint()..shader = const RadialGradient(radius: 0.95, colors: [Color(0xFFF3E1BB), Color(0xFFE6C78F), Color(0xFFC79A58)], stops: [0.35, 0.8, 1]).createShader(r))
      ..drawRect(
        r.deflate(9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Steckbrief._tinte.withValues(alpha: 0.7),
      );
    for (final p in [const Offset(15, 15), Offset(s.width - 15, 15), Offset(15, s.height - 15), Offset(s.width - 15, s.height - 15)]) {
      c
        ..drawCircle(p, 4.5, Paint()..color = const Color(0xFF8A7F72))
        ..drawCircle(p - const Offset(1.2, 1.2), 1.6, Paint()..color = const Color(0xFFE6E0D4));
    }
  }

  @override
  bool shouldRepaint(_Packpapier alt) => false;
}

/// Der Steckbrief an der Wand. Antippen zeigt ihn groß, mit dem Knopf zum Verschicken.
class Steckbriefbild extends StatelessWidget {
  const Steckbriefbild(this.wer, {super.key, required this.breite});
  final Steckbriefangaben wer;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    void auf() => zeigeSteckbrief(context, wer);
    return Semantics(
      button: true,
      label: '${wer.name}, ${l.gesucht_wegen(wer.treffer)}. ${l.gesucht_teilen}',
      excludeSemantics: true,
      onTap: auf,
      child: Transform.rotate(
        angle: -0.015,
        child: MTipp(
          key: const ValueKey('gesucht-steckbrief'),
          onTap: auf,
          child: DecoratedBox(
            decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 16, offset: Offset(0, 8))]),
            child: SizedBox(width: breite, height: breite / Steckbrief.groesse.aspectRatio, child: FittedBox(child: Steckbrief(wer))),
          ),
        ),
      ),
    );
  }
}

Future<void> zeigeSteckbrief(BuildContext context, Steckbriefangaben wer) {
  final l = L.of(context);
  return zeigeBildkarte(
    context,
    karte: Steckbrief(wer),
    groesse: Steckbrief.groesse,
    schaerfe: Steckbrief.schaerfe,
    beschreibung: '${l.gesucht_steckbrief}: ${wer.name}, ${l.gesucht_wegen(wer.treffer)}. ${l.gesucht_belohnung}: ${wer.belohnung}',
    knopf: l.gesucht_teilen,
    datei: 'gesucht.png',
  );
}
