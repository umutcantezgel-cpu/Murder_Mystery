import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, detectiveCoats;

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../meta/progression.dart';
import '../stil/stil.dart';
import '../ui/icons.dart';
import '../ui/widgets/meters.dart' show RankBadge;
import 'schreibtisch.dart';

/// Aussehen des eigenen Detektivs: das Gesicht aus dem Profil mit Mantel und Hut der Ausrüstung.
LookDef detektivAussehen(MetaStore meta, {String? hut, Gesicht? gesicht}) => ausruestungAussehen(meta.loadout, hut: hut, gesicht: gesicht);

/// Dasselbe aus einer Ausrüstung allein, z. B. aus einem übertragenen Spielstand.
LookDef ausruestungAussehen(Loadout lo, {String? hut, Gesicht? gesicht}) {
  return (gesicht ?? lo.gesicht).look(mantel: detectiveCoats[lo.coat.clamp(0, detectiveCoats.length - 1)], hut: hut ?? lo.hat);
}

/// Der Dienstausweis des Detektivs: oben das Band mit „Dienstausweis“ und Ausweisnummer, links das
/// Bild mit Rangabzeichen, rechts Name, Dienstgrad und Erfahrung. [gross] zeigt zusätzlich Klasse und nächsten Rang (Profil).
///
/// Nur Bild und Text; Tippen und Bildschirmleser regelt der Bildschirm. Mit
/// [onName] ist der Name antippbar (Name ändern).
class Dienstausweis extends StatelessWidget {
  const Dienstausweis({super.key, required this.meta, this.gross = false, this.onName});

  final MetaStore meta;
  final bool gross;
  final VoidCallback? onName;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final name = meta.name ?? l.name_default;
    final next = nextRankXp(meta.xp);
    // Ausweisnummer aus dem Namen: gleich bleibend, ohne Zufall.
    final nr = name.codeUnits.fold(7, (a, b) => (a * 31 + b) % 9973).toString().padLeft(4, '0');
    final foto = gross ? 92.0 : 64.0;
    final leise = MPapierSchrift.maschine.copyWith(fontSize: 12, height: 1.3, color: MRoh.tinteLeise);
    Widget nameText = GanzeWorte(name, maxLines: 2, style: MPapierSchrift.ueberschrift.copyWith(fontSize: gross ? 22 : 20, height: 1.2));
    if (onName != null) {
      // Ein kleiner Füllerstrich zeigt, dass sich der Name ändern lässt.
      nameText = InkWell(
        onTap: onName,
        splashFactory: NoSplash.splashFactory,
        child: Row(
          children: [
            Flexible(child: nameText),
            const SizedBox(width: MMass.s8),
            const Icon(Icons.edit_outlined, size: 18, color: MRoh.tinteBlau),
          ],
        ),
      );
    }
    final felder = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.name_prompt_hint, style: leise),
        nameText,
        const SizedBox(height: MMass.s8),
        GanzeWorte(l.detektei_dienstgrad, style: leise),
        GanzeWorte(l.rankName(meta.rank), style: MPapierSchrift.maschine.copyWith(fontSize: 15, height: 1.3)),
        if (gross) ...[
          const SizedBox(height: MMass.s4),
          Row(
            children: [
              Icon(GameIcons.cls(meta.loadout.cls), size: 15, color: MRoh.tinteLeise),
              const SizedBox(width: MMass.s4),
              Flexible(child: GanzeWorte(l.className(meta.loadout.cls), style: MPapierSchrift.text.copyWith(fontSize: 14, height: 1.3, color: MRoh.tinteLeise))),
            ],
          ),
        ],
        const SizedBox(height: MMass.s12),
        TintenBalken(wert: rankProgress(meta.xp), hoehe: 9),
        const SizedBox(height: MMass.s4),
        Text(next == null ? l.hub_rank_max : l.hub_rank_progress(meta.xp, next), style: MPapierSchrift.leise.copyWith(fontSize: 12)),
        if (gross && next != null) Text(l.profile_next_rank(l.rankName(meta.rank + 1)), style: MPapierSchrift.leise.copyWith(fontSize: 12)),
      ],
    );
    final bild = Stack(
      clipBehavior: Clip.none,
      children: [
        MPortrait(look: detektivAussehen(meta), groesse: foto * 1.16),
        Positioned(left: -8, bottom: -10, child: RankBadge(rank: meta.rank, size: gross ? 46 : 36)),
      ],
    );
    return MTafelGrund(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Band(titel: l.detektei_dienstausweis, nummer: oberflaeche.common_nummer(nr)),
          Padding(
            padding: EdgeInsets.fromLTRB(gross ? 18 : 14, 16, gross ? 18 : 14, gross ? 20 : 18),
            child: LayoutBuilder(
              builder: (context, box) {
                // Bei großer Schrift auf schmalem Handy steht das Foto über den Feldern.
                final skala = MediaQuery.textScalerOf(context).scale(1);
                if (box.maxWidth - foto - 40 < 140 * skala) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [Align(alignment: Alignment.centerLeft, child: bild), const SizedBox(height: MMass.s24), felder],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bild,
                    SizedBox(width: gross ? 26 : 22),
                    Expanded(child: felder),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Signalband oben auf dem Ausweis.
class _Band extends StatelessWidget {
  const _Band({required this.titel, required this.nummer});

  final String titel;
  final String nummer;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final stil = MRohSchrift.knopf.copyWith(fontSize: 18, height: 1.2, color: f.signalAuf);
    return ColoredBox(
      color: f.signal,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MMass.s12,
          runSpacing: 2,
          children: [Text(titel, style: stil), Text(nummer, style: stil.copyWith(fontSize: 16))],
        ),
      ),
    );
  }
}
