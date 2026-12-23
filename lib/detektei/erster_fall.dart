import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show TischVorrat;
import 'package:provider/provider.dart';

import '../abend/abend_halter.dart';
import '../abend/abend_speicher.dart';
import '../app/router.dart';
import '../karten/katalog_laden.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../party/sitzung.dart';
import '../stil/mappe/assistent_formular.dart' show MFormkopf;
import '../stil/stil.dart';

/// Erster Fall (M8, Einstieg): Wer noch keinen Abend gespielt hat und keinen
/// abgelegten Abend hat, findet beim Schlosskeller auf der Startseite „Dein erster
/// Fall“ statt der gewöhnlichen Knöpfe. Ein Tipp legt einen Solo-Abend im Schlosskeller an (Bots spielen die
/// Gäste, Deck und Erkundungsorte wie im Assistenten) und öffnet ihn: ohne
/// Assistent in weniger als einer Minute am Tatort.
class ErsterFall extends StatefulWidget {
  const ErsterFall({super.key, required this.gewaehlt, required this.sonst});

  /// Der Film, der gerade groß im Bild steht.
  final String gewaehlt;

  /// Die gewöhnlichen Knöpfe, wenn es nicht der erste Fall ist.
  final Widget sonst;

  /// Akte des ersten Falls: die erste der Kampagne, mit Gesprächen mit Zeugen.
  static const akte = 'schlosskeller';

  @override
  State<ErsterFall> createState() => _ErsterFallState();
}

class _ErsterFallState extends State<ErsterFall> {
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    // Füllt [AbendSpeicher.abgelegt]; verwirft jemand den Abend, zeigt sich die Akte.
    unawaited(AbendSpeicher.lesen());
  }

  Future<void> _los() async {
    if (_laeuft) return;
    final meta = context.read<MetaStore>();
    final halter = context.read<AbendHalter>();
    final router = GoRouter.of(context);
    setState(() => _laeuft = true);
    try {
      final daten = await PartyDaten.laden(rootBundle, fall: ErsterFall.akte);
      final abstecher = await ladeAbstecher(ErsterFall.akte);
      final katalog = await kartenBereit(meta);
      // Die Detektei ist schon weg (z. B. „Neuer Abend“ getippt): nichts öffnen.
      if (!mounted) return;
      final s = PartySitzung(daten);
      s.kartenAnlegen(vorrat: TischVorrat.aus(meta.deck, katalog), abstecher: abstecher);
      s.einrichten(rollen: s.minRollen, detektiv: 'w', solo: true, detektivName: (meta.name ?? '').trim());
      // Wie bei „Solo mit Bots“ im Assistenten: Die Erzählerstimme ist anfangs an.
      s.stimmeAn = true;
      halter.uebernehmen(s);
      router.go(Routes.abend);
    } catch (e) {
      debugPrint('ERSTER FALL fehler $e');
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool?>(valueListenable: AbendSpeicher.abgelegt, builder: (context, abgelegt, _) => _akte(context, abgelegt));

  Widget _akte(BuildContext context, bool? abgelegt) {
    final meta = context.watch<MetaStore>();
    // Unbekannt oder ein abgelegter Abend: erst der, dann der erste Fall.
    if (widget.gewaehlt != ErsterFall.akte || abgelegt != false || meta.gebuchteAbende.isNotEmpty) return widget.sonst;
    final l = L.of(context);
    return Column(
      key: const ValueKey('erster-fall'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MFormkopf(l.erster_fall_marke),
        const SizedBox(height: MMass.s4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(l.erster_fall_text, style: MPapierSchrift.text),
        ),
        const SizedBox(height: MMass.s16),
        Wrap(
          spacing: MMass.s12,
          runSpacing: MMass.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MKnopf(text: l.erster_fall_los, icon: Icons.search_rounded, gross: true, ganzeWorte: true, onPressed: _laeuft ? null : _los),
            MKnopf(text: l.start_eigener_abend, art: MKnopfArt.zweit, ganzeWorte: true, onPressed: () => context.go(Routes.abendNeu)),
            MKnopf(text: l.detektei_beitreten, art: MKnopfArt.leise, ganzeWorte: true, onPressed: () => context.go(Routes.beitreten)),
          ],
        ),
        const SizedBox(height: MMass.s8),
        Text(l.erster_fall_hinweis, style: MPapierSchrift.leise),
      ],
    );
  }
}
