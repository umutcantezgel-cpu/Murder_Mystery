import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';

/// Datenschutz, Impressum und Lizenzen in der App. Beide Stores verlangen, dass
/// der Datenschutzhinweis auch in der App steht, nicht nur im Store.
///
/// Die Texte sind dieselben wie auf der Webseite: `tool/store/rechtstexte.py`
/// setzt sie aus `store/recht/` nach `assets/recht/`.
class RechtSeite extends StatefulWidget {
  const RechtSeite({super.key});

  /// Öffnet die Seite über der jetzigen; „Zurück“ führt wieder dorthin.
  static Future<void> oeffnen(BuildContext context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RechtSeite()));

  @override
  State<RechtSeite> createState() => _RechtSeiteState();
}

class _RechtSeiteState extends State<RechtSeite> {
  late final Future<List<String>> _texte = Future.wait([
    for (final name in const ['datenschutz', 'impressum']) rootBundle.loadString('assets/recht/$name${sprache.value == 'de' ? '' : '.${sprache.value}'}.md'),
  ]);

  int _blatt = 0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MKulisse(
      offen: 0.12,
      child: Scaffold(
        backgroundColor: MFarben.von(context).grund,
        body: MRahmen(
          titel: l.recht_titel,
          aktionen: [
            MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => Navigator.of(context).pop()),
            MKnopf(
              text: l.recht_lizenzen,
              art: MKnopfArt.zweit,
              icon: Icons.menu_book_rounded,
              onPressed: () => showLicensePage(context: context, applicationName: l.appTitle),
            ),
          ],
          child: FutureBuilder<List<String>>(
            future: _texte,
            builder: (context, stand) {
              final texte = stand.data;
              if (texte == null) return const SizedBox.shrink();
              return Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Der Reiter heißt wie die erste Überschrift des Textes.
                      MReiterleiste(
                        reiter: [for (final t in texte) t.trimLeft().split('\n').first.replaceFirst(RegExp(r'^#+\s*'), '')],
                        gewaehlt: _blatt,
                        onWahl: (i) => setState(() => _blatt = i),
                      ),
                      const SizedBox(height: MMass.s24),
                      SelectionArea(
                        child: Column(key: ValueKey(_blatt), crossAxisAlignment: CrossAxisAlignment.stretch, children: rechtAbsaetze(texte[_blatt])),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Setzt den kleinen Teil von Markdown, den die Rechtstexte benutzen: `#` und `##`,
/// Absätze, Zeilenumbrüche mit zwei Leerzeichen, Punkte mit `- ` und `**fett**`.
@visibleForTesting
List<Widget> rechtAbsaetze(String text) {
  final stil = MPapierSchrift.text.copyWith(fontSize: 17, height: 1.5);
  final teile = <Widget>[];
  for (final block in text.trim().split(RegExp(r'\n\s*\n'))) {
    final absatz = <String>[];
    for (final zeile in block.split('\n')) {
      if (zeile.startsWith('#')) {
        final haupt = !zeile.startsWith('##');
        if (teile.isNotEmpty) teile.add(const SizedBox(height: MMass.s24));
        teile.add(
          Semantics(
            header: true,
            child: Text(
              zeile.replaceFirst(RegExp(r'^#+\s*'), ''),
              style: haupt ? MPapierSchrift.titel.copyWith(fontSize: 38) : MPapierSchrift.zwischentitel.copyWith(fontSize: 22, color: MRoh.akzentHell),
            ),
          ),
        );
      } else if (zeile.startsWith('- ')) {
        teile.add(
          Padding(
            padding: const EdgeInsets.only(top: MMass.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: stil),
                Expanded(child: Text.rich(_fett(zeile.substring(2)), style: stil)),
              ],
            ),
          ),
        );
      } else {
        absatz.add(zeile.trimRight());
      }
    }
    if (absatz.isNotEmpty) {
      teile.add(Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text.rich(_fett(absatz.join('\n')), style: stil)));
    }
  }
  return teile;
}

TextSpan _fett(String text) => TextSpan(
  children: [
    for (final (i, teil) in text.split('**').indexed) TextSpan(text: teil, style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null),
  ],
);
