import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'rechner.dart';

/// Neben dem Lautsprecher: Vollbild an oder aus. Nur im Browser, am Rechner beginnt das Spiel schon so (F11).
class VollbildKnopf extends StatelessWidget {
  const VollbildKnopf({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Rechner.imBrowser) return const SizedBox.shrink();
    final l = L.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: Rechner.instanz.vollbild,
      builder: (context, an, _) => IconButton(
        tooltip: an ? l.rechner_vollbild_verlassen : l.rechner_vollbild,
        color: MFarben.von(context).papier,
        icon: Icon(an ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded),
        onPressed: () => unawaited(Rechner.instanz.vollbildUmschalten()),
      ),
    );
  }
}
