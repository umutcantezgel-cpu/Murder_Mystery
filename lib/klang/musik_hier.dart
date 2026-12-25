import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'regie.dart';

/// Musik auf diesem Gerät, für Gäste, die nicht mit am Tisch sitzen: Sonst spielt nur das
/// Gerät der Person, die eingeladen hat ([Musikregie.gastHoert]).
class MusikHierKnopf extends StatelessWidget {
  const MusikHierKnopf({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), hoert = Musikregie.instanz.gastHoert;
    return ValueListenableBuilder(
      valueListenable: hoert,
      builder: (context, an, _) => MKnopf(
        key: const ValueKey('gast-musik'),
        text: an ? l.online_musik_aus : l.online_musik_an,
        art: MKnopfArt.leise,
        icon: an ? Icons.music_off_rounded : Icons.music_note_rounded,
        onPressed: () {
          hoert.value = !an;
          if (!an) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.online_musik_hinweis)));
        },
      ),
    );
  }
}
