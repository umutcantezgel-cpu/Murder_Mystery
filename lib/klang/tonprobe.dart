import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import 'aufnahmen.dart';
import 'klang.dart';
import 'klang_knopf.dart';

/// „Stimme probieren“ beim Einrichten: Der Erzähler sagt zwei Sätze über der
/// laufenden Musik, damit der Gastgeber die Lautstärke für den Tisch findet
/// oder merkt, dass die Box noch nicht verbunden ist, bevor es losgeht.
class TonprobeKnopf extends StatefulWidget {
  const TonprobeKnopf({super.key});

  /// Sprachen, in denen es die Tonprobe gibt (`assets/klang/stimme/`).
  static const sprachen = {'de', 'en'};

  static String pfad(String sprache) => 'assets/klang/stimme/tonprobe_$sprache.ogg';

  @override
  State<TonprobeKnopf> createState() => _TonprobeKnopfState();
}

class _TonprobeKnopfState extends State<TonprobeKnopf> {
  bool _laeuft = false;

  Future<void> _spiele() async {
    final k = Klang.instanz;
    setState(() => _laeuft = true);
    k.trotzStumm(this, true);
    if (await k.wirdBereit() && mounted) {
      k.stimmeSpricht(true);
      await k.sprichAufnahme(TonprobeKnopf.pfad(Aufnahmen.instanz.sprache));
    }
    if (mounted) _still();
  }

  void _still() {
    Klang.instanz
      ..stimmeSpricht(false)
      ..trotzStumm(this, false);
    setState(() => _laeuft = false);
  }

  @override
  void dispose() {
    if (_laeuft) {
      Klang.instanz
        ..aufnahmeStopp()
        ..stimmeSpricht(false)
        ..trotzStumm(this, false);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: Klang.instanz.an,
        builder: (context, an, _) {
          if (!an || !TonprobeKnopf.sprachen.contains(Aufnahmen.instanz.sprache)) return const SizedBox.shrink();
          final l = L.of(context);
          return Align(
            alignment: Alignment.centerLeft,
            child: KlangKnopf(
              bild: _laeuft ? Icons.stop_rounded : Icons.record_voice_over_outlined,
              text: _laeuft ? l.aussage_halt : l.tonprobe_hoeren,
              onPressed: _laeuft ? Klang.instanz.aufnahmeStopp : () => unawaited(_spiele()),
            ),
          );
        },
      );
}
