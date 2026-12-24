import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../katalog_laden.dart';
import 'karten_ansicht.dart';
import 'karten_neigung.dart';

/// Name einer Figur oder Detektivklasse.
String kartenFigurName(L l, String id, KartenFigur? figur) => figur?.name ?? (id.startsWith('klasse:') ? l.className(id.substring('klasse:'.length)) : id);

/// Über welcher Karte der Zeiger oder die Wahl der Tasten steht. Steigt im Baum
/// auf bis zur Seite, die links die große Karte zeigt ([KartenSchau]).
class KartenBlickMeldung extends Notification {
  const KartenBlickMeldung(this.id, {required this.drauf});

  final String id;
  final bool drauf;

  /// Der neue Blick nach dieser Meldung.
  String? nach(String? bisher) => drauf ? id : (bisher == id ? null : bisher);
}

/// Eine kleine Karte, die meldet, wenn jemand sie ansieht.
class KartenBlick extends StatelessWidget {
  const KartenBlick({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    void melde(bool drauf) => KartenBlickMeldung(id, drauf: drauf).dispatch(context);
    return MouseRegion(
      onEnter: (_) => melde(true),
      onExit: (_) => melde(false),
      child: Focus(canRequestFocus: false, skipTraversal: true, onFocusChange: melde, child: child),
    );
  }
}

/// Die große Karte in der linken Spalte der Doppelseite, darunter Figur, Seltenheit und Art oder,
/// bei einer unbekannten, der Weg zu ihr. Sie kippt mit der Maus.
class KartenSchau extends StatelessWidget {
  const KartenSchau({super.key, required this.def, this.figur, this.figurName, required this.anzahl});

  final KartenDef def;
  final KartenFigur? figur;
  final String? figurName;

  /// Wie oft die Karte im Besitz ist (0 = unbekannt).
  final int anzahl;

  static const _breite = 290.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final bekannt = anzahl > 0;
    final f = MFarben.von(context);
    final t = MSchrift.von(context);
    final wege = [
      for (final q in def.quellen)
        if (KartenTexte.quelle(q).isNotEmpty) KartenTexte.quelle(q),
    ];
    return AnimatedSwitcher(
      duration: MBewegung.schnell(context),
      layoutBuilder: (aktuell, vorher) => Stack(alignment: Alignment.topCenter, children: [...mVorher(aktuell, vorher), ?aktuell]),
      child: Column(
        key: ValueKey((def.id, bekannt)),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: MMass.s16),
          Align(
            alignment: Alignment.centerLeft,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AlsBild(
                    rand: 110,
                    child: DecoratedBox(decoration: BoxDecoration(boxShadow: [BoxShadow(color: kartenGrundfarbe(def, figur).withValues(alpha: 0.45), blurRadius: 60)])),
                  ),
                ),
                KartenNeigung(
                  glanz: def.seltenheit == Seltenheit.gewoehnlich ? Colors.white : f.seltenheit(seltenheitStufe(def.seltenheit).index),
                  child: bekannt
                      ? KartenKarte(def: def, figur: figur, breite: _breite)
                      : UnbekannteKarte(breite: _breite, def: def, figur: figur, semantik: l.karten_unbekannt_semantik(figurName ?? def.figur)),
                ),
              ],
            ),
          ),
          const SizedBox(height: MMass.s20),
          if (figurName case final n?) Text(n, style: t.ueberschrift),
          const SizedBox(height: 6),
          if (bekannt)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                MChip(KartenTexte.seltenheit(def.seltenheit), farbe: f.seltenheit(seltenheitStufe(def.seltenheit).index)),
                MChip(KartenTexte.art(def.art), icon: artSymbol(def.art), farbe: f.papier),
              ],
            )
          else ...[
            Text(l.karten_quelle_titel, style: t.marke),
            for (final w in wege.take(2)) Text(w, style: t.leise),
          ],
        ],
      ),
    );
  }
}
