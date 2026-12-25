import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bildkarte.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../zeitung/papier.dart' show Druckstrich, zeitungspapier;
import '../zeitung/zeitung_seite.dart' show Laternenmaler;
import 'kritzelei.dart';

/// Was auf einer Titelseite steht. Die Sätze sind schon ausgeschrieben: So bleibt sie, wie sie war, auch wenn später neue
/// Bausteine dazukommen.
class Titelblatt {
  const Titelblatt({required this.schlagzeile, required this.wahrheit, required this.unter, required this.maler, required this.bild});
  final String schlagzeile, wahrheit, unter, maler;
  final Kritzelei bild;

  Map<String, Object?> _schreibe() => {'schlagzeile': schlagzeile, 'wahrheit': wahrheit, 'unter': unter, 'maler': maler, 'bild': bild.alsJson()};
  static Titelblatt? _lies(Object? j) => switch (j) {
    {'schlagzeile': final String s, 'wahrheit': final String w, 'unter': final String u, 'maler': final String m, 'bild': final Object? b} => switch (Kritzelei.lies(b)) {
      final bild? => Titelblatt(schlagzeile: s, wahrheit: w, unter: u, maler: m, bild: bild),
      null => null,
    },
    _ => null,
  };
}

/// Die letzten Titelseiten. Sie bleiben auf diesem Gerät.
abstract final class Titelmappe {
  static const _fach = 'mordakte.geruecht.mappe', seiten = 18;

  static Future<List<Titelblatt>> lies() async {
    final text = (await SharedPreferences.getInstance()).getString(_fach);
    if (text == null) return [];
    return [for (final j in jsonDecode(text) as List) ?Titelblatt._lies(j)];
  }

  static Future<void> hefteAb(Titelblatt blatt) async {
    final alle = [blatt, ...await lies()];
    await (await SharedPreferences.getInstance()).setString(_fach, jsonEncode([for (final b in alle.take(seiten)) b._schreibe()]));
  }
}

/// Das Extrablatt des Laternenboten mit dem, was vom Gerücht übrig ist, so groß wie verschickt.
class Extrablatt extends StatelessWidget {
  const Extrablatt(this.blatt, {super.key});
  final Titelblatt blatt;

  /// Vier zu fünf, dreifach aufgenommen ergibt 1080 mal 1350 Punkte.
  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), klein = MDruckSchrift.text.copyWith(fontSize: 11.5, height: 1.25);
    // Immer gleich groß, egal welche Schriftgröße auf dem Gerät gilt.
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: groesse,
        child: ColoredBox(
          color: zeitungspapier,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 9, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 18, height: 34, child: CustomPaint(painter: Laternenmaler())),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text(l.zeitung_titel, style: TextStyle(fontFamily: MSchriftFamilie.aktentitel('schlosskeller'), fontSize: 38, height: 1.05, color: MDruck.tinte))),
                      ),
                    ),
                    const SizedBox(width: 18, height: 34, child: CustomPaint(painter: Laternenmaler())),
                  ],
                ),
                const Druckstrich(doppelt: true, luft: 3),
                Text(l.geruecht_extra.toUpperCase(), textAlign: TextAlign.center, style: MRohSchrift.ueberschrift.copyWith(fontSize: 12.5, height: 1.15, letterSpacing: 3, color: const Color(0xFFB3261E))),
                const SizedBox(height: 2),
                SizedBox(
                  height: 76,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 328,
                        child: Text(blatt.schlagzeile, textAlign: TextAlign.center, maxLines: 3, style: MDruckSchrift.titel.copyWith(fontSize: blatt.schlagzeile.length > 44 ? 24 : 29, height: 1.02)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 0.92,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: DecoratedBox(
                                    position: DecorationPosition.foreground,
                                    decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 1.6)),
                                    child: CustomPaint(painter: Blockmaler(blatt.bild, papier: const Color(0xFFF8F3E6), loecher: false)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.geruecht_zeichnung(blatt.maler), style: klein.copyWith(fontStyle: FontStyle.italic, fontSize: 10.5)),
                            const Druckstrich(luft: 5),
                            Flexible(child: Text(blatt.unter, overflow: TextOverflow.fade, style: klein)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.fromLTRB(9, 5, 9, 6),
                  decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 1.2)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [TextSpan(text: '${l.geruecht_wahrheit} ', style: const TextStyle(fontWeight: FontWeight.w800)), TextSpan(text: l.geruecht_wahrheit_text(blatt.wahrheit))]),
                          style: klein.copyWith(fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Mordakte', style: MDruckSchrift.titel.copyWith(fontSize: 15, height: 1)),
                    ],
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

/// Die Titelseite, wie sie auf dem Tisch liegt. Antippen zeigt sie groß, mit dem Knopf zum Verschicken.
class Titelbild extends StatelessWidget {
  const Titelbild(this.blatt, {super.key, required this.breite, this.dreh = 0});
  final Titelblatt blatt;
  final double breite, dreh;

  @override
  Widget build(BuildContext context) {
    void auf() => unawaited(zeigeTitelblatt(context, blatt));
    return Semantics(
      button: true,
      label: '${blatt.schlagzeile}. ${L.of(context).geruecht_teilen}',
      excludeSemantics: true,
      onTap: auf,
      child: Transform.rotate(
        angle: dreh,
        child: MTipp(
          onTap: auf,
          child: DecoratedBox(
            decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 16, offset: Offset(0, 8))]),
            child: SizedBox(width: breite, height: breite / Extrablatt.groesse.aspectRatio, child: FittedBox(child: Extrablatt(blatt))),
          ),
        ),
      ),
    );
  }
}

Future<void> zeigeTitelblatt(BuildContext context, Titelblatt blatt) {
  final l = L.of(context);
  return zeigeBildkarte(
    context,
    karte: Extrablatt(blatt),
    groesse: Extrablatt.groesse,
    schaerfe: Extrablatt.schaerfe,
    beschreibung: '${l.geruecht_extra}. ${blatt.schlagzeile}. ${blatt.unter}',
    knopf: l.geruecht_teilen,
    datei: 'laternenbote-extrablatt.png',
  );
}
