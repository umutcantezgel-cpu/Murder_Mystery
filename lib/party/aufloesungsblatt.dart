import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Kanon, LookDef;

import '../stil/mappe/abend2_bausteine.dart' show MGanzwortText;
import '../stil/stil.dart';
import 'runden_texte.dart';

/// Was die Auflösung über eine verdächtige Person sagt.
enum AufloesungsUrteil {
  entlastet('ui.aufloesung.entlastet', Color(0xFF2F6B37)),
  ueberfuehrt('ui.aufloesung.ueberfuehrt', MRoh.stempelRot),

  /// Die Anklage traf eine andere Person.
  uebersehen('ui.aufloesung.uebersehen', MRoh.stempelRot);

  const AufloesungsUrteil(this.text, this.farbe);

  /// Kennung in [rundenTexte].
  final String text;
  final Color farbe;

  /// Erst nach dem Finale fragen. Wer nie verdächtig war, bekommt kein Urteil.
  static AufloesungsUrteil? fuer(Kanon kanon, String rolle, {required String pfad, required bool richtig}) => !kanon.kernverdaechtige.contains(rolle)
      ? null
      : rolle != pfad
          ? entlastet
          : richtig
              ? ueberfuehrt
              : uebersehen;
}

class UrteilStempel extends StatelessWidget {
  const UrteilStempel({super.key, required this.urteil, this.groesse = 14, this.nr = 0});

  final AufloesungsUrteil urteil;
  final double groesse;

  /// Kippt jeden zweiten Stempel andersherum.
  final int nr;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: MStempel(text: rundenTexte[urteil.text]!, farbe: urteil.farbe, groesse: groesse, winkel: nr.isEven ? -0.05 : 0.04),
      );
}

/// Kopf eines Blatts der Auflösung: großer Fotoabzug, Name und Stempel. Darunter
/// steht der Text zu dieser Person.
class AufloesungsKopf extends StatelessWidget {
  const AufloesungsKopf({super.key, required this.look, required this.name, this.farbe, this.unter, this.urteil, this.nr = 0});

  final LookDef look;
  final Color? farbe;
  final String name;

  /// Zweite Zeile, etwa welche Figur gespielt wurde.
  final String? unter;
  final AufloesungsUrteil? urteil;
  final int nr;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // Drei schmale Spalten: Der Name steht unter dem Foto, der Stempel darunter.
          final eng = box.maxWidth < 310;
          final ausrichtung = eng ? TextAlign.center : TextAlign.start;
          final foto = ExcludeSemantics(child: MFotoabzug(look: look, groesse: 96, neigung: nr.isEven ? -0.04 : 0.03, akzent: farbe));
          final namen = Column(
            crossAxisAlignment: eng ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              MGanzwortText(name, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 22), textAlign: ausrichtung),
              if (unter case final u?) Text(u, style: MPapierSchrift.leise, textAlign: ausrichtung),
              if (urteil case final u?) Padding(padding: const EdgeInsets.only(top: 10), child: UrteilStempel(urteil: u, nr: nr)),
            ],
          );
          return eng
              ? Column(mainAxisSize: MainAxisSize.min, children: [foto, const SizedBox(height: 12), namen])
              : Row(children: [foto, const SizedBox(width: 16), Expanded(child: namen)]);
        },
      );
}
