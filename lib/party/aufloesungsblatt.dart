import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Kanon, LookDef;

import '../stil/stil.dart';
import 'party_stil.dart';
import 'runden_texte.dart';

/// Was die Auflösung über eine verdächtige Person sagt.
enum AufloesungsUrteil {
  entlastet('ui.aufloesung.entlastet', true),
  ueberfuehrt('ui.aufloesung.ueberfuehrt', false),

  /// Die Anklage traf eine andere Person.
  uebersehen('ui.aufloesung.uebersehen', false);

  const AufloesungsUrteil(this.text, this.gut);

  /// Kennung in [rundenTexte].
  final String text;
  final bool gut;

  /// Erst nach dem Finale fragen. Wer nie verdächtig war, bekommt kein Urteil.
  static AufloesungsUrteil? fuer(Kanon kanon, String rolle, {required String pfad, required bool richtig}) => !kanon.kernverdaechtige.contains(rolle)
      ? null
      : rolle != pfad
          ? entlastet
          : richtig
              ? ueberfuehrt
              : uebersehen;
}

/// Ein Urteil als schräger Balken: grün für „Gelöst“ und „Entlastet“, sonst im Signalrot der Seite.
class Urteilsbalken extends StatelessWidget {
  const Urteilsbalken({super.key, required this.text, required this.gut, this.groesse = 20, this.farbe, this.auf});

  Urteilsbalken.zu(AufloesungsUrteil urteil, {super.key, this.groesse = 20}) : text = rundenTexte[urteil.text]!, gut = urteil.gut, farbe = null, auf = null;

  final String text;
  final bool gut;
  final double groesse;

  /// Eigene Fläche und Schrift, wo es mehr als zwei Urteile gibt (Würfe).
  final Color? farbe, auf;

  static const gruen = Color(0xFF23874A);

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    return TweenAnimationBuilder<double>(
      duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      // Der Balken schiebt sich von links herein.
      builder: (context, t, kind) => ClipRect(clipper: _Aufzug(t), child: kind),
      child: DecoratedBox(
        decoration: ShapeDecoration(color: farbe ?? (gut ? gruen : f.signal), shape: MSchraege(schraege: groesse * 0.55)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(groesse * 0.7, groesse * 0.18, groesse * 1.25, groesse * 0.24),
          child: Text(text, maxLines: 1, softWrap: false, style: MRohSchrift.knopf.copyWith(fontSize: groesse, letterSpacing: groesse * 0.05, color: auf ?? (gut ? Colors.white : f.signalAuf))),
        ),
      ),
    );
  }
}

class _Aufzug extends CustomClipper<Rect> {
  const _Aufzug(this.t);

  final double t;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * t, size.height);

  @override
  bool shouldReclip(_Aufzug alt) => alt.t != t;
}

/// Kopf eines Blatts der Auflösung: Büste, Name und Urteil. Darunter steht der
/// Text zu dieser Person.
class AufloesungsKopf extends StatelessWidget {
  const AufloesungsKopf({super.key, required this.look, required this.name, this.farbe, this.unter, this.urteil});

  final LookDef look;
  final Color? farbe;
  final String name;

  /// Zweite Zeile, etwa welche Figur gespielt wurde.
  final String? unter;
  final AufloesungsUrteil? urteil;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // In drei schmalen Spalten steht das Urteil unter dem Bild, sonst neben ihm unter dem Namen.
          final eng = box.maxWidth < 290;
          final balken = switch (urteil) {
            final u? => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Urteilsbalken.zu(u, groesse: 16)),
            null => null,
          };
          final kopf = Row(
            children: [
              ExcludeSemantics(child: MPortrait(look: look, groesse: eng ? 76 : 104, akzent: farbe)),
              SizedBox(width: eng ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 24, height: 1.05)),
                    if (unter case final u?) MGanzeWorte(u, stil: MPapierSchrift.leise),
                    if (!eng && balken != null) Padding(padding: const EdgeInsets.only(top: 8), child: balken),
                  ],
                ),
              ),
            ],
          );
          return eng && balken != null
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [kopf, const SizedBox(height: 10), balken])
              : kopf;
        },
      );
}
