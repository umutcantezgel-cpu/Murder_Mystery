import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/mappe/assistent_formular.dart' show MFormkopf;
import '../stil/stil.dart';
import 'tagesfall.dart';
import 'tagesfall_seite.dart' show tagesfallErgebnis;

/// Zettel auf dem Schreibtisch, der zum Fall des Tages führt. Fehlt die Datei, fehlt der Zettel.
class TagesfallZettel extends StatefulWidget {
  const TagesfallZettel({super.key});

  @override
  State<TagesfallZettel> createState() => _TagesfallZettelState();
}

class _TagesfallZettelState extends State<TagesfallZettel> {
  late final Future<List<Kurzfall>> _faelle = Tagesfall.laden();

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _faelle,
        builder: (context, snap) {
          final alle = snap.data;
          if (alle == null || alle.isEmpty) return const SizedBox.shrink();
          final l = L.of(context);
          final meta = context.watch<MetaStore>();
          final stand = meta.tagesfall(Tagesfall.kennung(Tagesfall.heute));
          final fall = Tagesfall.fuer(alle, Tagesfall.heute, gespielt: stand?.fall);
          final serie = meta.tagesserie(Tagesfall.heute);
          return Padding(
            padding: const EdgeInsets.only(top: MMass.s24),
            child: MBlatt(
              key: const ValueKey('tagesfall-zettel'),
              art: PapierArt.notiz,
              klebestreifen: true,
              samen: 71,
              neigung: 0.006,
              padding: const EdgeInsets.fromLTRB(18, 26, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MFormkopf(l.tagesfall_titel),
                  const SizedBox(height: MMass.s8),
                  MGanzeWorte(fall.titel, stil: MPapierSchrift.ueberschrift, minimum: 14),
                  const SizedBox(height: 2),
                  Text(stand == null ? l.tagesfall_zettel : '${tagesfallErgebnis(l, stand.ergebnis)} ${l.tagesfall_morgen}', style: MPapierSchrift.text),
                  if (serie > 1) Text(l.tagesfall_serie(serie), style: MPapierSchrift.hand.copyWith(fontSize: 20)),
                  const SizedBox(height: MMass.s12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: MKnopf(
                      text: stand == null ? l.tagesfall_loesen : l.tagesfall_ansehen,
                      art: MKnopfArt.zweit,
                      icon: Icons.search_rounded,
                      ganzeWorte: true,
                      onPressed: () => context.go(Routes.tagesfall),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}
