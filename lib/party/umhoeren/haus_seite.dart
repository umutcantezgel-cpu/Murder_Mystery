import 'package:flutter/material.dart';

import '../../game/game_view.dart';
import '../../game/szenen_erweiterung.dart' show SzenenRand;
import '../../stil/schonung.dart';
import '../../stil/stil.dart';
import '../karten_teile.dart';
import '../ort_des_abends.dart';
import '../szenen_tasten.dart';
import 'haus_karte.dart';

/// Die Seite um eine [HausKarte]: das Haus über den ganzen Bildschirm, links (am Handy oben) worum es geht, und
/// darüber, was gerade gesagt wird.
class HausSeite extends StatefulWidget {
  const HausSeite({super.key, required this.karte, required this.szene, required this.frei, required this.regung, required this.kopf, required this.laedt, this.kulisse = 1, this.liste, this.notizbuch, this.darueber = const []});

  final HausKarte karte;

  /// Fokus der Szene.
  final FocusNode szene;

  /// Läuft gerade jemand herum? Sonst liegt [darueber] etwas.
  final bool frei;

  /// Ändert es sich, malt auch eine angehaltene Welt ein neues Bild.
  final Object regung;
  final Widget Function(BuildContext context, bool breit) kopf;

  /// Was dasteht, bis das Haus steht, vor dem Kulissenbild [kulisse].
  final String laedt;
  final int kulisse;

  /// Tasten L und N.
  final VoidCallback? liste, notizbuch;
  final List<Widget> darueber;

  @override
  State<HausSeite> createState() => _HausSeiteState();
}

class _HausSeiteState extends State<HausSeite> {
  double _kopfHoehe = 150;

  @override
  Widget build(BuildContext context) {
    final rand = MediaQuery.paddingOf(context), breit = MRahmen.doppelseite(context), frei = widget.frei;
    return SzenenTasten(
      szene: widget.szene,
      frei: frei,
      liste: widget.liste,
      notizbuch: widget.notizbuch,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned.fill(
              child: GameView(
                session: widget.karte,
                fokus: widget.szene,
                steuerung: frei,
                verdeckt: !frei && Schonung.an,
                regung: widget.regung,
                kameraPassend: true,
                ersteSchritte: true,
                sichtRand: !frei
                    ? SzenenRand(oben: rand.top + (breit ? 40 : 20), unten: rand.bottom + box.maxHeight * 0.45)
                    : breit
                    ? SzenenRand(links: KartenAusschnitt.dock + rand.left, oben: rand.top + 24, unten: rand.bottom + 40)
                    : SzenenRand(oben: rand.top + _kopfHoehe, unten: rand.bottom + 56),
                umgebung: KartenAusschnitt.umgebung(context),
                vorhang: MLadevorhang(bild: widget.kulisse, text: widget.laedt),
              ),
            ),
            if (frei) ...[
              breit
                  ? Positioned(left: 0, top: 0, bottom: 0, width: KartenAusschnitt.dock + rand.left + 160, child: const KartenNacht(von: Alignment.centerLeft, bis: Alignment.centerRight))
                  : Positioned(left: 0, right: 0, top: 0, height: rand.top + _kopfHoehe + 48, child: const KartenNacht(von: Alignment.topCenter, bis: Alignment.bottomCenter)),
              Positioned(
                left: breit ? 20 : 0,
                right: breit ? null : 0,
                top: breit ? 8 : 0,
                width: breit ? KartenAusschnitt.dock : null,
                child: SafeArea(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: box.maxHeight * (breit ? 0.8 : 0.5)),
                    child: Misst(
                      onSize: (g) {
                        if (mounted && (g.height - _kopfHoehe).abs() > 0.5) setState(() => _kopfHoehe = g.height);
                      },
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(breit ? 12 : 20, breit ? 24 : 12, 12, 8),
                          child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: widget.kopf(context, breit)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            ...widget.darueber,
          ],
        ),
      ),
    );
  }
}
