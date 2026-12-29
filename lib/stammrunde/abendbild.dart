import 'package:flutter/material.dart';

import '../geschichte/bildkarte.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'buch.dart' show langerTag;
import 'stand.dart';
import 'vorrat.dart';
import 'zimmer.dart';
import 'zimmermaler.dart';

/// Das Bild vom Abend, so groß wie verschickt: das Hinterzimmer mit allen, darunter, was gespielt wurde und wer gewann.
class Abendbild extends StatelessWidget {
  const Abendbild({super.key, required this.stand, required this.leute, required this.runden, required this.titel, required this.und});
  final Stammrundenstand stand;
  final List<Mitglied> leute;
  final List<Spielrunde> runden;
  final String Function(Spielrunde) titel;
  final String Function(List<String>) und;

  /// Vier zu fünf, dreifach aufgenommen ergibt 1080 mal 1350 Punkte.
  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), halter = stand.lauf.halter, name = stand.name.isEmpty ? l.stamm_titel : stand.name, zeilen = runden.length > 5 ? runden.sublist(runden.length - 5) : runden;
    final text = MDruckSchrift.text.copyWith(fontSize: 14.5, height: 1.2);
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: groesse,
        child: ColoredBox(
          color: const Color(0xFFFAF1DC),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 212,
                child: ClipRect(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    child: Hinterzimmer(da: {...stand.lauf.geschafft.keys}, leute: leute, halter: halter, dinge: stand.lauf.dinge, name: stand.name, hoehe: 212 * Zimmermaler.hoehe / 900),
                  ),
                ),
              ),
              Container(height: 5, color: const Color(0xFFC63A28)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 32, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(name, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 30, height: 1)))),
                      if (runden.isNotEmpty) Text(langerTag(context, runden.last.tag), style: text.copyWith(color: const Color(0xFF6B5A44))),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final r in zeilen)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: titel(r), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      TextSpan(text: ': ${r.sieger.isNotEmpty ? und([for (final p in r.sieger.take(3)) stand.nameVon(p)]) : (r.geschafft ?? true ? l.stamm_zusammen_ja : l.stamm_zusammen_nein)}'),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (halter != null)
                        SizedBox(
                          height: 24,
                          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(l.stamm_bild_pokal(stand.nameVon(halter)), style: MDruckSchrift.hand.copyWith(fontSize: 21, height: 1.1))),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> zeigeAbendbild(BuildContext context, {required Stammrundenstand stand, required List<Mitglied> leute, required List<Spielrunde> runden, required String Function(Spielrunde) titel, required Stammrundenvorrat vorrat}) {
  final l = L.of(context), halter = stand.lauf.halter;
  return zeigeBildkarte(
    context,
    karte: Abendbild(stand: stand, leute: leute, runden: runden, titel: titel, und: vorrat.reihe),
    groesse: Abendbild.groesse,
    schaerfe: Abendbild.schaerfe,
    beschreibung: [stand.name.isEmpty ? l.stamm_titel : stand.name, l.stamm_seite_dabei(vorrat.reihe([for (final p in leute) p.name])), if (halter != null) l.stamm_bild_pokal(stand.nameVon(halter))].join('. '),
    knopf: l.stamm_bild_knopf,
    datei: 'stammrunde.png',
  );
}
