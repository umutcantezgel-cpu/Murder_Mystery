import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/sprachwahl.dart';
import '../../detektei/akten.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/assistent_formular.dart' show MAnkreuzWahl;
import '../../stil/stil.dart';

/// Die Sprache des Spiels auf einer Karteikarte. Fehlen in der gewählten Sprache noch Akten,
/// stehen sie darunter: Sie bleiben auf Deutsch spielbar.
class Sprachkarte extends StatelessWidget {
  const Sprachkarte({super.key});

  static Future<List<String>> _fehlend(String kuerzel) async {
    final da = await Sprachwahl.akten(kuerzel);
    if (da == null) return const [];
    return [for (final a in await AktenKatalog.laden()) if (!da.contains(a.id)) a.titel];
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MBlatt(
      art: PapierArt.karteikarte,
      kopfLinie: 7,
      linien: false,
      neigung: 0.002,
      samen: 61,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.sprache_titel, style: MPapierSchrift.ueberschrift),
          const SizedBox(height: MMass.s8),
          MAnkreuzWahl<String>(
            optionen: Sprachwahl.sprachen,
            gewaehlt: sprache.value,
            onWahl: (k) => unawaited(Sprachwahl.setze(k)),
          ),
          FutureBuilder<List<String>>(
            key: ValueKey(sprache.value),
            future: _fehlend(sprache.value),
            builder: (context, snap) => switch (snap.data) {
              null || [] => const SizedBox.shrink(),
              final fehlt => Padding(
                  padding: const EdgeInsets.only(top: MMass.s4, bottom: MMass.s4),
                  child: Text(l.sprache_fehlt(fehlt.join(', ')), style: MPapierSchrift.text.copyWith(fontSize: 15, color: MRoh.tinteLeise)),
                ),
            },
          ),
        ],
      ),
    );
  }
}
