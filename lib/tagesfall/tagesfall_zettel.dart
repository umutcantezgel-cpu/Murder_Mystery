import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'gegenueberstellung.dart';
import 'tagesfall.dart';
import 'woche.dart';

/// Tafel der Startseite, die zum Fall des Tages führt. Fehlt die Datei, fehlt der Zettel.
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
          final (akte, _) = Tagesfall.raum(Tagesfall.heute);
          return Padding(
            padding: const EdgeInsets.only(top: MMass.s32),
            child: AkteThema(
              akte: akte,
              child: Builder(
                builder: (context) {
                  final t = MSchrift.von(context);
                  final f = MFarben.von(context);
                  return MTipp(
                    key: const ValueKey('tagesfall-zettel'),
                    onTap: () => context.go(Routes.tagesfall),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [f.akzent.withValues(alpha: 0.34), f.grund.withValues(alpha: 0.7)],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: MMass.s12),
                          ClipRect(
                            child: Gegenueberstellung(
                              personen: fall.personen,
                              stand: (i) => stand == null ? Stand.offen : (i == fall.loesung ? Stand.ueberfuehrt : Stand.frei),
                              hoehe: 128,
                              namen: false,
                            ),
                          ),
                          ColoredBox(color: f.signal, child: const SizedBox(height: 3)),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s12, MMass.s16, MMass.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(l.tagesfall_titel, style: t.marke),
                                MGanzeWorte(fall.titel, stil: t.titel.copyWith(fontSize: 34), minimum: 16),
                                const SizedBox(height: MMass.s4),
                                Text(stand == null ? l.tagesfall_zettel : '${tagesfallErgebnis(l, stand.ergebnis)} ${l.tagesfall_morgen}', style: t.text),
                                if (serie > 1) Text(l.tagesfall_serie(serie), style: t.marke.copyWith(color: f.akzentHell)),
                                const SizedBox(height: MMass.s12),
                                TagesfallWoche(alle: alle, titel: false),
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
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      );
}
