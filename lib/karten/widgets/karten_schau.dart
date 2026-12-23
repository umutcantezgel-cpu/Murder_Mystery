import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../katalog_laden.dart';
import 'karten_ansicht.dart';

/// Name einer Figur oder Detektivklasse.
String kartenFigurName(L l, String id, KartenFigur? figur) =>
    figur?.name ?? (id.startsWith('klasse:') ? l.className(id.substring('klasse:'.length)) : id);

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

/// Die große Karte in der linken Spalte der Doppelseite, darunter ein Zettel
/// mit Figur, Seltenheit und Art oder, bei einer unbekannten, dem Weg zu ihr.
class KartenSchau extends StatelessWidget {
  const KartenSchau({super.key, required this.def, this.figur, this.figurName, required this.anzahl});

  final KartenDef def;
  final KartenFigur? figur;
  final String? figurName;

  /// Wie oft die Karte im Besitz ist (0 = unbekannt).
  final int anzahl;

  static const _breite = 244.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final bekannt = anzahl > 0;
    final samen = def.id.codeUnits.fold(11, (a, b) => (a * 31 + b) & 0xffff);
    final wege = [for (final q in def.quellen) if (KartenTexte.quelle(q).isNotEmpty) KartenTexte.quelle(q)];
    return AnimatedSwitcher(
      duration: MBewegung.schnell(context),
      layoutBuilder: (aktuell, vorher) => Stack(alignment: Alignment.topCenter, children: [...vorher, ?aktuell]),
      child: Column(
        key: ValueKey((def.id, bekannt)),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: MMass.s16),
          Center(
            child: Transform.rotate(
              angle: samen.isEven ? 0.022 : -0.018,
              child: bekannt ? KartenKarte(def: def, figur: figur, breite: _breite) : UnbekannteKarte(breite: _breite, semantik: l.karten_unbekannt_semantik(figurName ?? def.figur)),
            ),
          ),
          const SizedBox(height: MMass.s16),
          MBlatt(
            art: PapierArt.notiz,
            linien: false,
            neigung: samen.isEven ? -0.008 : 0.008,
            samen: samen,
            padding: const EdgeInsets.fromLTRB(40, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (figurName case final n?) Text(n, style: MPapierSchrift.hand.copyWith(fontSize: 22, height: 1.15)),
                const SizedBox(height: 6),
                if (bekannt)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      MChip(KartenTexte.seltenheit(def.seltenheit), farbe: seltenheitTinte(def.seltenheit)),
                      MChip(KartenTexte.art(def.art), icon: artSymbol(def.art), farbe: MRoh.tinteBlau),
                    ],
                  )
                else ...[
                  Text(l.karten_quelle_titel, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.stempelRot)),
                  for (final w in wege.take(2)) Text(w, style: MPapierSchrift.text.copyWith(fontSize: 14, height: 1.3)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
