import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'schreibtisch.dart' show GanzeWorte;

/// Eine geprägte Medaille mit Zeichen: Messing, wenn sie verliehen ist, sonst
/// nur ein matter Umriss auf dem Papier.
class Medaille extends StatelessWidget {
  const Medaille({super.key, required this.icon, this.matt = false});

  final IconData icon;
  final bool matt;
  static const groesse = 40.0;

  /// Ist neben der Medaille in [breite] zu wenig Platz für den Text (große Schrift,
  /// schmales Handy)? Dann steht sie über dem Text.
  static bool schmal(BuildContext context, double breite) => breite - groesse - MMass.s12 < 120 * MediaQuery.textScalerOf(context).scale(1);

  @override
  Widget build(BuildContext context) => Container(
        width: groesse,
        height: groesse,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: matt
              ? null
              : const RadialGradient(center: Alignment(-0.35, -0.4), colors: [MRoh.messingHell, MRoh.messingMitte, MRoh.messingDunkel], stops: [0, 0.55, 1]),
          border: matt ? Border.all(color: MRoh.tinte.withValues(alpha: 0.45), width: 1.4) : null,
          boxShadow: matt ? null : const [BoxShadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 2))],
        ),
        child: Icon(icon, size: groesse * 0.5, color: matt ? MRoh.tinteLeise : const Color(0xFF3A2808)),
      );
}

/// Eine Zeile auf dem Urkundenblatt: Medaille, Titel und wofür es sie gibt.
/// Nicht verliehene ([verliehen] falsch) tragen ein Schloss.
class Urkundenzeile extends StatelessWidget {
  const Urkundenzeile({super.key, required this.icon, required this.titel, required this.text, this.verliehen = true});

  final IconData icon;
  final String titel;
  final String text;
  final bool verliehen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final medaille = Medaille(icon: verliehen ? icon : Icons.lock_rounded, matt: !verliehen);
          final worte = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GanzeWorte(titel, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17, height: 1.3, color: verliehen ? MRoh.tinte : MRoh.tinteLeise)),
              GanzeWorte(text, style: MPapierSchrift.text.copyWith(fontSize: 14, height: 1.4, color: MRoh.tinteLeise)),
            ],
          );
          if (Medaille.schmal(context, box.maxWidth)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Align(alignment: Alignment.centerLeft, child: medaille), const SizedBox(height: MMass.s8), worte],
            );
          }
          return Row(children: [medaille, const SizedBox(width: MMass.s12), Expanded(child: worte)]);
        },
      );
}

/// Feine Linie zwischen zwei Zeilen des Urkundenblatts.
class Urkundenlinie extends StatelessWidget {
  const Urkundenlinie({super.key});

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, margin: const EdgeInsets.symmetric(vertical: MMass.s8), color: MRoh.tinte.withValues(alpha: 0.12));
}
