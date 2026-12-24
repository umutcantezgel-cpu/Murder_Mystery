import 'package:flutter/material.dart';

import '../eingabe.dart';
import '../tokens.dart';

/// Eine Taste der Tastatur als kleines getipptes Kästchen, auf Papier oder [hell] über der Szene.
/// Spielt jemand mit dem Controller, steht dort dessen Knopf [pad].
class MTaste extends StatelessWidget {
  const MTaste(this.text, {super.key, this.pad, this.hell = false, this.farbe});

  final String text;

  /// Knopf am Controller mit derselben Wirkung.
  final String? pad;
  final bool hell;

  /// Andere Tinte, etwa auf Zeitungspapier.
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final farbe = this.farbe ?? (hell ? MRoh.messingHell : MRoh.tinte);
    final strich = BorderSide(color: farbe.withValues(alpha: 0.4));
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 22),
        padding: const EdgeInsets.fromLTRB(6, 2, 6, 3),
        decoration: BoxDecoration(
          color: hell ? const Color(0x99100E14) : farbe.withValues(alpha: 0.06),
          border: Border(left: strich, top: strich, right: strich, bottom: strich.copyWith(width: 2.5)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: ValueListenableBuilder<bool>(
          valueListenable: Eingabe.pad,
          builder: (context, amPad, _) => Text(
            amPad ? pad ?? text : text,
            textAlign: TextAlign.center,
            style: MRohSchrift.schreibmaschine.copyWith(fontSize: 12, height: 1.1, color: farbe),
          ),
        ),
      ),
    );
  }
}
