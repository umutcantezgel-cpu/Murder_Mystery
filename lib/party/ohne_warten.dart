import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'sitzung.dart';

/// Der Tisch wartet schon lange auf jemanden, dessen Gerät nichts sagt ([PartySitzung.langeGewartetAuf]):
/// Mit diesem Knopf macht der Gastgeber ohne sie oder ihn weiter, damit niemand festsitzt.
class OhneWartenKnopf extends StatelessWidget {
  const OhneWartenKnopf({super.key, required this.sitzung, this.wurf = false});

  final PartySitzung sitzung;

  /// Es fehlt ein Wurf: Der Gastgeber würfelt für die andere Person.
  final bool wurf;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final namen = sitzung.langeGewartetAuf;
    // Der Rufname genügt: Unter der Szene ist am Handy wenig Platz.
    final ruf = namen.first.split(' ').first;
    return MKnopf(
      key: const ValueKey('ohne-warten'),
      text: namen.length > 1 || ruf.length > 12 ? l.online_nicht_warten : (wurf ? l.online_fuer_wuerfeln : l.online_ohne_weiter)(ruf),
      art: MKnopfArt.zweit,
      icon: wurf ? Icons.casino_outlined : Icons.fast_forward_rounded,
      onPressed: sitzung.vertreten,
    );
  }
}
