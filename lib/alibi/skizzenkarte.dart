import 'dart:async';

import 'package:flutter/material.dart';

import '../detektei/schreibtisch.dart' show MordakteWortmarke;
import '../geschichte/bildkarte.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'spiel.dart';
import 'stand.dart';
import 'zeichen.dart';
import 'zeichenblatt.dart';

/// Eine fertige Skizze zum Verschicken. Wer keine Ahnung hatte, steht nicht darauf: Das dürfen die anderen raten.
/// Geht die Karte auf, zeichnet sich das Bild noch einmal, Strich für Strich in der richtigen Reihenfolge.
class Skizzenkarte extends StatefulWidget {
  const Skizzenkarte(this.s, {super.key});
  final Skizzenblattstand s;

  /// Vier zu fünf, dreifach aufgenommen ergibt 1080 mal 1350 Punkte.
  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;

  /// Die Striche bis zu diesem Anteil der ganzen Länge, der letzte vielleicht erst halb.
  static List<Strich> bisher(List<Strich> striche, double anteil) {
    if (anteil >= 1) return striche;
    var rest = anteil * striche.fold(0.0, (a, s) => a + Skizze.laenge(s.punkte));
    final aus = <Strich>[];
    for (final s in striche) {
      if (rest <= 0) break;
      final punkte = <Offset>[s.punkte.first];
      for (var i = 1; i < s.punkte.length && rest > 0; i++) {
        final weg = s.punkte[i] - s.punkte[i - 1], d = weg.distance;
        punkte.add(d <= rest ? s.punkte[i] : s.punkte[i - 1] + weg * (rest / d));
        rest -= d;
      }
      aus.add((wer: s.wer, punkte: punkte));
    }
    return aus;
  }

  @override
  State<Skizzenkarte> createState() => SkizzenkarteState();
}

class SkizzenkarteState extends State<Skizzenkarte> with SingleTickerProviderStateMixin {
  static const _blatt = 246.0;

  /// Ein Augenblick mit leerem Blatt, dann der Reihe nach.
  late final _zeichnet = AnimationController(vsync: this, duration: Duration(milliseconds: 1500 + 420 * widget.s.striche.length));
  late final _anteil = CurvedAnimation(parent: _zeichnet, curve: const Interval(0.08, 1, curve: Curves.easeInOutSine));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_zeichnet.isDismissed) return;
    MediaQuery.disableAnimationsOf(context) ? _zeichnet.value = 1 : unawaited(_zeichnet.forward());
  }

  @override
  void dispose() {
    _anteil.dispose();
    _zeichnet.dispose();
    super.dispose();
  }

  /// Zeichnet sofort zu Ende und wartet, bis man es sieht.
  Future<void> fertig() async {
    _zeichnet.value = 1;
    await WidgetsBinding.instance.endOfFrame;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s, l = L.of(context), f = MFarben.von(context), text = MSchrift.von(context).text;
    // Immer gleich groß, egal welche Schriftgröße auf dem Gerät gilt.
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: Skizzenkarte.groesse,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: f.grund),
              const Kulissenbild(akte: 'alibi'),
              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund.withValues(alpha: 0.9), f.grund.withValues(alpha: 0.3), f.grund.withValues(alpha: 0.95)], stops: const [0, 0.45, 0.88]))),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                child: Column(
                  children: [
                    MGanzeWorte(s.motiv, textAlign: TextAlign.center, stil: MRohSchrift.titel.copyWith(fontSize: 34, height: 1.05, color: f.papier)),
                    const SizedBox(height: 12),
                    Transform.rotate(
                      angle: -0.018,
                      child: AnimatedBuilder(
                        animation: _anteil,
                        builder: (_, _) => CustomPaint(size: Size(_blatt, Zeichenblatt.hoeheVon(_blatt)), painter: Blattmaler(Skizzenkarte.bisher(s.striche, _anteil.value), stiftfarben)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 316),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 12,
                              runSpacing: 2,
                              children: [
                                for (final (i, (_, name)) in s.leute.indexed)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(width: 13, height: 13, decoration: BoxDecoration(color: stiftfarben[i % stiftfarben.length], shape: BoxShape.circle, border: Border.all(color: const Color(0x99FFFFFF)))),
                                      const SizedBox(width: 5),
                                      Text(name, style: text.copyWith(fontSize: 15, height: 1.25, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: Text(l.alibi_karte_frage, style: text.copyWith(fontSize: 15, height: 1.2, color: f.akzentHell))),
                        const SizedBox(width: 12),
                        const MordakteWortmarke(groesse: 22),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Öffnet eine Skizze groß, mit dem Knopf zum Verschicken.
Future<void> zeigeSkizze(BuildContext context, Skizzenblattstand s) {
  final l = L.of(context), karte = GlobalKey<SkizzenkarteState>();
  return zeigeBildkarte(
    context,
    karte: Skizzenkarte(s, key: karte),
    groesse: Skizzenkarte.groesse,
    schaerfe: Skizzenkarte.schaerfe,
    beschreibung: '${s.motiv}. ${[for (final (_, n) in s.leute) n].join(', ')}. ${l.alibi_karte_frage}',
    knopf: l.alibi_karte_teilen,
    datei: 'mordakte-alibi.png',
    vorher: () async => karte.currentState?.fertig(),
  );
}
