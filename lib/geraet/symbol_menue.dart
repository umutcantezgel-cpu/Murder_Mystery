import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../abend/abend_speicher.dart';
import '../app/router.dart';
import '../geschichte/geschichte.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../zeitung/bote.dart';
import 'schnellstart.dart';

/// Hält das Menü am App-Symbol passend: Liegt ein Abend bereit, steht „Abend fortsetzen“ mit seinem Titel ganz oben,
/// bei der langen Geschichte das nächste Kapitel. Die Zeitung von morgen liegt ebenfalls bereit ([Zeitungsbote]).
/// Sitzt einmal um die ganze App und zeichnet selbst nichts.
class SymbolMenue extends StatefulWidget {
  const SymbolMenue({super.key, required this.child});

  final Widget child;

  @override
  State<SymbolMenue> createState() => _SymbolMenueState();
}

class _SymbolMenueState extends State<SymbolMenue> {
  late L _l;
  Future<Geschichte>? _geschichte;
  late final MetaStore _meta = context.read<MetaStore>();

  @override
  void initState() {
    super.initState();
    AbendSpeicher.abgelegt.addListener(_schreiben);
    _meta.addListener(_schreiben);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l = L.of(context);
    _geschichte = null;
    _schreiben(); // Auch nach einem Wechsel der Sprache.
  }

  @override
  void dispose() {
    AbendSpeicher.abgelegt.removeListener(_schreiben);
    _meta.removeListener(_schreiben);
    super.dispose();
  }

  void _schreiben() => unawaited(_lesenUndSchreiben());

  Future<void> _lesenUndSchreiben() async {
    // Solange noch niemand nachgesehen hat, sieht `lesen` nach und meldet sich danach selbst.
    if (AbendSpeicher.abgelegt.value == null) {
      await AbendSpeicher.lesen();
      return;
    }
    final titel = (await AbendSpeicher.lesen())?['titel'] as String?;
    if (!Schnellstart.gibtEs) return;
    unawaited(Zeitungsbote.bringe(_l, _meta.zeitung, sprache.value));
    final geschichte = await (_geschichte ??= Geschichte.laden());
    if (!mounted) return;
    Schnellstart.instanz.setzen([
      if (AbendSpeicher.abgelegt.value == true) Sprung(SprungBild.weiter, _l.abend_fortsetzen, Routes.weiter, dazu: titel),
      Sprung(SprungBild.geschichte, geschichte.titel, Routes.geschichte, dazu: geschichte.naechstes(_meta)?.titel),
      Sprung(SprungBild.mitspielen, _l.sprung_mitspielen, Routes.beitreten, dazu: _l.sprung_mitspielen_dazu),
      Sprung(SprungBild.tag, _l.kal_kurz, Routes.heute, dazu: _l.kal_kurz_dazu),
      Sprung(SprungBild.abend, _l.detektei_neuer_abend, Routes.abendNeu),
    ]);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
