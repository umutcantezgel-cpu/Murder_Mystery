import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';

/// Was steht, solange eine Seite ihren Inhalt holt.
///
/// Erst dunkel wie im Kino. Nur wer wirklich wartet, liest etwas und kann zurück. Mit [nochmal] ist das Holen
/// gescheitert, dann steht das da und ein Knopf für den nächsten Versuch.
class Wartebild extends StatelessWidget {
  const Wartebild({super.key, required this.onZurueck, this.nochmal});
  final VoidCallback onZurueck;
  final VoidCallback? nochmal;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), kaputt = nochmal != null;
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: Center(
        child: TweenAnimationBuilder(
          key: ValueKey(kaputt),
          tween: Tween(begin: kaputt ? 1.0 : 0.0, end: 1.0),
          duration: const Duration(milliseconds: 1400),
          curve: const Interval(0.6, 1),
          builder: (context, sicht, kind) => ExcludeFocus(excluding: sicht == 0, child: IgnorePointer(ignoring: sicht == 0, child: Opacity(opacity: sicht, child: kind))),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(MMass.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(kaputt ? l.warte_fehler : l.warte_laedt, style: MSchrift.von(context).text, textAlign: TextAlign.center),
                ),
                const SizedBox(height: MMass.s24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: MMass.s12,
                  runSpacing: MMass.s12,
                  children: [
                    if (kaputt) MKnopf(key: const ValueKey('warte-nochmal'), text: l.abend_nochmal, icon: Icons.replay_rounded, onPressed: nochmal),
                    MKnopf(key: const ValueKey('warte-zurueck'), text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: onZurueck),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Holt den Inhalt einer Seite. Scheitert das, bleibt sie nicht schwarz, sondern sagt es und lässt es neu versuchen.
///
/// `initState` ruft [hole], und solange der Inhalt fehlt, baut die Seite ein [wartebild].
mixin Inhaltholer<T extends StatefulWidget> on State<T> {
  Future<void> Function()? _lade;

  bool get gescheitert => _gescheitert;
  bool _gescheitert = false;

  void hole(Future<void> Function() lade) {
    _lade = lade;
    unawaited(_versuche());
  }

  void nochmalHolen() {
    if (!_gescheitert || _lade == null) return;
    setState(() => _gescheitert = false);
    unawaited(_versuche());
  }

  Future<void> _versuche() async {
    try {
      await _lade!();
    } catch (e, s) {
      debugPrint('$T: $e\n$s');
      if (mounted) setState(() => _gescheitert = true);
    }
  }

  Widget wartebild(VoidCallback onZurueck) => Wartebild(onZurueck: onZurueck, nochmal: _gescheitert ? nochmalHolen : null);
}
