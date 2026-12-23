import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show DetectiveClass, detectiveClasses;
import 'package:mordakte_core/runden.dart' show KartenKatalog;
import 'package:provider/provider.dart';

import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../stil/mappe/assistent_formular.dart' show MFormkopf;
import '../../stil/stil.dart';
import '../../ui/icons.dart';

/// Die fünf Detektivklassen nach Freischaltung: erst die frei verfügbaren, dann
/// die höheren Ränge (bei gleichem Rang bleibt die Reihenfolge der Regeln).
List<DetectiveClass> klassenNachRang() {
  final liste = detectiveClasses.values.toList();
  final reihenfolge = {for (var i = 0; i < liste.length; i++) liste[i].id: i};
  liste.sort((a, b) {
    final r = a.unlockRank.compareTo(b.unlockRank);
    return r != 0 ? r : reihenfolge[a.id]!.compareTo(reihenfolge[b.id]!);
  });
  return liste;
}

/// „Deine Ermittlerklasse“: eine Karteikarte mit den Klassen dieses Geräts als
/// Etiketten; die gewählte ist mit Füllertinte umkringelt. Die Wahl liegt im
/// [MetaStore] (Ausrüstung), gilt für jeden Abend und bestimmt die Rolle
/// `klasse:<name>` für die Belohnung. Noch nicht freigeschaltete Klassen sind
/// gesperrt und nennen den nötigen Rang.
///
/// Darunter steht, was die gewählte Klasse auf der Karte tut, wenn die Akte
/// Klassen kennt ([karte], `AkteInfo.hat('klassen')`), mit dem Satz „Diese
/// Fähigkeit ändert nie Fakten, Punkte oder Würfel“ (A-055). Getrennt davon
/// folgen die Sammelkarten der Klasse aus dem [katalog]: Sie wirken erst, wenn
/// jemand sie ausspielt, und nicht jede ist schon in der Sammlung dieses
/// Geräts; die besessenen sind markiert.
class KlasseZeile extends StatelessWidget {
  const KlasseZeile({super.key, this.karte = false, this.katalog});

  /// Wirkt die Klasse in dieser Akte auf der Karte?
  final bool karte;

  /// Katalog der Sammelkarten (Klassenkarten der Akte `mordakte`); `null`, solange er lädt.
  final KartenKatalog? katalog;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final gewaehlt = meta.loadout.cls;
    return MBlatt(
      art: PapierArt.karteikarte,
      kopfLinie: 7,
      linien: false,
      klebestreifen: true,
      neigung: 0.003,
      samen: 53,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MFormkopf(l.abend_klasse_titel),
          const SizedBox(height: MMass.s12),
          Wrap(
            spacing: MMass.s12,
            runSpacing: MMass.s12,
            children: [
              for (final c in klassenNachRang()) _KlasseKapsel(klasse: c, gewaehlt: c.id == gewaehlt, gesperrt: !meta.classUnlocked(c.id), onTap: () => _waehle(meta, c.id)),
            ],
          ),
          if (karte) ...[
            const SizedBox(height: MMass.s16),
            Text(l.abend_klasse_karte_titel, style: MPapierSchrift.marke),
            const SizedBox(height: MMass.s4),
            Text('${l.klasseFaehigkeitName(gewaehlt)}: ${l.klasseFaehigkeit(gewaehlt)}', style: MPapierSchrift.text.copyWith(fontSize: 15)),
            Text(l.abend_klasse_fair, style: MPapierSchrift.leise),
          ],
          if (katalog?.vonFigur('mordakte', 'klasse:$gewaehlt') case final karten? when karten.isNotEmpty) ...[
            const SizedBox(height: MMass.s16),
            Text(l.abend_klasse_karten_titel, style: MPapierSchrift.marke),
            const SizedBox(height: MMass.s4),
            for (final k in karten)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s4),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: k.titel, style: MPapierSchrift.maschine.copyWith(fontSize: 14)),
                      TextSpan(text: ' · ${k.text}', style: MPapierSchrift.leise),
                      if (meta.besitztKarte(k.id))
                        TextSpan(
                          text: ' · ${l.abend_klasse_karte_besessen}',
                          style: MPapierSchrift.leise.copyWith(color: MRoh.tinteBlau),
                        ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: MMass.s12),
          Text(l.abend_klasse_hinweis, style: MPapierSchrift.leise),
        ],
      ),
    );
  }

  /// Merkt die Klasse in der Ausrüstung; Mantel und Hut bleiben unverändert.
  static void _waehle(MetaStore meta, String id) {
    final lo = meta.loadout;
    if (lo.cls == id || !meta.classUnlocked(id)) return;
    meta.loadout = Loadout(cls: id, coat: lo.coat, hat: lo.hat);
  }
}

/// Eine Klasse zur Wahl: ein Etikett mit Symbol und Namen, bei gesperrten der
/// nötige Rang. Die gewählte Klasse steht im Signalton.
class _KlasseKapsel extends StatelessWidget {
  const _KlasseKapsel({required this.klasse, required this.gewaehlt, required this.gesperrt, required this.onTap});

  final DetectiveClass klasse;
  final bool gewaehlt;
  final bool gesperrt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final name = l.className(klasse.id);
    final rang = l.common_unlock_at(l.rankName(klasse.unlockRank));
    final f = MFarben.von(context);
    final tinte = gesperrt
        ? MRoh.tinteLeise
        : gewaehlt
        ? f.signalAuf
        : MRoh.tinte;
    return Semantics(
      button: true,
      selected: gewaehlt,
      enabled: !gesperrt,
      label: gesperrt ? l.abend_klasse_gesperrt(name, rang) : name,
      excludeSemantics: true,
      onTap: gesperrt ? null : onTap,
      child: MTipp(
        onTap: gesperrt ? null : onTap,
        child: AnimatedContainer(
          duration: MBewegung.schnell(context),
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s8, 20, MMass.s8),
          decoration: ShapeDecoration(
            color: gewaehlt ? f.signal : f.flaecheHoch.withValues(alpha: gesperrt ? 0.3 : 1),
            shape: const MSchraege(schraege: 10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(gesperrt ? Icons.lock_rounded : GameIcons.cls(klasse.id), size: 18, color: tinte),
              const SizedBox(width: MMass.s8),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ein Wort: lieber etwas kleiner als mitten im Wort getrennt.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(name, maxLines: 1, style: MPapierSchrift.maschine.copyWith(fontSize: 15, color: tinte)),
                    ),
                    if (gesperrt) Text(rang, style: MPapierSchrift.leise.copyWith(fontSize: 12)),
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
