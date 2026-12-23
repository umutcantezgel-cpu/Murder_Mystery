import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../detektei/filmplakat.dart' show MAktentitel;
import '../detektei/akten.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'einsatz.dart';

/// Alle Nachteinsätze (Route `/einsaetze`): je Haus drei Nächte, die Sterne
/// darauf und die beste Zeit. Eine Nacht öffnet sich, sobald die davor geschafft ist.
class EinsaetzeSeite extends StatefulWidget {
  const EinsaetzeSeite({super.key});

  @override
  State<EinsaetzeSeite> createState() => _EinsaetzeSeiteState();
}

class _EinsaetzeSeiteState extends State<EinsaetzeSeite> {
  late final Future<(List<EinsatzHaus>, Map<String, String>)> _geladen = () async {
    final haeuser = await Einsaetze.haeuser();
    return (haeuser, {for (final a in await AktenKatalog.laden()) a.id: a.titel});
  }();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return FutureBuilder(
      future: _geladen,
      builder: (context, snap) {
        final haeuser = snap.data?.$1 ?? const <EinsatzHaus>[];
        final meta = context.watch<MetaStore>();
        final alle = [for (final h in haeuser) ...h.naechte];
        final sterne = alle.fold(0, (n, e) => n + (meta.einsatz(e.id)?.anzahl ?? 0));
        // Die erste offene Nacht trägt den Hauptknopf der Seite.
        final naechste = alle.where((e) => meta.einsatz(e.id) == null && _frei(meta, e)).firstOrNull;
        final hinten = naechste ?? alle.firstOrNull;
        return AkteThema(
          akte: hinten?.akte ?? '',
          child: MKulisse(
            akte: hinten?.akte ?? '',
            bild: 2,
            offen: 0.3,
            child: Builder(
              builder: (context) => Scaffold(
                backgroundColor: MFarben.von(context).grund,
                body: MRahmen(
                  weit: true,
                  marke: alle.isEmpty ? null : l.einsatz_sterne(alle.length * 3, sterne),
                  titel: l.einsatz_titel,
                  untertitel: l.einsatz_einleitung,
                  aktionen: [
                    MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.start)),
                    if (naechste != null) MKnopf(text: naechste.titel, icon: Icons.nightlight_round, onPressed: () => context.push(Routes.einsatzVon(naechste.id))),
                  ],
                  child: haeuser.isEmpty
                      ? Text(snap.hasError ? l.einsatz_fehler : l.einsatz_laedt, style: MSchrift.von(context).leise)
                      : LayoutBuilder(
                          builder: (context, m) {
                            final spalten = m.maxWidth >= 1000 ? 2 : 1, breite = (m.maxWidth - MMass.s24 * (spalten - 1)) / spalten;
                            return Wrap(
                              spacing: MMass.s24,
                              runSpacing: MMass.s24,
                              children: [
                                for (final h in haeuser) SizedBox(width: breite, child: AkteThema(akte: h.akte, child: _Haus(haus: h, akte: snap.data!.$2[h.akte] ?? h.akte, meta: meta))),
                              ],
                            );
                          },
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

bool _frei(MetaStore meta, Einsatz e) => e.nr == 1 || meta.einsatz('${e.akte}_${e.nr - 1}') != null;

class _Haus extends StatelessWidget {
  const _Haus({required this.haus, required this.akte, required this.meta});
  final EinsatzHaus haus;
  final String akte;
  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), t = MSchrift.von(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(MMass.r20),
      child: ColoredBox(
        color: f.flaeche,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Kulissenbild(akte: haus.akte, bild: 3),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.flaeche.withValues(alpha: 0.1), f.flaeche.withValues(alpha: 0.35), f.flaeche], stops: const [0, 0.55, 1]),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: MMass.s20),
                      child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomLeft, child: MAktentitel(akte: haus.akte, titel: akte, groesse: 58, fugen: false)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s8, MMass.s20, MMass.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(haus.titel, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                  const SizedBox(height: MMass.s4),
                  Text(haus.text, style: t.text),
                ],
              ),
            ),
            for (final e in haus.naechte) _Nacht(einsatz: e, stand: meta.einsatz(e.id), frei: _frei(meta, e)),
            const SizedBox(height: MMass.s8),
          ],
        ),
      ),
    );
  }
}

class _Nacht extends StatelessWidget {
  const _Nacht({required this.einsatz, required this.stand, required this.frei});
  final Einsatz einsatz;
  final EinsatzStand? stand;
  final bool frei;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), s = stand;
    return Semantics(
      label: s == null ? null : l.einsatz_sterne(3, s.anzahl),
      child: InkWell(
        key: ValueKey('nacht-${einsatz.id}'),
        onTap: frei ? () => context.push(Routes.einsatzVon(einsatz.id)) : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: MMass.s20, vertical: MMass.s8),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: f.linie))),
          child: Row(
            children: [
              Icon(frei ? Icons.nightlight_round : Icons.lock_outline_rounded, color: frei ? f.akzentHell : f.papierLeise, size: 22),
              const SizedBox(width: MMass.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(einsatz.titel, style: t.text.copyWith(fontWeight: FontWeight.w700, color: frei ? null : f.papierLeise)),
                    Text(
                      !frei
                          ? l.einsatz_verschlossen_bis(einsatz.nr - 1)
                          : s == null
                          ? l.einsatz_nacht(einsatz.nr)
                          : '${l.einsatz_nacht(einsatz.nr)}  ·  ${l.einsatz_bestzeit(alsZeit(s.bestzeit))}',
                      style: t.leise,
                    ),
                  ],
                ),
              ),
              if (frei) Sternreihe([for (final x in const [1, 2, 4]) s?.hat(x) ?? false]),
            ],
          ),
        ),
      ),
    );
  }
}
